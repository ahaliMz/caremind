import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import '../api_client.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/app_button.dart';
import '../locale_state.dart';
import 'dart:convert';
import 'package:intl/intl.dart';
import 'elderly_record_memory_screen.dart';
import '../widgets/memory_image_view.dart';
import '../services/offline_cache_service.dart';

class ElderlyTimelineScreen extends StatefulWidget {
  const ElderlyTimelineScreen({super.key});

  @override
  State<ElderlyTimelineScreen> createState() => _ElderlyTimelineScreenState();
}

class _ElderlyTimelineScreenState extends State<ElderlyTimelineScreen> {
  List _memories = [];
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = true;
  bool _isOffline = false;

  @override
  void initState() {
    super.initState();
    _loadMemories();
  }

  Future<void> _loadMemories() async {
    setState(() => _loading = true);
    try {
      final response = await ApiClient.get('/memories');
      if (response.statusCode == 200 && mounted) {
        final dynamic decoded = jsonDecode(response.body);
        final List list = decoded is List ? decoded : [];
        // Strip heavy image_data before persisting to secure storage cache
        final lightCache = list.map((item) {
          if (item is Map) {
            final copy = Map<String, dynamic>.from(item);
            copy.remove('image_data');
            return copy;
          }
          return item;
        }).toList();
        await OfflineCacheService.cacheMemories(lightCache);
        if (mounted) {
          setState(() {
            _memories = list;
            _hasMore = list.length >= 20;
            _isOffline = false;
            _loading = false;
          });
        }
        return;
      }
    } catch (_) {}

    // Fallback to cache if network failed or server returned non-200
    try {
      final cached = await OfflineCacheService.getCachedMemories();
      if (cached.isNotEmpty && mounted) {
        setState(() {
          _memories = cached;
          _isOffline = true;
          _loading = false;
        });
        return;
      }
    } catch (_) {}

    if (mounted) setState(() => _loading = false);
  }

