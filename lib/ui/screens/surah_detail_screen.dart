import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/surah.dart';

class SurahDetailScreen extends StatefulWidget {
  final Surah surah;
  const SurahDetailScreen({super.key, required this.surah});

  @override
  State<SurahDetailScreen> createState() => _SurahDetailScreenState();
}

class _SurahDetailScreenState extends State<SurahDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool isPlaying = false;
  int currentAyahIndex = -1;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _audioPlayer.onPositionChanged.listen((p) {
      // Mock highlight logic: change ayah index based on position
      setState(() {
        currentAyahIndex = (p.inSeconds % widget.surah.ayahs.length);
      });
    });
    _audioPlayer.onPlayerStateChanged.listen((s) {
      setState(() {
        isPlaying = s == PlayerState.playing;
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.surah.name),
        backgroundColor: AppColors.darkGreen,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: AppColors.primaryGold,
          tabs: const [
            Tab(text: 'Ezberle'),
            Tab(text: 'Anlam & Tefsir'),
            Tab(text: 'Faziletler'),
            Tab(text: 'Mucizeler'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildEzberleTab(),
          _buildTextTab('Anlam ve İniş Sebebi', widget.surah.tafsir),
          _buildTextTab('Surenin Faziletleri', widget.surah.virtues),
          _buildScienceTab(),
        ],
      ),
    );
  }

  Widget _buildEzberleTab() {
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(24),
            itemCount: widget.surah.ayahs.length,
            itemBuilder: (context, index) {
              final isHighlighted = index == currentAyahIndex;
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isHighlighted ? AppColors.primaryGold.withOpacity(0.1) : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  border: isHighlighted ? Border.all(color: AppColors.primaryGold) : null,
                ),
                child: Text(
                  widget.surah.ayahs[index],
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 24,
                    color: isHighlighted ? AppColors.primaryGold : Colors.white,
                    fontFamily: 'Amiri', // Assuming an Arabic font is loaded
                  ),
                ),
              );
            },
          ),
        ),
        _buildAudioControls(),
      ],
    );
  }

  Widget _buildAudioControls() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: AppColors.surface,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: Icon(isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled),
            color: AppColors.primaryGold,
            iconSize: 64,
            onPressed: () {
              if (isPlaying) {
                _audioPlayer.pause();
              } else {
                _audioPlayer.play(AssetSource(widget.surah.audioPath));
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.replay),
            color: Colors.white,
            onPressed: () => _audioPlayer.seek(Duration.zero),
          ),
        ],
      ),
    );
  }

  Widget _buildTextTab(String title, String content) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: AppColors.primaryGold, fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Text(content, style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.6)),
        ],
      ),
    );
  }

  Widget _buildScienceTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.auto_awesome, color: AppColors.primaryGold),
              SizedBox(width: 8),
              Text('BİLİM VE MATEMATİKSEL KODLAR', 
                style: TextStyle(color: AppColors.primaryGold, fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.primaryGold.withOpacity(0.3)),
            ),
            child: Text(
              widget.surah.scientificMiracle,
              style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.8),
            ),
          ),
          const SizedBox(height: 32),
          const Image(image: NetworkImage('https://via.placeholder.com/400x200?text=Miracle+Visual+Infographic')), // Placeholder
        ],
      ),
    );
  }
}
