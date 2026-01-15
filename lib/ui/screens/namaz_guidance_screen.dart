import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/namaz_step.dart';
import '../../logic/services/namaz_engine.dart';
import '../../data/datasources/namaz_data.dart';
import '../../data/datasources/database_service.dart';
import '../widgets/success_dialog.dart';

class NamazGuidanceScreen extends StatefulWidget {
  final String prayerName;
  
  const NamazGuidanceScreen({super.key, required this.prayerName});

  @override
  State<NamazGuidanceScreen> createState() => _NamazGuidanceScreenState();
}

class _NamazGuidanceScreenState extends State<NamazGuidanceScreen> {
  late NamazEngine _engine;
  NamazStep? currentStep;
  bool isFinished = false;

  @override
  void initState() {
    super.initState();
    _engine = NamazEngine();
    _engine.onStepChanged = (step) {
      setState(() {
        currentStep = step;
      });
    };
    _engine.onFinished = () async {
      setState(() {
        isFinished = true;
      });
      await DatabaseService.logPrayer(widget.prayerName, true);
      
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const SuccessDialog(),
        );
      }
    };
    
    // Auto-start based on passed prayer name
    final steps = NamazData.getByName(widget.prayerName);
    _engine.startPrayer(steps);
  }

  @override
  void dispose() {
    _engine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.prayerName),
        backgroundColor: Colors.transparent,
      ),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.darkGreen, AppColors.background],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isFinished) ...[
              const Icon(Icons.check_circle_outline, color: AppColors.primaryGold, size: 80),
              const SizedBox(height: 24),
              Text('Allah Kabul Etsin', style: Theme.of(context).textTheme.headlineMedium),
            ] else if (currentStep != null) ...[
              _buildStepIcon(currentStep!.action),
              const SizedBox(height: 32),
              Text(
                currentStep!.label,
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 16),
              const Text(
                'Sesli Rehber Aktif...',
                style: TextStyle(color: Colors.white70),
              ),
              if (currentStep!.smartDelay > Duration.zero) ...[
                const SizedBox(height: 16),
                const Text(
                  'Tesbihat Bekleniyor...',
                  style: TextStyle(color: AppColors.primaryGold, fontStyle: FontStyle.italic),
                ),
              ],
            ] else ...[
              const CircularProgressIndicator(color: AppColors.primaryGold),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStepIcon(NamazAction action) {
    IconData icon;
    switch (action) {
      case NamazAction.iftitahTekbiri: icon = Icons.pan_tool_alt; break;
      case NamazAction.kiyam: icon = Icons.accessibility_new; break;
      case NamazAction.ruku: icon = Icons.south; break;
      case NamazAction.secde: icon = Icons.keyboard_double_arrow_down; break;
      case NamazAction.tahiyyat:
      case NamazAction.kadeiAhira: icon = Icons.airline_seat_recline_extra; break;
      case NamazAction.selam: icon = Icons.sync_alt; break;
    }
    return Icon(icon, color: AppColors.primaryGold, size: 100);
  }
}
