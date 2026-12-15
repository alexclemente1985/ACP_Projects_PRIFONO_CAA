import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:prifono_caa/features/board_file/domain/board_file_codec.dart';
import 'package:prifono_caa/features/board_file/domain/board_file_io.dart';
import 'package:prifono_caa/features/profiles/domain/new_profile.dart';
import 'package:prifono_caa/features/profiles/domain/profile.dart';

/// Um perfil lido de um backup e as fotos que as pranchas dele usam. Em cada
/// card, `imagePath` é o nome da foto em [photos] (como no `BoardFileData`).
class ProfileBackup {
  const ProfileBackup({required this.profile, this.photos = const {}});

  final NewProfile profile;
  final Map<String, Uint8List> photos;
}

/// Backup geral (ADR-074): todos os perfis num `.privox` versão 3.
///
/// É um ZIP com `pranchas.json` (a lista de perfis), `LICENCA.txt` e, para
/// cada perfil com pranchas, um `.privox` comum em `perfis/<n>.privox`, feito
/// pelo [BoardFileCodec]. O `pranchas.json` leva o mesmo `format` de sempre e
/// `version: 3`, para o aplicativo mais antigo responder "atualize o app" em
/// vez de "arquivo inválido". Nunca leva PIN nem ajustes. Os nomes dos campos
/// são parte do formato: NUNCA mude um nome já publicado.
abstract final class FullBackupCodec {
  static const int version = 3;
  static const String profilesFolder = 'perfis/';

  /// Limite do backup inteiro. Cada perfil ainda respeita os limites do
  /// [BoardFileCodec].
  static const int maxFileBytes = 100 * 1024 * 1024;
  static const int maxProfiles = 100;
  static const int maxManifestBytes = 1024 * 1024;

  static final RegExp _profileEntry = RegExp(r'^perfis/[0-9]{1,3}\.privox$');

  /// Gera o backup. [photos] são as fotos disponíveis de todos os perfis, por
  /// nome. Lança [BoardFileException] ([BoardFileError.tooLarge]) se passar
  /// dos limites.
  static Uint8List encode(
    List<NewProfile> profiles, {
    required String licenseText,
    Map<String, Uint8List> photos = const {},
  }) {
    if (profiles.isEmpty) {
      throw ArgumentError.value(profiles, 'profiles', 'não pode ser vazio');
    }
    if (profiles.length > maxProfiles) _tooLarge();

    final archive = Archive();
    final entries = <Map<String, Object?>>[];
    var total = 0;
    for (var i = 0; i < profiles.length; i++) {
      final profile = profiles[i];
      String? file;
      // Perfil sem pranchas vai só com o nome: um `.privox` vazio não se lê.
      if (profile.boards.isNotEmpty) {
        file = '$profilesFolder${i + 1}.privox';
        final bytes = BoardFileCodec.encode(
          profile.boards,
          licenseText: licenseText,
          photos: photos,
        );
        total += bytes.length;
        if (total > maxFileBytes) _tooLarge();
        archive.addFile(ArchiveFile(file, bytes.length, bytes));
      }
      entries.add({'name': profile.name, 'file': ?file});
    }

    final manifest = utf8.encode(
      jsonEncode({
        'format': BoardFileCodec.format,
        'version': version,
        'profiles': entries,
      }),
    );
    final license = utf8.encode(licenseText);
    archive
      ..addFile(
        ArchiveFile(BoardFileCodec.boardsEntry, manifest.length, manifest),
      )
      ..addFile(
        ArchiveFile(BoardFileCodec.licenseEntry, license.length, license),
      );
    final result = Uint8List.fromList(ZipEncoder().encode(archive));
    if (result.length > maxFileBytes) _tooLarge();
    return result;
  }

  /// `null` = não é um backup: pode ser um arquivo de pranchas comum, e quem
  /// decide é o [BoardFileCodec]. Lança [BoardFileException] se for um backup
  /// com defeito ou grande demais.
  static List<ProfileBackup>? tryDecode(Uint8List bytes) {
    if (bytes.length > maxFileBytes) _tooLarge();
    final Archive archive;
    final Object? root;
    try {
      archive = ZipDecoder().decodeBytes(bytes);
      final manifest = _find(archive, BoardFileCodec.boardsEntry);
      if (manifest == null || manifest.size > maxManifestBytes) return null;
      final content = manifest.readBytes();
      if (content == null || content.length > maxManifestBytes) return null;
      root = jsonDecode(utf8.decode(content));
    } on Object catch (_) {
      return null; // o BoardFileCodec diz o que há de errado
    }
    if (root is! Map<String, Object?> ||
        root['format'] != BoardFileCodec.format ||
        root['version'] != version) {
      return null;
    }
    return _profiles(archive, root['profiles']);
  }

  static List<ProfileBackup> _profiles(Archive archive, Object? value) {
    if (value is! List<Object?> || value.isEmpty) _invalid();
    if (value.length > maxProfiles) _tooLarge();

    final result = <ProfileBackup>[];
    final read = <String>{};
    var total = 0;
    for (final item in value) {
      if (item is! Map<String, Object?>) _invalid();
      final name = item['name'];
      final file = item['file'];
      if (name is! String || file is! String?) _invalid();
      if (file == null) {
        result.add(
          ProfileBackup(profile: NewProfile(name: _cleanName(name))),
        );
        continue;
      }
      // Só os nomes que o app gera, e cada um uma vez.
      if (!_profileEntry.hasMatch(file) || !read.add(file)) _invalid();
      final Uint8List content;
      try {
        final entry = _find(archive, file);
        if (entry == null) _invalid();
        if (entry.size > BoardFileCodec.maxFileBytesWithPhotos) _tooLarge();
        total += entry.size;
        if (total > maxFileBytes) _tooLarge();
        final bytes = entry.readBytes();
        if (bytes == null) _invalid();
        if (bytes.length > BoardFileCodec.maxFileBytesWithPhotos) _tooLarge();
        content = bytes;
      } on BoardFileException {
        rethrow;
      } on Object catch (_) {
        _invalid();
      }
      final data = BoardFileCodec.decodeFile(content);
      result.add(
        ProfileBackup(
          profile: NewProfile(name: _cleanName(name), boards: data.boards),
          photos: data.photos,
        ),
      );
    }
    return result;
  }

  static ArchiveFile? _find(Archive archive, String name) {
    for (final entry in archive) {
      if (entry.isFile && entry.name == name) return entry;
    }
    return null;
  }

  /// Sem espaços nas pontas e no tamanho que o app aceita.
  static String _cleanName(String name) {
    return String.fromCharCodes(
      name.trim().runes.take(Profile.maxNameLength),
    ).trim();
  }

  static Never _invalid() {
    throw const BoardFileException(BoardFileError.invalid);
  }

  static Never _tooLarge() {
    throw const BoardFileException(BoardFileError.tooLarge);
  }
}

/// Nome do arquivo do backup, com a data.
String backupFileName(DateTime date) {
  String two(int value) => value.toString().padLeft(2, '0');
  return 'privox-backup-${date.year}-${two(date.month)}-${two(date.day)}'
      '.privox';
}
