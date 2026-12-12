import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../api_client.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/app_button.dart';
import '../widgets/memory_image_view.dart';
import '../locale_state.dart';

/// Dropdown value for a memory shared by the whole care space (sent without elderly_id).
const int _kEveryone = -1;

class CaregiverMemoryBankScreen extends StatefulWidget {
  final bool isTab;
  final int? initialElderlyId;
  final bool openAddOnStart;

  const CaregiverMemoryBankScreen({
    super.key,
    this.isTab = false,
    this.initialElderlyId,
    this.openAddOnStart = false,
  });

  @override
  State<CaregiverMemoryBankScreen> createState() => _CaregiverMemoryBankScreenState();
}

class _CaregiverMemoryBankScreenState extends State<CaregiverMemoryBankScreen> {
  List _memories = [];
  List _elderlyList = [];
  bool _loading = true;
  bool _hasChanges = false;
  bool _didOpenInitialSheet = false;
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
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        ApiClient.get('/memories'),
        ApiClient.get('/care-spaces/current/elderly-list'),
      ]);

      if (!mounted) return;
      final memRes = results[0];
      final eldRes = results[1];

      setState(() {
        if (memRes.statusCode == 200) {
          _memories = jsonDecode(memRes.body);
        }
        if (eldRes.statusCode == 200) {
          _elderlyList = jsonDecode(eldRes.body);
        }
      });

      if (widget.openAddOnStart && !_didOpenInitialSheet && mounted) {
        _didOpenInitialSheet = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _showAddMemorySheet();
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadMemories() async {
    try {
      final res = await ApiClient.get('/memories');
      if (res.statusCode == 200 && mounted) {
        setState(() {
          _memories = jsonDecode(res.body);
        });
      }
    } catch (_) {}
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
                _hasChanges = true;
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

  void _editMemory(Map memory) {
    final textCtrl = TextEditingController(text: memory['raw_text']?.toString() ?? '');
    String? selectedCategory = memory['category']?.toString();
    bool saving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
          return Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, 24 + bottomInset),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  ctx.t('স্মৃতি সম্পাদনা করুন', 'Edit Memory'),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.textDark),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: textCtrl,
                  minLines: 3,
                  maxLines: 5,
                  decoration: InputDecoration(
                    labelText: ctx.t('স্মৃতির বিবরণ', 'Memory Details'),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _categories.contains(selectedCategory) ? selectedCategory : null,
                  items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(_getCategoryName(ctx, c)))).toList(),
                  onChanged: (val) => setSheetState(() => selectedCategory = val),
                  decoration: InputDecoration(
                    labelText: ctx.t('ক্যাটাগরি', 'Category'),
                    prefixIcon: const Icon(Iconsax.category, size: 20),
                  ),
                ),
                const SizedBox(height: 18),
                AppButton(
                  text: ctx.t('সংরক্ষণ করুন', 'Save Changes'),
                  isLoading: saving,
                  onPressed: saving
                      ? null
                      : () async {
                          final cleanText = textCtrl.text.trim();
                          if (cleanText.isEmpty) return;
                          setSheetState(() => saving = true);
                          final payload = <String, dynamic>{
                            'raw_text': cleanText,
                            if (selectedCategory != null) 'category': selectedCategory,
                          };
                          final res = await ApiClient.patch('/memories/${memory['id']}', payload);
                          if (!ctx.mounted) return;
                          if (res.statusCode == 200) {
                            _hasChanges = true;
                            Navigator.pop(ctx);
                            _loadMemories();
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(context.t('স্মৃতি আপডেট হয়েছে', 'Memory updated')), backgroundColor: AppTheme.success),
                              );
                            }
                          } else {
                            setSheetState(() => saving = false);
                          }
                        },
                ),
              ],
            ),
          );
        },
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

  void _showAddMemorySheet() {
    final textCtrl = TextEditingController();
    final speech = stt.SpeechToText();
    File? pickedFile;
    String? base64Img;
    bool saving = false;
    bool isListening = false;
    // null = not chosen yet, _kEveryone = the whole care space. With several elderly
    // members the caregiver must choose; with one, that person is the only sensible choice.
    int? selectedElderlyId = _elderlyList.length == 1 ? _elderlyList.first['id'] as int? : null;
    String selectedCategory = 'Auto';
    String? sheetError;
    bool sheetAlive = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          Future<void> toggleVoice() async {
            final isBn = ctx.isBn;
            if (!isListening) {
              final available = await speech.initialize(
                onError: (_) {
                  if (sheetAlive && sheetCtx.mounted) setSheetState(() => isListening = false);
                },
                onStatus: (s) {
                  if ((s == 'done' || s == 'notListening') && sheetAlive && sheetCtx.mounted) {
                    setSheetState(() => isListening = false);
                  }
                },
              );
              if (available && sheetAlive && sheetCtx.mounted) {
                setSheetState(() => isListening = true);
                speech.listen(
                  listenOptions: stt.SpeechListenOptions(localeId: isBn ? 'bn_BD' : 'en_US'),
                  onResult: (val) {
                    if (sheetAlive && sheetCtx.mounted) {
                      setSheetState(() {
                        textCtrl.text = val.recognizedWords;
                      });
                    }
                  },
                );
              }
            } else {
              await speech.stop();
              if (sheetAlive && sheetCtx.mounted) setSheetState(() => isListening = false);
            }
          }

          return SingleChildScrollView(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Iconsax.book_saved, color: AppTheme.primaryDark, size: 20),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.t('বয়োজ্যেষ্ঠের জন্য স্মৃতি যোগ করুন', 'Add Memory for Elderly'),
                            style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700),
                          ),
                          Text(
                            context.t('এআই এই তথ্য প্রবীণকে মনে করিয়ে দেবে', 'AI will recall this to help elderly'),
                            style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        speech.stop();
                        Navigator.pop(sheetCtx);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                if (_elderlyList.isNotEmpty) ...[
                  DropdownButtonFormField<int?>(
                    initialValue: _elderlyList.any((e) => e['id'] == selectedElderlyId) ? selectedElderlyId : null,
                    hint: Text(context.t('কার জন্য? বেছে নিন', 'Who is this for? Choose')),
                    decoration: InputDecoration(
                      labelText: context.t('কোন বয়োজ্যেষ্ঠের জন্য', 'Select Elderly Member'),
                      prefixIcon: const Icon(Iconsax.user, size: 18),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    ),
                    items: [
                      ..._elderlyList.map((e) => DropdownMenuItem<int?>(
                            value: e['id'] as int?,
                            child: Text('${e['first_name'] ?? ''} ${e['last_name'] ?? ''}'.trim()),
                          )),
                      DropdownMenuItem<int?>(
                        value: _kEveryone,
                        child: Text(context.t('সবাই (পুরো পরিবার)', 'Everyone (Care Space)')),
                      ),
                    ],
                    onChanged: (val) => setSheetState(() => selectedElderlyId = val),
                  ),
                  const SizedBox(height: 12),
                ],

                DropdownButtonFormField<String>(
                  initialValue: selectedCategory,
                  decoration: InputDecoration(
                    labelText: context.t('ক্যাটাগরি', 'Category'),
                    prefixIcon: const Icon(Iconsax.category, size: 18),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: 'Auto',
                      child: Text(context.t('স্বয়ংক্রিয় (এআই নির্ধারণ করবে)', 'Auto (AI Detect)')),
                    ),
                    ..._categories.map((c) => DropdownMenuItem(value: c, child: Text(_getCategoryName(ctx, c)))),
                  ],
                  onChanged: (val) {
                    if (val != null) setSheetState(() => selectedCategory = val);
                  },
                ),
                const SizedBox(height: 12),

                TextField(
                  controller: textCtrl,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: context.t(
                      'স্মৃতির বিবরণ লিখুন (যেমন: আলমারির দ্বিতীয় ড্রয়ারে আপনার চশমা ও পাসপোর্ট রাখা আছে)',
                      'Enter details (e.g. Glasses and keys are in the second drawer)',
                    ),
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    suffixIcon: IconButton(
                      icon: Icon(
                        isListening ? Icons.stop_circle_rounded : Iconsax.microphone,
                        color: isListening ? AppTheme.dangerSOS : AppTheme.primary,
                      ),
                      tooltip: context.t('ভয়েস দিয়ে লিখুন', 'Voice Input'),
                      onPressed: toggleVoice,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                  ),
                ),

                if (sheetError != null) ...[
                  const SizedBox(height: 8),
                  Text(sheetError!, style: const TextStyle(color: AppTheme.dangerSOS, fontSize: 12.5, fontWeight: FontWeight.w600)),
                ],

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
                          if (txt.isEmpty && base64Img == null) {
                            setSheetState(() => sheetError = context.t('দয়া করে কিছু লিখুন বা ছবি যোগ করুন', 'Please enter text or attach a photo'));
                            return;
                          }
                          if (_elderlyList.isNotEmpty && selectedElderlyId == null) {
                            setSheetState(() => sheetError = context.t('স্মৃতিটি কার জন্য, আগে বেছে নিন', 'Choose who this memory is for'));
                            return;
                          }
                          setSheetState(() {
                            saving = true;
                            sheetError = null;
                          });
                          final payload = <String, dynamic>{
                            'raw_text': txt.isNotEmpty ? txt : (context.isBn ? 'সংরক্ষিত ছবি' : 'Saved Photo'),
                            if (base64Img != null) 'image_data': base64Img,
                            if (selectedElderlyId != null && selectedElderlyId != _kEveryone) 'elderly_id': selectedElderlyId,
                            if (selectedCategory != 'Auto') 'category': selectedCategory,
                          };
                          final res = await ApiClient.post('/memories', payload);
                          if (!sheetCtx.mounted) return;
                          if (res.statusCode == 200 || res.statusCode == 201) {
                            _hasChanges = true;
                            speech.stop();
                            Navigator.pop(sheetCtx);
                            await _loadMemories();
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(context.t('বয়োজ্যেষ্ঠের জন্য স্মৃতি সংরক্ষিত হয়েছে!', 'Memory saved for elderly!')),
                                  backgroundColor: AppTheme.success,
                                ),
                              );
                            }
                          } else {
                            setSheetState(() {
                              saving = false;
                              sheetError = sheetCtx.t('সংরক্ষণ করতে সমস্যা হয়েছে। আবার চেষ্টা করুন।', 'Failed to save memory. Try again.');
                            });
                          }
                        },
                ),
              ],
            ),
          );
        },
      ),
    ).whenComplete(() {
      sheetAlive = false;
      speech.stop();
    });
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

    final scaffold = Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: widget.isTab
          ? null
          : AppBar(
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => Navigator.pop(context, _hasChanges),
              ),
              title: Text(
                context.t('স্মৃতি ব্যাংক', 'Memory Bank'),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              actions: [
                const LanguageToggle(),
                IconButton(
                  icon: const Icon(Iconsax.refresh),
                  tooltip: context.t('রিফ্রেশ', 'Refresh'),
                  onPressed: _loadData,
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
                        onRefresh: _loadData,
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
                                          'বয়োজ্যেষ্ঠরা কথা বললে বা আপনি নিচের বাটন থেকে নতুন স্মৃতি যোগ করলে তা এখানে জমা হবে।',
                                          'Memories appear here when elderly speak or when you add them using the button below.',
                                        ),
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(fontSize: 14, color: Color(0xFF64748B)),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.fromLTRB(20, 12, 20, 88),
                                itemCount: filteredMemories.length,
                                itemBuilder: (ctx, index) {
                                  final m = filteredMemories[index];
                                  final catColor = _getCategoryColor(m['category']);
                                  final elderlyName = '${m['elderly_first_name'] ?? ''} ${m['elderly_last_name'] ?? ''}'.trim();
                                  final isByCaregiver = m['creator_role'] == 'Caregiver';

                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 12),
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
                                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: catColor.withValues(alpha: 0.12),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                _getCategoryName(context, m['category']),
                                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: catColor),
                                              ),
                                            ),
                                            if (isByCaregiver) ...[
                                              const SizedBox(width: 6),
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                decoration: BoxDecoration(
                                                  color: const Color(0xFFF0FDFA),
                                                  borderRadius: BorderRadius.circular(8),
                                                  border: Border.all(color: const Color(0xFF99F6E4)),
                                                ),
                                                child: Text(
                                                  elderlyName.isNotEmpty
                                                      ? '${context.t("জন্য:", "For:")} $elderlyName'
                                                      : context.t('সেবাকারী যোগ করেছেন', 'By Caregiver'),
                                                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.primaryDark),
                                                ),
                                              ),
                                            ],
                                            const Spacer(),
                                            IconButton(
                                              icon: const Icon(Iconsax.edit, size: 19, color: AppTheme.primaryDark),
                                              tooltip: context.t('স্মৃতি সম্পাদনা', 'Edit memory'),
                                              onPressed: () => _editMemory(m),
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
                                            child: MemoryImageView(
                                              base64Data: m['image_data'],
                                              height: 180,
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
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Iconsax.add_circle),
        label: Text(context.t('নতুন স্মৃতি যোগ করুন', 'Add Memory')),
        onPressed: _showAddMemorySheet,
      ),
    );

    if (widget.isTab) return scaffold;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        Navigator.pop(context, _hasChanges);
      },
      child: scaffold,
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
