import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import '../api_client.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
import '../locale_state.dart';
import 'dart:convert';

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
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.dangerSOS),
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
            child: Text(context.t('মুছে ফেলুন', 'Delete')),
          ),
        ],
      ),
    );
  }

  void _editCategory(Map memory) {
    String? selectedCategory = memory['category'];
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          context.t('ক্যাটাগরি পরিবর্তন করুন', 'Change Category'),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        content: DropdownButtonFormField<String>(
          initialValue: _categories.contains(selectedCategory) ? selectedCategory : null,
          items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
          onChanged: (val) {
            selectedCategory = val;
          },
          decoration: InputDecoration(
            labelText: context.t('ক্যাটাগরি (Category)', 'Category'),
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
          ElevatedButton(
            onPressed: () async {
              if (selectedCategory != null) {
                final res = await ApiClient.patch('/memories/${memory['id']}', {'category': selectedCategory});
                if (res.statusCode == 200 && mounted) {
                  Navigator.pop(ctx);
                  _loadMemories();
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary),
            child: Text(context.t('সংরক্ষণ করুন', 'Save')),
          )
        ],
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
                context.t('মেমরি ব্যাংক (Memory Bank)', 'Memory Bank'),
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
                height: 52,
                margin: const EdgeInsets.only(top: 12),
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    _buildFilterChip('All', context.t('সব স্মৃতি (${_memories.length})', 'All (${_memories.length})')),
                    ..._categories.map((c) => _buildFilterChip(c, c)),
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
                                                m['category'] ?? context.t('সাধারণ', 'General'),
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
