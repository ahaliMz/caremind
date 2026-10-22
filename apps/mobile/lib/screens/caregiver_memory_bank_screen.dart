import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';
import '../api_client.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/app_button.dart';
import '../locale_state.dart';

class CaregiverMemoryBankScreen extends StatefulWidget {
  final bool isTab;
  const CaregiverMemoryBankScreen({super.key, this.isTab = false});

  @override
  State<CaregiverMemoryBankScreen> createState() => _CaregiverMemoryBankScreenState();
}

class _CaregiverMemoryBankScreenState extends State<CaregiverMemoryBankScreen> {
  List _memories = [];
  bool _loading = true;
  String _selectedCategoryFilter = 'All';

  final List<String> _categories = [
    'Medicine',
    'Object Location',
    'Document Location',
    'Appointment',
    'Person',
    'Instruction',
    'Health',
    'Family',
    'Personal Event',
    'Other'
  ];

  @override
  void initState() {
    super.initState();
    _loadMemories();
  }

  Future<void> _loadMemories() async {
    setState(() => _loading = true);
    try {
      final res = await ApiClient.get('/memories');
      if (res.statusCode == 200 && mounted) {
        setState(() {
          _memories = jsonDecode(res.body);
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _confirmDelete(int id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          context.t('স্মৃতি মুছে ফেলবেন?', 'Delete memory?'),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        content: Text(
          context.t(
            'এই স্মৃতি মুছে ফেললে এআই এটি আর মনে রাখতে পারবে না।',
            'If deleted, the AI will no longer recall this memory.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              context.t('বাতিল', 'Cancel'),
              style: const TextStyle(color: Color(0xFF64748B)),
            ),
          ),
          AppButton(
            text: context.t('মুছে ফেলুন', 'Delete'),
            type: AppButtonType.danger,
            isFullWidth: false,
            minHeight: 38,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            onPressed: () async {
              Navigator.pop(ctx);
              final res = await ApiClient.delete('/memories/$id');
              if (res.statusCode == 200 && mounted) {
                _loadMemories();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      context.t('স্মৃতি মুছে ফেলা হয়েছে', 'Memory deleted'),
                    ),
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  String _getCategoryName(BuildContext context, String? category) {
    if (category == null || category.isEmpty) return context.t('সাধারণ', 'General');
    switch (category) {
      case 'Medicine':
        return context.t('ওষুধ', 'Medicine');
      case 'Object Location':
        return context.t('জিনিসের অবস্থান', 'Object Location');
      case 'Document Location':
        return context.t('কাগজপত্রের অবস্থান', 'Document Location');
      case 'Appointment':
        return context.t('অ্যাপয়েন্টমেন্ট', 'Appointment');
      case 'Person':
        return context.t('পরিচিত ব্যক্তি', 'Person');
      case 'Instruction':
        return context.t('নির্দেশনা', 'Instruction');
      case 'Health':
        return context.t('স্বাস্থ্য', 'Health');
      case 'Family':
        return context.t('পরিবার', 'Family');
      case 'Personal Event':
        return context.t('ব্যক্তিগত ঘটনা', 'Personal Event');
      case 'Other':
        return context.t('অন্যান্য', 'Other');
      default:
        return category;
    }
  }

  void _editCategory(Map memory) {
    String? selectedCategory = memory['category'];
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          ctx.t('ক্যাটাগরি পরিবর্তন করুন', 'Change Category'),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        content: DropdownButtonFormField<String>(
          initialValue: _categories.contains(selectedCategory) ? selectedCategory : null,
          items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(_getCategoryName(ctx, c)))).toList(),
          onChanged: (val) {
            selectedCategory = val;
          },
          decoration: InputDecoration(
            labelText: ctx.t('ক্যাটাগরি', 'Category'),
            prefixIcon: const Icon(Iconsax.category, size: 20),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              context.t('বাতিল', 'Cancel'),
              style: const TextStyle(color: Color(0xFF64748B)),
            ),
          ),
          AppButton(
            text: context.t('সংরক্ষণ করুন', 'Save'),
            isFullWidth: false,
            minHeight: 38,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            onPressed: () async {
              if (selectedCategory != null) {
                final res = await ApiClient.patch('/memories/${memory['id']}', {'category': selectedCategory});
                if (res.statusCode == 200 && mounted) {
                  Navigator.pop(ctx);
                  _loadMemories();
                }
              }
            },
          ),
        ],
      ),
    );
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
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.memory(
                base64Decode(base64Str),
                fit: BoxFit.contain,
              ),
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

  void _showAddMemorySheet() {
    final textCtrl = TextEditingController();
    File? pickedFile;
    String? base64Img;
    bool saving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    context.t('নতুন স্মৃতি যোগ করুন', 'Add New Memory'),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(sheetCtx),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: textCtrl,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: context.t(
                    'স্মৃতির বিবরণ লিখুন (যেমন: ড্রয়ারে প্রেসারের প্রেসক্রিপশন রাখা আছে)',
                    'Enter memory details (e.g. Prescription kept in drawer)',
                  ),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (pickedFile != null) ...[
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(pickedFile!, height: 140, width: double.infinity, fit: BoxFit.cover),
                    ),
                    Positioned(
                      top: 6,
                      right: 6,
                      child: GestureDetector(
                        onTap: () => setSheetState(() {
                          pickedFile = null;
                          base64Img = null;
                        }),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                          child: const Icon(Icons.close, color: Colors.white, size: 16),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        try {
                          final picker = ImagePicker();
                          final f = await picker.pickImage(source: ImageSource.camera, maxWidth: 720, maxHeight: 720, imageQuality: 75);
                          if (f != null) {
                            final bytes = await f.readAsBytes();
                            setSheetState(() {
                              pickedFile = File(f.path);
                              base64Img = base64Encode(bytes);
                            });
                          }
                        } catch (_) {}
                      },
                      icon: const Icon(Iconsax.camera, size: 18, color: AppTheme.primary),
                      label: Text(context.t('ছবি তুলুন', 'Camera'), style: const TextStyle(fontSize: 12.5, color: AppTheme.primary)),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        try {
                          final picker = ImagePicker();
                          final f = await picker.pickImage(source: ImageSource.gallery, maxWidth: 720, maxHeight: 720, imageQuality: 75);
                          if (f != null) {
                            final bytes = await f.readAsBytes();
                            setSheetState(() {
                              pickedFile = File(f.path);
                              base64Img = base64Encode(bytes);
                            });
                          }
                        } catch (_) {}
                      },
                      icon: const Icon(Iconsax.gallery, size: 18, color: AppTheme.primary),
                      label: Text(context.t('গ্যালারি', 'Gallery'), style: const TextStyle(fontSize: 12.5, color: AppTheme.primary)),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              AppButton(
                text: context.t('মেমরিতে সংরক্ষণ করুন', 'Save to Memory Bank'),
                icon: const Icon(Iconsax.tick_circle, color: Colors.white, size: 20),
                isLoading: saving,
                onPressed: saving
                    ? null
                    : () async {
                        final txt = textCtrl.text.trim();
                        if (txt.isEmpty && base64Img == null) return;
                        setSheetState(() => saving = true);
                        final payload = {
                          'raw_text': txt.isNotEmpty ? txt : (context.isBn ? 'সংরক্ষিত ছবি' : 'Saved Photo'),
                          if (base64Img != null) 'image_data': base64Img,
                        };
                        final res = await ApiClient.post('/memories', payload);
                        if (res.statusCode == 200 && mounted) {
                          Navigator.pop(sheetCtx);
                          _loadMemories();
                        } else {
                          setSheetState(() => saving = false);
                        }
                      },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getCategoryColor(String? cat) {
    switch (cat) {
      case 'Medicine':
        return const Color(0xFF0284C7);
      case 'Object Location':
        return const Color(0xFF0D9488);
      case 'Health':
        return const Color(0xFFE11D48);
      case 'Person':
        return const Color(0xFF7C3AED);
      case 'Appointment':
        return const Color(0xFFD97706);
      default:
        return const Color(0xFF4F46E5);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredMemories = _selectedCategoryFilter == 'All'
        ? _memories
        : _memories.where((m) => m['category'] == _selectedCategoryFilter).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: widget.isTab
          ? null
          : AppBar(
              title: Text(
                context.t('স্মৃতি ব্যাংক', 'Memory Bank'),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              actions: [
                const LanguageToggle(),
                IconButton(
                  icon: const Icon(Iconsax.refresh),
                  tooltip: context.t('রিফ্রেশ', 'Refresh'),
                  onPressed: _loadMemories,
                ),
              ],
            ),
      body: SafeArea(
        child: AppShell(
          maxWidth: 680,
          child: Column(
            children: [
              // Category Filter Scrollable Bar
              Container(
                constraints: const BoxConstraints(minHeight: 44, maxHeight: 56),
                margin: const EdgeInsets.only(top: 12),
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    _buildFilterChip('All', context.t('সব স্মৃতি (${_memories.length})', 'All (${_memories.length})')),
                    ..._categories.map((c) => _buildFilterChip(c, _getCategoryName(context, c))),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              // Memory List
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : RefreshIndicator(
                        onRefresh: _loadMemories,
                        child: filteredMemories.isEmpty
                            ? Center(
                                child: SingleChildScrollView(
                                  physics: const AlwaysScrollableScrollPhysics(),
                                  padding: const EdgeInsets.all(32),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(20),
                                        decoration: const BoxDecoration(
                                          color: Color(0xFFEEF2FF),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(Iconsax.archive_book, size: 54, color: Color(0xFF6366F1)),
                                      ),
                                      const SizedBox(height: 18),
                                      Text(
                                        _selectedCategoryFilter == 'All'
                                            ? context.t('কোনো স্মৃতি সংরক্ষিত নেই', 'No memories saved')
                                            : context.t('এই ক্যাটাগরিতে কোনো স্মৃতি নেই', 'No memories in this category'),
                                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF1E293B)),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        context.t(
                                          'বয়োজ্যেষ্ঠরা কথা বললে বা তথ্য দিলে তা এখানে জমা হবে।',
                                          'Memories will appear here when elderly speak or save notes.',
                                        ),
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(fontSize: 14, color: Color(0xFF64748B)),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                itemCount: filteredMemories.length,
                                itemBuilder: (ctx, index) {
                                  final m = filteredMemories[index];
                                  final catColor = _getCategoryColor(m['category']);

                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 12),
                                    padding: const EdgeInsets.all(18),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(18),
                                      border: Border.all(color: const Color(0xFFE2E8F0)),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.02),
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
                                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: catColor.withOpacity(0.12),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                _getCategoryName(context, m['category']),
                                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: catColor),
                                              ),
                                            ),
                                            const Spacer(),
                                            IconButton(
                                              icon: const Icon(Iconsax.edit, size: 19, color: Color(0xFF64748B)),
                                              tooltip: context.t('ক্যাটাগরি সম্পাদনা', 'Edit category'),
                                              onPressed: () => _editCategory(m),
                                              padding: EdgeInsets.zero,
                                              constraints: const BoxConstraints(),
                                            ),
                                            const SizedBox(width: 12),
                                            IconButton(
                                              icon: const Icon(Iconsax.trash, size: 20, color: AppTheme.dangerSOS),
                                              tooltip: context.t('মুছে ফেলুন', 'Delete'),
                                              onPressed: () => _confirmDelete(m['id']),
                                              padding: EdgeInsets.zero,
                                              constraints: const BoxConstraints(),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          m['raw_text'] ?? '',
                                          style: const TextStyle(
                                            fontSize: 16.5,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF0F172A),
                                            height: 1.4,
                                          ),
                                        ),
                                        if (m['image_data'] != null && m['image_data'].toString().isNotEmpty) ...[
                                          const SizedBox(height: 12),
                                          GestureDetector(
                                            onTap: () => _showFullImage(ctx, m['image_data']),
                                            child: ClipRRect(
                                              borderRadius: BorderRadius.circular(14),
                                              child: Image.memory(
                                                base64Decode(m['image_data']),
                                                height: 180,
                                                width: double.infinity,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, __, ___) => const SizedBox(),
                                              ),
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
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Iconsax.add_circle),
        label: Text(context.t('নতুন স্মৃতি যোগ করুন', 'Add Memory')),
        onPressed: _showAddMemorySheet,
      ),
    );
  }

  Widget _buildFilterChip(String key, String label) {
    final isSelected = _selectedCategoryFilter == key;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        selectedColor: AppTheme.primaryLight,
        backgroundColor: Colors.white,
        side: BorderSide(color: isSelected ? AppTheme.primary : const Color(0xFFE2E8F0)),
        labelStyle: TextStyle(
          color: isSelected ? AppTheme.primaryDark : const Color(0xFF475569),
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          fontSize: 13,
        ),
        onSelected: (val) {
          if (val) setState(() => _selectedCategoryFilter = key);
        },
      ),
    );
  }
}
