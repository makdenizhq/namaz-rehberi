import '../models/library_item.dart';

class LibraryData {
  static List<Hadith> get40Hadith() {
    return [
      Hadith(
        title: 'Niyet',
        originalText: 'إِنَّمَا الْأَعْمَالُ بِالنِّيَّاتِ',
        translation: 'Ameller niyetlere göredir.',
        description: 'Herkesin yaptığı işten elde edeceği şey niyetine bağlıdır.',
        source: 'Buhari, Müslim',
      ),
      Hadith(
        title: 'Güzel Ahlak',
        originalText: 'أكمل المؤمنين إيماناً أحسنهم خلقاً',
        translation: 'Müminlerin iman bakımından en kemali, ahlakı en güzel olanıdır.',
        description: 'İslam, güzel ahlakı imanın bir olgunluk nişanesi olarak görür.',
        source: 'Tirmizi',
      ),
    ];
  }

  static List<EsmaUlHusna> getEsmaUlHusna() {
    return [
      EsmaUlHusna(
        order: 1,
        title: 'Allah',
        originalText: 'الله',
        translation: 'Celle Celaluhu',
        description: 'Eşi benzeri olmayan, tek ilah, her şeyin yaratıcısı.',
      ),
      EsmaUlHusna(
        order: 2,
        title: 'Er-Rahmân',
        originalText: 'الرَّحْمَنُ',
        translation: 'Esirgeyen',
        description: 'Dünyada bütün mahlukata merhamet eden.',
      ),
      EsmaUlHusna(
        order: 3,
        title: 'Er-Rahîm',
        originalText: 'الرَّحِيمُ',
        translation: 'Bağışlayan',
        description: 'Ahirette sadece müminlere merhamet eden.',
      ),
    ];
  }
}