  Future<void> _loadMoreMemories() async {
    if (_loadingMore || !_hasMore || _memories.isEmpty) return;
    final lastId = _memories.last['id'];
    if (lastId == null) return;

    setState(() => _loadingMore = true);
    try {
      final response = await ApiClient.get('/memories?limit=20&before=$lastId');
      if (response.statusCode == 200 && mounted) {
        final dynamic decoded = jsonDecode(response.body);
        final List more = decoded is List ? decoded : [];
        setState(() {
          _memories.addAll(more);
          _hasMore = more.length >= 20;
        });
      }
    } catch (_) {
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  Future<void> _editMemory(Map mem) async {
    if (_isOffline) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.t('অফলাইনে এডিট করা যাবে না।', 'Cannot edit while offline.'))),
      );
      return;
    }
    final memId = mem['id'];
    if (memId == null) return;

    final textCtrl = TextEditingController(text: mem['raw_text']?.toString() ?? '');
    bool saving = false;

    final updated = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
            return Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 24 + bottomInset),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(Iconsax.edit_2, color: AppTheme.primaryDark),
                      const SizedBox(width: 10),
                      Text(
                        context.t('স্মৃতি সম্পাদনা করুন', 'Edit Memory'),
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.textDark),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: textCtrl,
                    minLines: 3,
                    maxLines: 6,
                    decoration: InputDecoration(
                      labelText: context.t('স্মৃতির বিবরণ', 'Memory Details'),
                    ),
                  ),
                  const SizedBox(height: 18),
                  AppButton(
                    text: context.t('আপডেট সংরক্ষণ করুন', 'Save Changes'),
                    isLoading: saving,
                    type: AppButtonType.primary,
                    onPressed: saving
                        ? null
                        : () async {
                            final clean = textCtrl.text.trim();
                            if (clean.isEmpty) return;
                            setSheetState(() => saving = true);
                            final res = await ApiClient.patch('/memories/$memId', {'raw_text': clean});
                            if (!ctx.mounted) return;
                            if (res.statusCode == 200) {
                              Navigator.pop(ctx, true);
                            } else {
                              setSheetState(() => saving = false);
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                SnackBar(content: Text(ctx.t('আপডেট করা যায়নি।', 'Failed to update memory.'))),
                              );
                            }
                          },
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    if (updated == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.t('স্মৃতি আপডেট হয়েছে।', 'Memory updated.'))),
      );
      _loadMemories();
    }
  }

  Future<void> _deleteMemory(Map mem) async {
    if (_isOffline) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.t('অফলাইনে ডিলিট করা যাবে না।', 'Cannot delete while offline.'))),
      );
      return;
    }
    final memId = mem['id'];
    if (memId == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.t('স্মৃতি মুছে ফেলুন', 'Delete Memory')),
        content: Text(
          context.t('আপনি কি এই সংরক্ষিত স্মৃতিটি মুছে ফেলতে চান?', 'Do you want to delete this saved memory?'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.t('না', 'Cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.dangerSOS),
            child: Text(context.t('হ্যাঁ, মুছুন', 'Delete')),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final res = await ApiClient.delete('/memories/$memId');
    if (!mounted) return;
    if (res.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.t('স্মৃতিটি মুছে ফেলা হয়েছে।', 'Memory deleted.'))),
      );
      _loadMemories();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.t('স্মৃতি মুছে ফেলা যায়নি।', 'Failed to delete memory.'))),
      );
    }
  }

  void _showFullImage(BuildContext context, String base64Str) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            MemoryImageView(
              base64Data: base64Str,
              fit: BoxFit.contain,
              borderRadius: BorderRadius.circular(16),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, color: Colors.white, size: 22),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          context.t('সংরক্ষিত স্মৃতিকথা', 'Saved Memories'),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          const LanguageToggle(),
          IconButton(
            icon: const Icon(Iconsax.add, color: AppTheme.primary, size: 28),
            tooltip: context.t('নতুন স্মৃতি যোগ করুন', 'Add New Memory'),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ElderlyRecordMemoryScreen()),
              );
              _loadMemories();
            },
          ),
        ],
      ),
      body: SafeArea(
        child: AppShell(
          maxWidth: 540,
          child: Column(
            children: [
              if (_isOffline)
                Container(
                  width: double.infinity,
                  color: const Color(0xFFFEF3C7),
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  child: Row(
                    children: [
                      const Icon(Icons.cloud_off_rounded, size: 16, color: Color(0xFFD97706)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          context.t('অফলাইন মোড: সংরক্ষিত স্মৃতি দেখানো হচ্ছে', 'Offline mode: Showing cached memories'),
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF92400E)),
                        ),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : RefreshIndicator(
                  onRefresh: _loadMemories,
                  child: _memories.isEmpty
                      ? Center(
                          child: SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.all(32),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEEF2FF),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Iconsax.archive_book, size: 54, color: Color(0xFF6366F1)),
                                ),
                                const SizedBox(height: 18),
                                Text(
                                  context.t('কোনো স্মৃতি এখনও সংরক্ষিত নেই', 'No memories saved yet'),
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF1E293B)),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  context.t(
                                    'কথা বলে বা লিখে আপনার প্রথম স্মৃতি সংরক্ষণ করুন।',
                                    'Save your first memory by speaking or typing.',
                                  ),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 14, color: Color(0xFF64748B)),
                                ),
                                const SizedBox(height: 24),
                                AppButton(
                                  text: context.t('নতুন স্মৃতি লিখুন', 'Write New Memory'),
                                  icon: const Icon(Iconsax.add, color: Colors.white, size: 18),
                                  backgroundColor: const Color(0xFF4F46E5),
                                  isFullWidth: false,
                                  onPressed: () async {
                                    await Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (_) => const ElderlyRecordMemoryScreen()),
                                    );
                                    _loadMemories();
                                  },
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(20),
                          itemCount: _memories.length + (_hasMore && !_isOffline ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index == _memories.length) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                child: AppButton(
                                  text: context.t('আরও স্মৃতি দেখুন', 'Load More Memories'),
                                  type: AppButtonType.secondary,
                                  isLoading: _loadingMore,
                                  onPressed: _loadingMore ? null : _loadMoreMemories,
                                ),
                              );
                            }
                            final mem = _memories[index];
                            final dateStr = mem['created_at'];
                            final date = (dateStr != null ? DateTime.tryParse(dateStr.toString()) : null)?.toLocal() ?? DateTime.now();
                            final formattedDate = DateFormat('dd MMMM yyyy, hh:mm a').format(date);

                            return Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.02),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFEEF2FF),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: const Icon(Iconsax.book_saved, color: Color(0xFF4F46E5), size: 16),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          formattedDate,
                                          style: const TextStyle(
                                            color: Color(0xFF64748B),
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                      PopupMenuButton<String>(
                                        tooltip: context.t('এডিট / ডিলিট', 'Edit / Delete'),
                                        icon: const Icon(Icons.more_vert_rounded, color: Color(0xFF64748B), size: 21),
                                        onSelected: (action) {
                                          if (action == 'edit') {
                                            _editMemory(Map<String, dynamic>.from(mem as Map));
                                          } else if (action == 'delete') {
                                            _deleteMemory(Map<String, dynamic>.from(mem as Map));
                                          }
                                        },
                                        itemBuilder: (ctx) => [
                                          PopupMenuItem(
                                            value: 'edit',
                                            child: Row(
                                              children: [
                                                const Icon(Iconsax.edit_2, size: 18, color: AppTheme.primaryDark),
                                                const SizedBox(width: 10),
                                                Text(context.t('এডিট করুন', 'Edit')),
                                              ],
                                            ),
                                          ),
                                          PopupMenuItem(
                                            value: 'delete',
                                            child: Row(
                                              children: [
                                                const Icon(Iconsax.trash, size: 18, color: AppTheme.dangerSOS),
                                                const SizedBox(width: 10),
                                                Text(
                                                  context.t('ডিলিট করুন', 'Delete'),
                                                  style: const TextStyle(color: AppTheme.dangerSOS),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    mem['raw_text'] ?? '',
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF0F172A),
                                      height: 1.4,
                                    ),
                                  ),
                                  if (mem['image_data'] != null && mem['image_data'].toString().isNotEmpty) ...[
                                    const SizedBox(height: 12),
                                    GestureDetector(
                                      onTap: () => _showFullImage(context, mem['image_data']),
                                      child: MemoryImageView(
                                        base64Data: mem['image_data'],
                                        height: 190,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
