import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../data/datasources/library_data.dart';
import '../../data/models/library_item.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('KÜTÜPHANE'),
          bottom: const TabBar(
            tabs: [
              Tab(text: '40 Hadis'),
              Tab(text: 'Esmaül Hüsna'),
              Tab(text: 'Cevşen'),
            ],
            indicatorColor: AppColors.primaryGold,
            labelColor: AppColors.primaryGold,
            unselectedLabelColor: Colors.white60,
          ),
        ),
        body: TabBarView(
          children: [
            _buildList(LibraryData.get40Hadith()),
            _buildList(LibraryData.getEsmaUlHusna()),
            const Center(child: Text('Cevşen Yakında...', style: TextStyle(color: Colors.white70))),
          ],
        ),
      ),
    );
  }

  Widget _buildList(List<LibraryItem> items) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return Card(
          color: AppColors.surface,
          margin: const EdgeInsets.bottom(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: Border.all(color: AppColors.primaryGold.withOpacity(0.2)),
          ),
          child: ExpansionTile(
            title: Text(
              item.title,
              style: const TextStyle(color: AppColors.primaryGold, fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              item.translation,
              style: const TextStyle(color: Colors.white70),
            ),
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      item.originalText,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontFamily: 'Regular', // Standard Arabic font
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      item.description,
                      style: const TextStyle(color: Colors.white),
                    ),
                    if (item is Hadith) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Kaynak: ${item.source}',
                        textAlign: TextAlign.right,
                        style: const TextStyle(color: AppColors.primaryGold, fontStyle: FontStyle.italic),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
