import 'package:flutter_test/flutter_test.dart';
import 'package:prifono_caa/features/boards/domain/board_card.dart';
import 'package:prifono_caa/features/boards/domain/word_class.dart';
import 'package:prifono_caa/features/sentence/domain/sentence_item.dart';

void main() {
  group('SentenceItem e a classe gramatical (E5-4b)', () {
    test('fromContent leva a classe do card', () {
      final item = SentenceItem.fromContent(
        const CardContent(label: 'Eu', wordClass: WordClass.pronoun),
      );

      expect(item.wordClass, WordClass.pronoun);
    });

    test('a classe entra na igualdade', () {
      const a = SentenceItem(
        label: 'Eu',
        speech: 'Eu',
        wordClass: WordClass.pronoun,
      );

      expect(
        a,
        const SentenceItem(
          label: 'Eu',
          speech: 'Eu',
          wordClass: WordClass.pronoun,
        ),
      );
      expect(a == const SentenceItem(label: 'Eu', speech: 'Eu'), isFalse);
    });
  });

  group('SentenceItem e a foto do card (E9-2)', () {
    const photo = '00000000000000000000000000000001.jpg';

    test('fromContent leva a foto do card', () {
      final item = SentenceItem.fromContent(
        const CardContent(label: 'Mamãe', imagePath: photo),
      );

      expect(item.imagePath, photo);
      expect(item.symbol, isNull);
    });

    test('a foto entra na igualdade e no hash', () {
      const a = SentenceItem(label: 'Mamãe', speech: 'Mamãe', imagePath: photo);
      const same =
          SentenceItem(label: 'Mamãe', speech: 'Mamãe', imagePath: photo);

      expect(a, same);
      expect(a.hashCode, same.hashCode);
      expect(
        a == const SentenceItem(label: 'Mamãe', speech: 'Mamãe'),
        isFalse,
      );
    });
  });
}
