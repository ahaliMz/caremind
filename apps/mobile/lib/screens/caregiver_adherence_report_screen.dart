import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:url_launcher/url_launcher.dart';
import '../api_client.dart';
import '../config.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/app_button.dart';
import '../locale_state.dart';

class CaregiverAdherenceReportScreen extends StatefulWidget {
  final int? elderlyId;
  final String? elderlyName;
  final List elderlyList;

  const CaregiverAdherenceReportScreen({
    super.key,
    this.elderlyId,
    this.elderlyName,
    this.elderlyList = const [],
  });

  @override
  State<CaregiverAdherenceReportScreen> createState() =>
      _CaregiverAdherenceReportScreenState();
}

class _CaregiverAdherenceReportScreenState
    extends State<CaregiverAdherenceReportScreen> {
  int? _selectedElderlyId;
  bool _loading = true;
  bool _downloadingPdf = false;
  Map<String, dynamic>? _reportData;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _selectedElderlyId = widget.elderlyId;
    if (_selectedElderlyId == null && widget.elderlyList.isNotEmpty) {
      _selectedElderlyId = widget.elderlyList[0]['id'];
    }
    _loadReport();
  }

  Future<void> _loadReport() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    try {
      final endpoint = _selectedElderlyId != null
          ? '/reports/adherence?elderly_id=$_selectedElderlyId'
          : '/reports/adherence';
      final res = await ApiClient.get(endpoint);

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (mounted) {
          setState(() {
            _reportData = data;
            _loading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _errorMessage = context.t(
              'রিপোর্ট লোড করা যায়নি (${res.statusCode})',
              'Failed to load report (${res.statusCode})',
            );
            _loading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = context.t(
            'সার্ভারে সংযোগ করা সম্ভব হয়নি',
            'Connection to server failed',
          );
          _loading = false;
        });
      }
    }
  }

  Future<void> _openPdfReport() async {
    setState(() => _downloadingPdf = true);
    try {
      // Ask the server for a 2-minute, PDF-only link instead of putting the login token
      // in the URL (URLs end up in browser history and server logs).
      final linkRes = await ApiClient.post('/reports/adherence-link', {
        if (_selectedElderlyId != null) 'elderly_id': _selectedElderlyId,
      });
      if (linkRes.statusCode != 200) {
        throw Exception('Could not create report link (${linkRes.statusCode})');
      }
      final path = jsonDecode(linkRes.body)['path'] as String;
      final origin = Uri.parse(AppConfig.apiBase).replace(path: '', query: null);
      final uri = Uri.parse('${origin.toString().replaceAll(RegExp(r'/+$'), '')}$path');
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched) {
        // Fallback to platform default
        await launchUrl(uri, mode: LaunchMode.platformDefault);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.t(
                'ক্লিনিক্যাল PDF রিপোর্ট ব্রাউজারে খোলা হয়েছে',
                'Clinical PDF report opened in browser',
              ),
            ),
            backgroundColor: AppTheme.success,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.t(
                'PDF ওপেন করতে সমস্যা হয়েছে। ইন্টারনেট চেক করুন।',
                'Failed to open PDF. Check network connection.',
              ),
            ),
            backgroundColor: AppTheme.dangerSOS,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _downloadingPdf = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          context.t(
            'ক্লিনিক্যাল অ্যাডহেরেন্স রিপোর্ট',
            'Clinical Adherence Report',
          ),
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
        ),
        actions: [
          IconButton(
            icon: const Icon(Iconsax.refresh, size: 20),
            tooltip: context.t('রিফ্রেশ', 'Refresh'),
            onPressed: _loadReport,
          ),
          IconButton(
            icon: const Icon(Iconsax.document_download, size: 20),
            tooltip: context.t('PDF ডাউনলোড', 'Download PDF'),
            onPressed: _openPdfReport,
          ),
        ],
      ),
      body: SafeArea(
        child: AppShell(
          maxWidth: 560,
          child: _loading
              ? const Center(
                  child: CircularProgressIndicator(color: AppTheme.primary),
                )
              : _errorMessage != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Iconsax.warning_2,
                              color: AppTheme.dangerSOS,
                              size: 48,
                            ),
                            const SizedBox(height: 14),
                            Text(
                              _errorMessage!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF475569),
                              ),
                            ),
                            const SizedBox(height: 18),
                            AppButton(
                              text: context.t('পুনরায় চেষ্টা করুন', 'Retry'),
                              onPressed: _loadReport,
                              type: AppButtonType.primary,
                              isFullWidth: false,
                            ),
                          ],
                        ),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadReport,
                      color: AppTheme.primary,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // 1. Elderly Selector Chips (if multiple elderly exist)
                            if (widget.elderlyList.length > 1) ...[
                              Text(
                                context.t(
                                  'প্রবীণ সদস্য নির্বাচন করুন:',
                                  'Select Elderly Member:',
                                ),
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                              const SizedBox(height: 8),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: widget.elderlyList.map((eld) {
                                    final isSelected =
                                        eld['id'] == _selectedElderlyId;
                                    final fullName =
                                        '${eld['first_name'] ?? ''} ${eld['last_name'] ?? ''}'
                                            .trim();
                                    return Padding(
                                      padding: const EdgeInsets.only(right: 8),
                                      child: ChoiceChip(
                                        selected: isSelected,
                                        label: Text(
                                          fullName.isEmpty
                                              ? 'Elderly #${eld['id']}'
                                              : fullName,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: isSelected
                                                ? FontWeight.w700
                                                : FontWeight.w500,
                                            color: isSelected
                                                ? Colors.white
                                                : const Color(0xFF334155),
                                          ),
                                        ),
                                        selectedColor: AppTheme.primary,
                                        backgroundColor: Colors.white,
                                        side: BorderSide(
                                          color: isSelected
                                              ? AppTheme.primary
                                              : const Color(0xFFCBD5E1),
                                        ),
                                        onSelected: (selected) {
                                          if (selected &&
                                              _selectedElderlyId != eld['id']) {
                                            setState(() {
                                              _selectedElderlyId = eld['id'];
                                            });
                                            _loadReport();
                                          }
                                        },
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                              const SizedBox(height: 16),
                            ],

                            // 2. Patient Profile Card
                            _buildPatientHeaderCard(),
                            const SizedBox(height: 16),

                            // 3. 7-Day Adherence Hero Gauge Card
                            _buildAdherenceHeroCard(),
                            const SizedBox(height: 16),

                            // 4. Actionable Clinical AI Recommendation
                            _buildAiRecommendationCard(),
                            const SizedBox(height: 16),

                            // 5. Confusion & Safety Events Card
                            _buildSafetyOverviewCard(),
                            const SizedBox(height: 16),

                            // 6. 7-Day Daily Breakdown Chart
                            _buildDailyBreakdownCard(),
                            const SizedBox(height: 16),

                            // 7. Detailed Medicine Logs Table
                            _buildMedicineLogsCard(),
                            const SizedBox(height: 24),

                            // 8. PDF Download / Print Button
                            AppButton(
                              text: _downloadingPdf
                                  ? context.t(
                                      'PDF তৈরি হচ্ছে...',
                                      'Generating PDF...',
                                    )
                                  : context.t(
                                      'ডাক্তারের জন্য PDF ডাউনলোড করুন',
                                      'Download Doctor PDF Report',
                                    ),
                              icon: _downloadingPdf
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(
                                      Iconsax.document_download,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                              type: AppButtonType.primary,
                              onPressed:
                                  _downloadingPdf ? () {} : _openPdfReport,
                            ),
                            const SizedBox(height: 30),
                          ],
                        ),
                      ),
                    ),
        ),
      ),
    );
  }

  Widget _buildPatientHeaderCard() {
    final elderly = _reportData?['elderly'] ?? {};
    final spaceName = _reportData?['spaceName'] ?? 'Care Space';
    final fullName =
        '${elderly['first_name'] ?? 'Patient'} ${elderly['last_name'] ?? ''}'
            .trim();
    final careLevel = elderly['care_level'] ?? 'Needs Reminder';
    final notes = elderly['medical_notes'];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: Color(0xFFE6FFFA),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Iconsax.user, color: AppTheme.primary, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fullName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            careLevel,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFB45309),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Long family names used to overflow this row.
                        Expanded(
                          child: Text(
                            spaceName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Text(
                  context.t('৭ দিনের রিপোর্ট', 'Last 7 Days'),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF475569),
                  ),
                ),
              ),
            ],
          ),
          if (notes != null && notes.toString().trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Iconsax.note_text,
                    size: 16,
                    color: Color(0xFF64748B),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      notes.toString(),
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF475569),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAdherenceHeroCard() {
    final rate = _reportData?['adherenceRate'] ?? 0;
    final total = _reportData?['totalDoses'] ?? 0;
    final taken = _reportData?['takenDoses'] ?? 0;
    final late = _reportData?['lateDoses'] ?? 0;
    final missed = _reportData?['missedDoses'] ?? 0;

    Color gaugeColor = const Color(0xFF10B981); // Emerald
    String statusText = context.t('চমৎকার ও নিয়মিত', 'Excellent Adherence');
    if (rate < 70) {
      gaugeColor = const Color(0xFFEF4444); // Red
      statusText = context.t('অনিয়মিত - যত্ন প্রয়োজন', 'Needs Urgent Attention');
    } else if (rate < 85) {
      gaugeColor = const Color(0xFFF59E0B); // Amber
      statusText = context.t('মাঝারি - তদারকি কাম্য', 'Moderate Compliance');
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: gaugeColor.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Gauge Circle
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 84,
                    height: 84,
                    child: CircularProgressIndicator(
                      value: (rate as num) / 100.0,
                      strokeWidth: 8,
                      backgroundColor: const Color(0xFFE2E8F0),
                      valueColor: AlwaysStoppedAnimation<Color>(gaugeColor),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$rate%',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: gaugeColor,
                        ),
                      ),
                      Text(
                        context.t('নিয়মিত', 'Rate'),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.t(
                        '৭ দিনের ক্লিনিক্যাল অ্যাডহেরেন্স',
                        '7-Day Adherence Score',
                      ),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: gaugeColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            rate >= 85
                                ? Icons.check_circle_rounded
                                : Icons.info_rounded,
                            color: gaugeColor,
                            size: 14,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            statusText,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: gaugeColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      context.t(
                        'সর্বমোট $total টি ডোজের মধ্যে $taken টি সম্পন্ন হয়েছে',
                        '$taken of $total scheduled doses administered',
                      ),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 16),

          // 4-Stats Grid
          Row(
            children: [
              _buildStatCell(
                context.t('মোট শিডিউল', 'Scheduled'),
                '$total',
                const Color(0xFF475569),
                const Color(0xFFF1F5F9),
              ),
              const SizedBox(width: 8),
              _buildStatCell(
                context.t('সময়মতো গৃহীত', 'Taken'),
                '${(taken as int) - (late as int)}',
                const Color(0xFF16A34A),
                const Color(0xFFDCFCE7),
              ),
              const SizedBox(width: 8),
              _buildStatCell(
                context.t('দেরিতে গ্রহণ', 'Late'),
                '$late',
                const Color(0xFFD97706),
                const Color(0xFFFEF3C7),
              ),
              const SizedBox(width: 8),
              _buildStatCell(
                context.t('মিসড ডোজ', 'Missed'),
                '$missed',
                const Color(0xFFDC2626),
                const Color(0xFFFEE2E2),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCell(
    String label,
    String value,
    Color textColor,
    Color bgColor,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: textColor,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: textColor.withValues(alpha: 0.85),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAiRecommendationCard() {
    final isBn = context.isBn;
    final rec = isBn
        ? (_reportData?['aiRecommendationBn'] ?? '')
        : (_reportData?['aiRecommendationEn'] ?? '');

    if (rec.toString().trim().isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: Color(0xFFFEF3C7),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.lightbulb_rounded,
                  color: Color(0xFFD97706),
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  context.t(
                    'এআই পরামর্শ ও পর্যবেক্ষণ',
                    'AI Clinical Observation',
                  ),
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF92400E),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            rec,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFF78350F),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSafetyOverviewCard() {
    final confusion = _reportData?['confusionCount'] ?? 0;
    final sos = _reportData?['sosCount'] ?? 0;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.t(
              'নিরাপত্তা ও মানসিক আচরণ (গত ৭ দিন)',
              'Safety & Confusion Overview (7 Days)',
            ),
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: confusion > 0
                              ? const Color(0xFFFEE2E2)
                              : const Color(0xFFE0F2FE),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Iconsax.activity,
                          color: confusion > 0
                              ? const Color(0xFFDC2626)
                              : const Color(0xFF0284C7),
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$confusion',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            Text(
                              context.t(
                                'বিভ্রান্তি ঘটনা',
                                'Confusion events',
                              ),
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: sos > 0
                              ? const Color(0xFFFEE2E2)
                              : const Color(0xFFDCFCE7),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Iconsax.warning_2,
                          color: sos > 0
                              ? const Color(0xFFDC2626)
                              : const Color(0xFF16A34A),
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$sos',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            Text(
                              context.t('জরুরি অ্যালার্ট', 'SOS Alerts'),
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDailyBreakdownCard() {
    final daily = (_reportData?['dailyBreakdown'] as List?) ?? [];
    if (daily.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Iconsax.calendar_1, size: 18, color: AppTheme.primary),
              const SizedBox(width: 8),
              Text(
                context.t('৭ দিনের দৈনিক শিডিউল', '7-Day Daily Adherence'),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: daily.map((d) {
              final day = d['day'] ?? '';
              final total = d['total'] ?? 0;
              final taken = d['taken'] ?? 0;
              final missed = d['missed'] ?? 0;

              Color dotColor = const Color(0xFFCBD5E1);
              if (total > 0) {
                if (missed > 0) {
                  dotColor = const Color(0xFFEF4444);
                } else if (taken == total) {
                  dotColor = const Color(0xFF10B981);
                } else {
                  dotColor = const Color(0xFFF59E0B);
                }
              }

              return Column(
                children: [
                  Text(
                    day,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: dotColor.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                      border: Border.all(color: dotColor, width: 1.5),
                    ),
                    child: Center(
                      child: Text(
                        total == 0 ? '-' : '$taken/$total',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: dotColor,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildMedicineLogsCard() {
    final logs = (_reportData?['logs'] as List?) ?? [];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Iconsax.receipt_2, size: 18, color: AppTheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.t(
                    'ওষুধ সেবনের লগ (বিগত ৭ দিন)',
                    'Medication Logs (Last 7 Days)',
                  ),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ),
              Text(
                '${logs.length} ${context.t('ডোজ', 'doses')}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (logs.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  context.t(
                    'বিগত ৭ দিনে কোনো ওষুধের লগ পাওয়া যায়নি',
                    'No medicine logs found for the last 7 days',
                  ),
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF94A3B8),
                  ),
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: logs.length > 10 ? 10 : logs.length,
              separatorBuilder: (_, __) =>
                  const Divider(height: 1, color: Color(0xFFF1F5F9)),
              itemBuilder: (context, index) {
                final log = logs[index];
                final medName = log['medicine_name'] ?? 'Medicine';
                final dosage = log['dosage'] ?? '';
                final status = log['status'] ?? 'Pending';
                final schedStr = log['scheduled_for'] != null
                    ? log['scheduled_for'].toString().split('T')[0]
                    : '';

                Color statusColor = const Color(0xFF64748B);
                Color statusBg = const Color(0xFFF1F5F9);
                String statusLabel = context.t('বাকি', 'Pending');

                if (status == 'Taken') {
                  statusColor = const Color(0xFF16A34A);
                  statusBg = const Color(0xFFDCFCE7);
                  statusLabel = context.t('গৃহীত', 'Taken');
                } else if (status == 'Taken Late') {
                  statusColor = const Color(0xFFD97706);
                  statusBg = const Color(0xFFFEF3C7);
                  statusLabel = context.t('দেরিতে', 'Taken Late');
                } else if (status == 'Missed') {
                  statusColor = const Color(0xFFDC2626);
                  statusBg = const Color(0xFFFEE2E2);
                  statusLabel = context.t('মিসড', 'Missed');
                }

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0FDFA),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Iconsax.health,
                          color: AppTheme.primary,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              medName,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            Text(
                              dosage.isNotEmpty
                                  ? '$dosage • $schedStr'
                                  : schedStr,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: statusBg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          statusLabel,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: statusColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
