import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

import 'package:provider/provider.dart';
import '../../logic/providers/settings_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('AYARLAR')),
      body: Consumer<SettingsProvider>(
        builder: (context, settings, child) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildSectionHeader('BİLDİRİMLER'),
              SwitchListTile(
                title: const Text('Erken Hatırlatıcı', style: TextStyle(color: Colors.white)),
                subtitle: const Text('Vakitten 15 dk önce haber ver', style: TextStyle(color: Colors.white70)),
                value: settings.preReminder,
                activeColor: AppColors.primaryGold,
                onChanged: (val) => settings.setPreReminder(val),
              ),
              const Divider(color: Colors.white12),
              _buildSectionHeader('EZAN AYARLARI'),
              ListTile(
                title: const Text('Ezan Makamı', style: TextStyle(color: Colors.white)),
                subtitle: Text(settings.ezanMakam, style: const TextStyle(color: AppColors.primaryGold)),
                trailing: const Icon(Icons.chevron_right, color: Colors.white60),
                onTap: () => _showMakamPicker(context, settings),
              ),
              const Divider(color: Colors.white12),
              _buildSectionHeader('HAKKINDA'),
              const ListTile(
                title: Text('Versiyon', style: TextStyle(color: Colors.white)),
                trailing: Text('1.0.0', style: TextStyle(color: Colors.white60)),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8, left: 16),
      child: Text(
        title,
        style: const TextStyle(color: AppColors.primaryGold, fontWeight: FontWeight.bold, fontSize: 12),
      ),
    );
  }

  void _showMakamPicker(BuildContext context, SettingsProvider settings) {
    final List<String> makams = ['Rast', 'Saba', 'Hicaz'];
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: makams.map((makam) => ListTile(
            title: Text(makam, style: const TextStyle(color: Colors.white)),
            onTap: () {
              settings.setEzanMakam(makam);
              Navigator.pop(context);
            },
            trailing: settings.ezanMakam == makam ? const Icon(Icons.check, color: AppColors.primaryGold) : null,
          )).toList(),
        );
      },
    );
  }
}

