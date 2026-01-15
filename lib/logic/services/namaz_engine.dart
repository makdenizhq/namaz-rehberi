import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import '../../data/models/namaz_step.dart';

class NamazEngine {
  final AudioPlayer _audioPlayer = AudioPlayer();
  List<NamazStep> _steps = [];
  int _currentIndex = 0;
  bool _isPlaying = false;

  // Callbacks for UI
  Function(NamazStep)? onStepChanged;
  Function()? onFinished;
  Function(bool)? onLoadingChanged;

  NamazEngine() {
    _audioPlayer.onPlayerComplete.listen((event) {
      _handleStepCompletion();
    });
  }

  void startPrayer(List<NamazStep> steps) {
    _steps = steps;
    _currentIndex = 0;
    _isPlaying = true;
    _playCurrentStep();
  }

  Future<void> _playCurrentStep() async {
    if (_currentIndex >= _steps.length) {
      _isPlaying = false;
      onFinished?.call();
      return;
    }

    NamazStep currentStep = _steps[_currentIndex];
    onStepChanged?.call(currentStep);

    try {
      await _audioPlayer.play(AssetSource(currentStep.audioPath));
    } catch (e) {
      print("Error playing audio: $e");
      // Optionally skip or handle error
      _handleStepCompletion();
    }
  }

  void _handleStepCompletion() {
    if (!_isPlaying) return;

    NamazStep currentStep = _steps[_currentIndex];
    
    if (currentStep.smartDelay > Duration.zero) {
      // Wait for smart delay before moving to next step
      Timer(currentStep.smartDelay, () {
        _moveToNextStep();
      });
    } else {
      _moveToNextStep();
    }
  }

  void _moveToNextStep() {
    _currentIndex++;
    _playCurrentStep();
  }

  void stop() {
    _isPlaying = false;
    _audioPlayer.stop();
  }

  void pause() {
    _audioPlayer.pause();
  }

  void resume() {
    _audioPlayer.resume();
  }

  void dispose() {
    _audioPlayer.dispose();
  }
}
