import 'dart:typed_data';

import 'package:flutter/services.dart' show AssetBundle, rootBundle;
import 'package:prifono_caa/features/board_pdf/data/board_pdf_builder.dart';
import 'package:prifono_caa/features/board_pdf/domain/board_pdf_renderer.dart';
import 'package:prifono_caa/features/board_pdf/domain/board_sheet.dart';

/// Gera o PDF com as fontes que vêm nos assets do app.
class AssetBoardPdfRenderer implements BoardPdfRenderer {
  const AssetBoardPdfRenderer({this.bundle});

  /// `null` = os assets do próprio app.
  final AssetBundle? bundle;

  @override
  Future<Uint8List> render(
    BoardSheet sheet, {
    required List<String> footerLines,
  }) async {
    final fonts = await BoardPdfFonts.load(bundle ?? rootBundle);
    return BoardPdfBuilder(fonts: fonts).build(
      sheet,
      footerLines: footerLines,
    );
  }
}
