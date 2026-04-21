import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:exterior_ai/core/constants.dart';
import 'package:exterior_ai/mock/mock_history.dart';
import 'package:exterior_ai/features/result/result_screen.dart';
import 'package:exterior_ai/widgets/warm_glass_container.dart';
import 'package:share_plus/share_plus.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:typed_data';

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  List<HistoryItem> _items = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> historyList =
        prefs.getStringList(AppConstants.keyHistoryItems) ?? [];

    final List<HistoryItem> savedItems = [];
    for (final jsonStr in historyList) {
      try {
        final Map<String, dynamic> map = jsonDecode(jsonStr);
        savedItems.add(HistoryItem(
          id: map['id'] as String,
          date: DateTime.parse(map['date'] as String),
          imageUrl: map['imageUrl'] as String,
          // Prefer the new key, fall back to old key for backward compat
          localImagePath: map['localImagePath'] as String?,
          originalImageUrl: map['originalImageUrl'] as String?,
          styleName: map['styleName'] as String,
          moodName: map['moodName'] as String,
        ));
      } catch (_) {
        // Ignore malformed items
      }
    }

    // Merge with mock items then sort newest-first
    final allItems = [...savedItems];
    allItems.sort((a, b) => b.date.compareTo(a.date));

    if (mounted) {
      setState(() {
        _items = allItems;
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteItem(String id) async {
    setState(() => _items.removeWhere((item) => item.id == id));

    final prefs = await SharedPreferences.getInstance();
    final List<String> historyList =
        prefs.getStringList(AppConstants.keyHistoryItems) ?? [];

    final updatedList = historyList.where((str) {
      try {
        final map = jsonDecode(str) as Map<String, dynamic>;
        return map['id'] != id;
      } catch (_) {
        return false;
      }
    }).toList();

    await prefs.setStringList(AppConstants.keyHistoryItems, updatedList);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.book_outlined,
              size: 64,
              color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.3),
            ),
            const Gap(16),
            Text(
              'Your café stories will live here.',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.textTheme.bodyLarge?.color?.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Exterior Journal',
          style: theme.textTheme.displayMedium?.copyWith(fontSize: 24),
        ),
        centerTitle: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: _loadHistory,
        color: theme.primaryColor,
        backgroundColor: theme.colorScheme.surface,
        child: _items.isEmpty
            ? SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(top: 100),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.book_outlined,
                        size: 64,
                        color: theme.textTheme.bodyMedium?.color
                            ?.withValues(alpha: 0.3),
                      ),
                      const Gap(16),
                      Text(
                        'Your café stories will live here.',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.textTheme.bodyLarge?.color
                              ?.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(24),
                itemCount: _items.length,
                separatorBuilder: (context, index) => const Gap(24),
                itemBuilder: (context, index) {
                  final item = _items[index];
                  return Dismissible(
                    key: Key(item.id),
                    direction: DismissDirection.endToStart,
                    onDismissed: (_) => _deleteItem(item.id),
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 24),
                      color: Colors.red.withValues(alpha: 0.1),
                      child: const Icon(Icons.delete_outline, color: Colors.red),
                    ),
                    child: GestureDetector(
                      onTap: () {
                        // Determine before image: prefer local path, fall back to network URL
                        final localPath = item.localImagePath;
                        final beforeUrl =
                            item.originalImageUrl ?? item.imageUrl;

                        // Only navigate if we have a valid before image
                        if (localPath != null && File(localPath).existsSync()) {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ResultScreen(
                                localImagePath: localPath,
                                resultImageUrl: item.imageUrl,
                                styleName: item.styleName,
                                moodName: item.moodName,
                              ),
                            ),
                          );
                        } else {
                          // Mock items or items without local path: show detail dialog
                          _showHistoryDetail(context, item, beforeUrl);
                        }
                      },
                      child: Hero(
                        tag: 'journal_${item.id}',
                        child: WarmGlassContainer(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Result image (generated)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: _buildImageWidget(item.imageUrl),
                              ),
                              const Gap(16),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.styleName,
                                            style: theme.textTheme.labelLarge,
                                          ),
                                          Text(
                                            item.moodName,
                                            style: theme.textTheme.bodySmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      _formatDate(item.date),
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: theme.textTheme.bodySmall?.color
                                            ?.withValues(alpha: 0.6),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  )
                      .animate()
                      .fadeIn(delay: (index * 100).ms)
                      .slideY(begin: 0.1, end: 0);
                },
              ),
      ),
    );
  }

  Widget _buildImageWidget(String imageUrl) {
    return Image.network(
      imageUrl,
      height: 200,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (ctx, err, st) => Container(
        height: 200,
        width: double.infinity,
        color: Colors.grey[300],
        child: const Center(child: Icon(Icons.broken_image)),
      ),
      loadingBuilder: (ctx, child, progress) {
        if (progress == null) return child;
        return Container(
          height: 200,
          width: double.infinity,
          color: Colors.grey[200],
          child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
        );
      },
    );
  }

  Future<void> _shareResult(String url) async {
    try {
      final response = await Dio().get(url, options: Options(responseType: ResponseType.bytes));
      final temp = await getTemporaryDirectory();
      final path = '${temp.path}/share_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await File(path).writeAsBytes(response.data);
      await Share.shareXFiles([XFile(path)], text: 'My Exterior AI Redesign! 🏠');
    } catch (_) {}
  }

  Future<void> _downloadResult(String url) async {
    try {
      final response = await Dio().get(url, options: Options(responseType: ResponseType.bytes));
      await ImageGallerySaver.saveImage(Uint8List.fromList(response.data));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved to Gallery!')));
      }
    } catch (_) {}
  }

  void _showHistoryDetail(
      BuildContext context, HistoryItem item, String beforeUrl) {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: theme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item.styleName,
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800)),
            const Gap(4),
            Text(item.moodName, style: theme.textTheme.bodyMedium),
            const Gap(20),
            Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      const Text('Before',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      const Gap(8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(beforeUrl,
                            height: 140, fit: BoxFit.cover),
                      ),
                    ],
                  ),
                ),
                const Gap(12),
                Expanded(
                  child: Column(
                    children: [
                      const Text('After',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      const Gap(8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(item.imageUrl,
                            height: 140, fit: BoxFit.cover),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Gap(24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _shareResult(item.imageUrl),
                    icon: const Icon(Icons.share, size: 18),
                    label: const Text('Share'),
                  ),
                ),
                const Gap(12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _downloadResult(item.imageUrl),
                    icon: const Icon(Icons.download, size: 18),
                    label: const Text('Download'),
                  ),
                ),
              ],
            ),
            const Gap(16),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[date.month - 1]} ${date.day}';
  }
}
