import 'package:speech_to_text/speech_to_text.dart';

class VoiceService {
  final SpeechToText _speech = SpeechToText();
  bool _available = false;

  Future<bool> init() async {
    _available = await _speech.initialize(
      onError: (error) => print('STT Error: $error'),
      onStatus: (status) => print('STT Status: $status'),
    );
    return _available;
  }

  void startListening(Function(String) onResult) {
    if (!_available) return;
    _speech.listen(onResult: (result) => onResult(result.recognizedWords));
  }

  void stopListening() {
    _speech.stop();
  }

  bool get isListening => _speech.isListening;
}
