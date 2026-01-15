import '../models/namaz_step.dart';

class NamazData {
  static List<NamazStep> getSabahFarz() {
    return [
      NamazStep(
        label: 'İftitah Tekbiri',
        action: NamazAction.iftitahTekbiri,
        audioPath: 'audio/tekbir.mp3',
      ),
      NamazStep(
        label: 'Kıyam',
        action: NamazAction.kiyam,
        audioPath: 'audio/fatiha_zammi_sure.mp3',
      ),
      NamazStep(
        label: 'Rükû',
        action: NamazAction.ruku,
        audioPath: 'audio/ruku.mp3',
        smartDelay: const Duration(seconds: 6), // Delay for tesbihat
      ),
      NamazStep(
        label: 'Secde 1',
        action: NamazAction.secde,
        audioPath: 'audio/secde.mp3',
        smartDelay: const Duration(seconds: 5),
      ),
      NamazStep(
        label: 'Secde 2',
        action: NamazAction.secde,
        audioPath: 'audio/secde.mp3',
        smartDelay: const Duration(seconds: 5),
      ),
      // ... more steps for 2nd rakat and tahiyyat ...
  static List<NamazStep> getDhuhrFarz() {
    return [
      NamazStep(label: 'Niyet', action: NamazAction.iftitahTekbiri, audioPath: 'audio/niyet_ogle.mp3'),
      NamazStep(label: 'İftitah Tekbiri', action: NamazAction.iftitahTekbiri, audioPath: 'audio/tekbir.mp3'),
      NamazStep(label: '1. Rekat Kıyam', action: NamazAction.kiyam, audioPath: 'audio/fatiha_zammi_sure.mp3'),
      NamazStep(label: 'Rükû', action: NamazAction.ruku, audioPath: 'audio/ruku.mp3', smartDelay: const Duration(seconds: 7)),
      NamazStep(label: 'Secde 1', action: NamazAction.secde, audioPath: 'audio/secde.mp3', smartDelay: const Duration(seconds: 5)),
      NamazStep(label: 'Secde 2', action: NamazAction.secde, audioPath: 'audio/secde.mp3', smartDelay: const Duration(seconds: 5)),
      // ... simplified for demo ...
      NamazStep(label: 'Kade-i Ahira', action: NamazAction.kadeiAhira, audioPath: 'audio/ettehiyyatu_salli_barik.mp3'),
      NamazStep(label: 'Selam', action: NamazAction.selam, audioPath: 'audio/selam.mp3'),
    ];
  }

  static List<NamazStep> getByName(String name) {
    if (name.contains('Öğle')) return getDhuhrFarz();
    return getSabahFarz();
  }
}
