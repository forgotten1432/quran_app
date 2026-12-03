import 'quran_index.dart';

/// Uygulamadaki bir mushaf baskısı (PDF dosyası ve görüntüleme ayarları).
class MushafEdition {
  const MushafEdition({
    required this.id,
    required this.name,
    required this.description,
    required this.assetPath,
    required this.pageOffset,
    required this.surahs,
    required this.juzs,
    this.storageSuffix = '',
    this.stretchFactor = 1.0,
    this.portraitScale = 1.0,
  });

  final String id;

  /// Arayüzde gösterilen ad (Uygurca).
  final String name;
  final String description;
  final String assetPath;

  /// Mushafın 1. sayfasından önceki PDF sayfası sayısı (kapak vb.).
  final int pageOffset;
  final List<QuranSection> surahs;
  final List<QuranSection> juzs;

  /// Kayıt anahtarlarına eklenen son ek (son sayfa, yer imleri, hatim).
  /// İlk mushaf eski kayıtlarla uyumlu kalsın diye boş.
  final String storageSuffix;

  /// Sayfanın dikeyde uzatılma oranı (görsel ayar).
  final double stretchFactor;

  /// Dikey modda kenar boşluklarını kırpmak için büyütme oranı.
  final double portraitScale;

  String key(String base) => '$base$storageSuffix';
}

final MushafEdition classicMushaf = MushafEdition(
  id: 'classic',
  name: "ئەسلىي مۇسھەپ",
  description: "ئىلگىرىكى نۇسخا",
  assetPath: 'assets/quran.pdf',
  pageOffset: 5,
  surahs: surahs,
  juzs: juzs,
  stretchFactor: 1.035,
  portraitScale: 1.15,
);

final MushafEdition madinaMushaf = MushafEdition(
  id: 'madina',
  name: "مەدىنە مۇسھەپى",
  description: "پادىشاھ فەھد مەتبەئەسى · ھەفس · 604 بەت",
  assetPath: 'assets/madina_hd.pdf',
  pageOffset: 0,
  surahs: madinaSurahs,
  juzs: madinaJuzs,
  storageSuffix: '_madina',
);

final List<MushafEdition> mushafEditions = [classicMushaf, madinaMushaf];

MushafEdition mushafById(String? id) => mushafEditions.firstWhere(
      (m) => m.id == id,
      orElse: () => classicMushaf,
    );
