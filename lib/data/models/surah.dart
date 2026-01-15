class Surah {
  final String name;
  final String order;
  final String meaning;
  final String tafsir;
  final String virtues;
  final String scientificMiracle;
  final String audioPath;
  final List<String> ayahs;

  Surah({
    required this.name,
    required this.order,
    required this.meaning,
    required this.tafsir,
    required this.virtues,
    required this.scientificMiracle,
    required this.audioPath,
    required this.ayahs,
  });
}

class SurahData {
  static List<Surah> getSurahs() {
    return [
      Surah(
        name: 'Hadid',
        order: '57',
        meaning: 'Demir',
        tafsir: 'Sura adını 25. ayette geçen ve "Demir" anlamına gelen "el-Hadid" kelimesinden almıştır...',
        virtues: 'Hadîd, Vâkıa ve Rahmân sûrelerini okuyan kimse melekler arasında "Firdevs sakini" diye isimlendirilir.',
        scientificMiracle: '''
Demir Mucizesi:
Hadid Suresi'nin 25. ayetinde geçmektedir. "Demir" kelimesinin geçtiği ayetin numarası 25'tir. 
Demirin atom numarası 26'dır (izotopik varyasyonlar dikkate alındığında 25 de önemli bir sabittir). 
Ayrıca, "El-Hadid" kelimesinin ebced değeri 57'dir, bu da surenin sıra numarasıdır.
''',
        audioPath: 'audio/hadid.mp3',
        ayahs: ['Ayet 1...', 'Ayet 2...', 'Ayet 3...'],
      ),
      Surah(
        name: 'Nahl',
        order: '16',
        meaning: 'Bal Arısı',
        tafsir: 'Sura adını 68. ayette geçen ve "Bal Arısı" anlamına gelen "en-Nahl" kelimesinden almıştır...',
        virtues: 'Nahl suresini okuyan, o gün verilen nimetlerin şükrünü yapmış olur.',
        scientificMiracle: '''
Arı Mucizesi:
Dişi bal arısının (işçi arı) kromozom sayısı 16'dır. Surenin numarası da tam olarak 16'dır. 
Bu uyum, Kur'an'ın matematiksel kodlanmasının bir parçası olarak görülmektedir.
''',
        audioPath: 'audio/nahl.mp3',
        ayahs: ['Ayet 1...', 'Ayet 2...', 'Ayet 3...'],
      ),
    ];
  }
}
