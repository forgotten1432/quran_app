import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:quran_app/data/mushafs.dart';
import 'package:quran_app/data/quran_index.dart';
import 'package:quran_app/services/khatm.dart';
import 'package:quran_app/settings.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('Medine dizini', () {
    test('114 sure, 30 cüz, artan sırada', () {
      expect(madinaSurahs, hasLength(114));
      expect(madinaJuzs, hasLength(30));
      for (final list in [madinaSurahs, madinaJuzs]) {
        for (int i = 1; i < list.length; i++) {
          expect(list[i].page, greaterThanOrEqualTo(list[i - 1].page));
        }
      }
    });

    test('bilinen başlangıç sayfaları', () {
      expect(madinaSurahs[0].page, 1); // Fatiha
      expect(madinaSurahs[1].page, 2); // Bakara
      expect(madinaSurahs[17].page, 293); // Kehf
      expect(madinaSurahs[35].page, 440); // Yasin
      expect(madinaSurahs[66].page, 562); // Mülk
      expect(madinaSurahs[113].page, 604); // Nas
      expect(madinaJuzs[1].page, 22);
      expect(madinaJuzs[29].page, 582);
    });

    test('sure adları ilk mushafla aynı', () {
      for (int i = 0; i < 114; i++) {
        expect(madinaSurahs[i].name, surahs[i].name);
      }
    });

    test('sayfaya göre sure', () {
      expect(sectionForPage(madinaSurahs, 604).name, startsWith('112.'));
      expect(sectionForPage(madinaSurahs, 300).name, startsWith('18.'));
    });
  });

  group('mushaf seçimi', () {
    test('kimliğe göre bulunur, bilinmeyen kimlik ilk mushafa düşer', () {
      expect(mushafById('madina'), same(madinaMushaf));
      expect(mushafById('yok'), same(classicMushaf));
      expect(mushafById(null), same(classicMushaf));
    });

    test('ilk mushaf eski kayıt anahtarlarını kullanır', () {
      expect(classicMushaf.key('last_page'), 'last_page');
      expect(madinaMushaf.key('last_page'), 'last_page_madina');
    });

    test('ayarlarda saklanır', () async {
      final s = await AppSettings.load();
      expect(s.mushafId, 'classic');
      s.mushafId = 'madina';
      expect((await AppSettings.load()).mushafId, 'madina');
    });

    test('her mushafın hatmi ayrı', () async {
      (await KhatmTracker.load()).markRead([1, 2]);
      (await KhatmTracker.load('_madina')).markRead([10]);
      expect((await KhatmTracker.load()).readPages, {1, 2});
      expect((await KhatmTracker.load('_madina')).readPages, {10});
    });
  });
}
