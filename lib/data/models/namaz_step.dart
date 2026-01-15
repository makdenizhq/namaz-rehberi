enum NamazAction {
  kiyam,
  ruku,
  secde,
  tahiyyat,
  iftitahTekbiri,
  kadeiAhira,
  selam
}

class NamazStep {
  final String label;
  final NamazAction action;
  final String audioPath;
  final Duration smartDelay; // Delay after audio finishes (e.g., for tesbihat)

  NamazStep({
    required this.label,
    required this.action,
    required this.audioPath,
    this.smartDelay = Duration.zero,
  });
}
