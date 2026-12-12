import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import '../auth_state.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/app_button.dart';
import '../locale_state.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isSignUp = false;
  bool _loading = false;
  String? _error;

  // Login controllers
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscurePass = true;

  // Sign up common controllers
  final _regFirstNameCtrl = TextEditingController();
  final _regLastNameCtrl = TextEditingController();
  final _regEmailCtrl = TextEditingController();
  final _regPassCtrl = TextEditingController();
  bool _obscureRegPass = true;
  String _regRole = 'Caregiver'; // Only 'Caregiver' or 'Elderly'

  // Caregiver-specific controllers
  final _regPhoneCtrl = TextEditingController();
  final _regRelationshipCtrl = TextEditingController();
  final _regCareSpaceCtrl = TextEditingController();

  // Elderly-specific controllers
  final _regAgeCtrl = TextEditingController();
  final _regEmergencyContactCtrl = TextEditingController();
  final _regMedicalConditionCtrl = TextEditingController();
  final _regFamilyCodeCtrl = TextEditingController();

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();

    _regFirstNameCtrl.dispose();
    _regLastNameCtrl.dispose();
    _regEmailCtrl.dispose();
    _regPassCtrl.dispose();

    _regPhoneCtrl.dispose();
    _regRelationshipCtrl.dispose();
    _regCareSpaceCtrl.dispose();

    _regAgeCtrl.dispose();
    _regEmergencyContactCtrl.dispose();
    _regMedicalConditionCtrl.dispose();
    _regFamilyCodeCtrl.dispose();

    super.dispose();
  }

  void _login() async {
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text;

    if (email.isEmpty || pass.isEmpty) {
      setState(() => _error = context.t('ইমেইল এবং পাসওয়ার্ড উভয়ই আবশ্যক', 'Both email and password are required'));
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    final auth = context.read<AuthState>();
    final err = await auth.login(email, pass, isBn: context.isBn);

    if (err != null && mounted) {
      setState(() {
        _loading = false;
        _error = err;
      });
    }
  }

  void _showForgotPasswordDialog() {
    final emailCtrl = TextEditingController(text: _emailCtrl.text.trim());
    final otpCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final familyCodeCtrl = TextEditingController();
    final newPassCtrl = TextEditingController();
    final confirmPassCtrl = TextEditingController();

    int step = 1;
    bool useOtpMode = true;
    bool emailSent = false;
    bool caregiverNotified = false;
    bool busy = false;
    bool obscureNew = true;
    String? dialogError;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dCtx, setDialogState) {
          final isBn = dCtx.isBn;
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
            titlePadding: const EdgeInsets.fromLTRB(22, 22, 22, 8),
            contentPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
            actionsPadding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryLight,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Iconsax.lock_1, color: AppTheme.primaryDark, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    dCtx.t('পাসওয়ার্ড পুনরুদ্ধার', 'Reset Password'),
                    style: const TextStyle(fontSize: 17.5, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (step == 1) ...[
                    Text(
                      dCtx.t(
                        'আপনার নিবন্ধিত ইমেইল অ্যাড্রেস লিখুন। এরপর OTP কোড অথবা ফোন ও ফ্যামিলি কোড দিয়ে পাসওয়ার্ড রিসেট করতে পারবেন।',
                        'Enter your registered email address to receive an OTP or verify with phone & family code.',
                      ),
                      style: const TextStyle(fontSize: 13, color: Color(0xFF64748B), height: 1.4),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: dCtx.t('ইমেইল অ্যাড্রেস', 'Email Address'),
                        hintText: 'name@caremind.app',
                        prefixIcon: const Icon(Iconsax.sms, size: 18),
                      ),
                    ),
                  ] else ...[
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0FDFA),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFF99F6E4)),
                      ),
                      child: Text(
                        emailSent
                            ? dCtx.t(
                                'আপনার ইমেইলে ৬-অঙ্কের ভেরিফিকেশন কোড পাঠানো হয়েছে।',
                                'A 6-digit verification code has been sent to your email.',
                              )
                            : caregiverNotified
                                ? dCtx.t(
                                    'আপনার কেয়ারগিভারের অ্যাপে ৬-অঙ্কের কোড পাঠানো হয়েছে, অথবা নিবন্ধিত ফোন ও ফ্যামিলি কোড দিয়ে রিসেট করুন।',
                                    'A 6-digit code was sent to your caregiver app, or verify using your phone & family code.',
                                  )
                                : dCtx.t(
                                    'আপনার নিবন্ধিত ফোন নম্বর ও ফ্যামিলি কোড (CARE-XXXXXX) দিয়ে পরিচয় যাচাই করুন।',
                                    'Verify your identity using your registered phone number and Family Code (CARE-XXXXXX).',
                                  ),
                        style: const TextStyle(fontSize: 12, color: Color(0xFF0F766E), height: 1.35),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (emailSent || caregiverNotified) ...[
                      Row(
                        children: [
                          Expanded(
                            child: ChoiceChip(
                              selected: useOtpMode,
                              label: Text(dCtx.t('OTP কোড', 'OTP Code'), style: const TextStyle(fontSize: 12)),
                              selectedColor: AppTheme.primaryLight,
                              onSelected: (_) => setDialogState(() => useOtpMode = true),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ChoiceChip(
                              selected: !useOtpMode,
                              label: Text(dCtx.t('ফোন + কোড', 'Phone + Code'), style: const TextStyle(fontSize: 12)),
                              selectedColor: AppTheme.primaryLight,
                              onSelected: (_) => setDialogState(() => useOtpMode = false),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (useOtpMode && (emailSent || caregiverNotified)) ...[
                      TextField(
                        controller: otpCtrl,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        decoration: InputDecoration(
                          counterText: '',
                          labelText: dCtx.t('৬-অঙ্কের OTP কোড *', '6-Digit OTP Code *'),
                          hintText: '123456',
                          prefixIcon: const Icon(Iconsax.password_check, size: 18),
                        ),
                      ),
                    ] else ...[
                      TextField(
                        controller: phoneCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          labelText: dCtx.t('নিবন্ধিত ফোন নম্বর *', 'Registered Phone *'),
                          hintText: '017XXXXXXXX',
                          prefixIcon: const Icon(Iconsax.call, size: 18),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: familyCodeCtrl,
                        textCapitalization: TextCapitalization.characters,
                        decoration: InputDecoration(
                          labelText: dCtx.t('ফ্যামিলি কানেক্ট কোড *', 'Family Connect Code *'),
                          hintText: 'CARE-XXXXXX',
                          prefixIcon: const Icon(Iconsax.key, size: 18),
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    TextField(
                      controller: newPassCtrl,
                      obscureText: obscureNew,
                      decoration: InputDecoration(
                        labelText: dCtx.t('নতুন পাসওয়ার্ড (কমপক্ষে ৬ অক্ষর) *', 'New Password (min 6 chars) *'),
                        prefixIcon: const Icon(Iconsax.lock, size: 18),
                        suffixIcon: IconButton(
                          icon: Icon(obscureNew ? Iconsax.eye_slash : Iconsax.eye, size: 18),
                          onPressed: () => setDialogState(() => obscureNew = !obscureNew),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: confirmPassCtrl,
                      obscureText: obscureNew,
                      decoration: InputDecoration(
                        labelText: dCtx.t('নতুন পাসওয়ার্ড নিশ্চিত করুন *', 'Confirm New Password *'),
                        prefixIcon: const Icon(Iconsax.lock_1, size: 18),
                      ),
                    ),
                  ],
                  if (dialogError != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      dialogError!,
                      style: const TextStyle(color: AppTheme.dangerSOS, fontSize: 12.5, fontWeight: FontWeight.w600),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: busy ? null : () => Navigator.pop(ctx),
                child: Text(dCtx.t('বাতিল', 'Cancel'), style: const TextStyle(color: Color(0xFF64748B))),
              ),
              AppButton(
                text: step == 1
                    ? dCtx.t('পরবর্তী ধাপ', 'Continue')
                    : dCtx.t('পাসওয়ার্ড পরিবর্তন', 'Reset Password'),
                isLoading: busy,
                isFullWidth: false,
                minHeight: 40,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                onPressed: busy
                    ? null
                    : () async {
                        final auth = context.read<AuthState>();
                        if (step == 1) {
                          final em = emailCtrl.text.trim();
                          if (em.isEmpty || !em.contains('@')) {
                            setDialogState(() => dialogError = dCtx.t('সঠিক ইমেইল লিখুন', 'Enter a valid email'));
                            return;
                          }
                          setDialogState(() {
                            busy = true;
                            dialogError = null;
                          });
                          final res = await auth.requestPasswordReset(em, isBn: isBn);
                          if (!ctx.mounted) return;
                          if (res['success'] == true) {
                            setDialogState(() {
                              busy = false;
                              step = 2;
                              emailSent = res['email_sent'] == true;
                              caregiverNotified = res['caregiver_notified'] == true;
                              useOtpMode = emailSent || caregiverNotified;
                            });
                          } else {
                            setDialogState(() {
                              busy = false;
                              dialogError = res['error']?.toString();
                            });
                          }
                        } else {
                          final p1 = newPassCtrl.text;
                          final p2 = confirmPassCtrl.text;
                          if (p1.length < 6) {
                            setDialogState(() => dialogError = dCtx.t('পাসওয়ার্ড কমপক্ষে ৬ অক্ষরের হতে হবে', 'Password must be at least 6 characters'));
                            return;
                          }
                          if (p1 != p2) {
                            setDialogState(() => dialogError = dCtx.t('দুটি পাসওয়ার্ড মেলেনি', 'Passwords do not match'));
                            return;
                          }
                          if (useOtpMode && (emailSent || caregiverNotified)) {
                            if (otpCtrl.text.trim().length < 4) {
                              setDialogState(() => dialogError = dCtx.t('OTP কোড প্রদান করুন', 'Enter OTP code'));
                              return;
                            }
                          } else if (phoneCtrl.text.trim().isEmpty || familyCodeCtrl.text.trim().isEmpty) {
                            setDialogState(() => dialogError = dCtx.t('ফোন নম্বর ও ফ্যামিলি কোড উভয়ই দিন', 'Enter both phone number and family code'));
                            return;
                          }

                          setDialogState(() {
                            busy = true;
                            dialogError = null;
                          });
                          final err = await auth.resetPassword(
                            email: emailCtrl.text.trim(),
                            newPassword: p1,
                            otpCode: (useOtpMode && (emailSent || caregiverNotified)) ? otpCtrl.text.trim() : null,
                            phone: (!useOtpMode || (!emailSent && !caregiverNotified)) ? phoneCtrl.text.trim() : null,
                            familyCode: (!useOtpMode || (!emailSent && !caregiverNotified)) ? familyCodeCtrl.text.trim() : null,
                            isBn: isBn,
                          );
                          if (!ctx.mounted) return;
                          if (err == null) {
                            final resetEmail = emailCtrl.text.trim();
                            Navigator.pop(ctx);
                            if (mounted) {
                              setState(() {
                                _emailCtrl.text = resetEmail;
                                _passCtrl.clear();
                                _error = null;
                              });
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(context.t(
                                    'পাসওয়ার্ড সফলভাবে পরিবর্তন হয়েছে! নতুন পাসওয়ার্ড দিয়ে লগইন করুন।',
                                    'Password reset successfully! Please log in with your new password.',
                                  )),
                                  backgroundColor: AppTheme.success,
                                ),
                              );
                            }
                          } else {
                            setDialogState(() {
                              busy = false;
                              dialogError = err;
                            });
                          }
                        }
                      },
              ),
            ],
          );
        },
      ),
    );
  }

  void _register() async {
    final email = _regEmailCtrl.text.trim();
    final pass = _regPassCtrl.text;
    final firstName = _regFirstNameCtrl.text.trim();
    final lastName = _regLastNameCtrl.text.trim();

    // 1. Common Validation
    if (firstName.isEmpty) {
      setState(() => _error = context.t('অনুগ্রহ করে আপনার নাম প্রদান করুন', 'Please provide your first name'));
      return;
    }

    if (email.isEmpty || pass.isEmpty) {
      setState(() => _error = context.t('ইমেইল এবং পাসওয়ার্ড উভয়ই পূরণ করুন', 'Please provide both email and password'));
      return;
    }

    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      setState(() => _error = context.t('সঠিক ইমেইল ফরম্যাট দিন (যেমন: name@example.com)', 'Please enter a valid email (e.g. name@example.com)'));
      return;
    }

    if (pass.length < 6) {
      setState(() => _error = context.t('পাসওয়ার্ড কমপক্ষে ৬ অক্ষরের হতে হবে', 'Password must be at least 6 characters'));
      return;
    }

    // 2. Role-specific validation
    if (_regRole == 'Caregiver') {
      final phone = _regPhoneCtrl.text.trim();
      if (phone.isEmpty) {
        setState(() => _error = context.t('জরুরি সতর্কবার্তা পাওয়ার জন্য সেবাকারীর ফোন নম্বর আবশ্যক', 'Caregiver phone number is required for emergency alerts'));
        return;
      }
    } else if (_regRole == 'Elderly') {
      final age = _regAgeCtrl.text.trim();
      if (age.isEmpty) {
        setState(() => _error = context.t('বয়োজ্যেষ্ঠের বয়স প্রদান করা আবশ্যক', 'Age is required for Elderly registration'));
        return;
      }
      final emergencyPhone = _regEmergencyContactCtrl.text.trim();
      if (emergencyPhone.isEmpty) {
        setState(() => _error = context.t('জরুরি যোগাযোগ বা সেবাকারীর নম্বর প্রদান করা আবশ্যক', 'Emergency contact phone number is required'));
        return;
      }
      final familyCode = _regFamilyCodeCtrl.text.trim();
      if (familyCode.isEmpty) {
        setState(() => _error = context.t('বয়োজ্যেষ্ঠ নিবন্ধনের জন্য ফ্যামিলি কানেক্ট কোড আবশ্যক', 'Family Connect Code is required for Elderly registration'));
        return;
      }
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    final auth = context.read<AuthState>();
    final careSpace = _regCareSpaceCtrl.text.trim();

    final err = await auth.register(
      email: email,
      password: pass,
      firstName: firstName,
      lastName: lastName,
      careSpaceName: careSpace.isNotEmpty ? careSpace : (context.isBn ? '$firstName পরিবার' : '$firstName Family'),
      role: _regRole,
      phone: _regRole == 'Caregiver' ? _regPhoneCtrl.text.trim() : null,
      age: _regRole == 'Elderly' ? _regAgeCtrl.text.trim() : null,
      medicalCondition: _regRole == 'Elderly' ? _regMedicalConditionCtrl.text.trim() : null,
      emergencyContact: _regRole == 'Elderly' ? _regEmergencyContactCtrl.text.trim() : null,
      relationship: _regRole == 'Caregiver' ? _regRelationshipCtrl.text.trim() : null,
      familyCode: _regRole == 'Elderly' ? _regFamilyCodeCtrl.text.trim() : null,
      isBn: context.isBn,
    );

    if (err != null && mounted) {
      setState(() {
        _loading = false;
        _error = err;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9), // Soft Slate background
      body: SafeArea(
        child: AppShell(
          maxWidth: 480,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24.0, 10.0, 24.0, 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Language Switcher Bar (Compact & Sleek)
                const Align(
                  alignment: Alignment.centerRight,
                  child: LanguageToggle(),
                ),
                const SizedBox(height: 6),

                // App Logo & Branding Header
                Center(
                  child: Column(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF0D9488), Color(0xFF14B8A6)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF0D9488).withValues(alpha: 0.3),
                              blurRadius: 14,
                              offset: const Offset(0, 4),
                            )
                          ],
                        ),
                        child: const Icon(
                          Icons.health_and_safety_rounded,
                          size: 34,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'CareMind',
                        style: Theme.of(context).textTheme.displayLarge?.copyWith(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF0F172A),
                              letterSpacing: -0.5,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        context.t('স্মৃতি ও সেবার ডিজিটাল সঙ্গী', 'Digital Memory & Care Assistant'),
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: const Color(0xFF64748B),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Auth Mode Tab Switcher (লগইন vs সাইন আপ) with smooth sliding pill animation
                Container(
                  height: 46,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final pillWidth = (constraints.maxWidth - 8) / 2;
                      return Stack(
                        children: [
                          // Smooth sliding pill
                          AnimatedPositioned(
                            duration: const Duration(milliseconds: 260),
                            curve: Curves.easeOutCubic,
                            left: _isSignUp ? pillWidth : 0,
                            top: 0,
                            bottom: 0,
                            width: pillWidth,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.08),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                  BoxShadow(
                                    color: const Color(0xFF0D9488).withValues(alpha: 0.08),
                                    blurRadius: 2,
                                    offset: const Offset(0, 1),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // Clickable Tab Buttons
                          Row(
                            children: [
                              Expanded(
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(10),
                                  onTap: () {
                                    if (_isSignUp) {
                                      setState(() {
                                        _isSignUp = false;
                                        _error = null;
                                      });
                                    }
                                  },
                                  child: Center(
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Iconsax.login,
                                          size: 18,
                                          color: !_isSignUp ? AppTheme.primaryDark : const Color(0xFF64748B),
                                        ),
                                        const SizedBox(width: 8),
                                        Flexible(
                                          child: Text(
                                            context.t('লগইন', 'Sign In'),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: !_isSignUp ? FontWeight.w700 : FontWeight.w600,
                                              color: !_isSignUp ? AppTheme.primaryDark : const Color(0xFF64748B),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(10),
                                  onTap: () {
                                    if (!_isSignUp) {
                                      setState(() {
                                        _isSignUp = true;
                                        _error = null;
                                      });
                                    }
                                  },
                                  child: Center(
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Iconsax.user_add,
                                          size: 18,
                                          color: _isSignUp ? AppTheme.primaryDark : const Color(0xFF64748B),
                                        ),
                                        const SizedBox(width: 8),
                                        Flexible(
                                          child: Text(
                                            context.t('নিবন্ধন', 'Sign Up'),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: _isSignUp ? FontWeight.w700 : FontWeight.w600,
                                              color: _isSignUp ? AppTheme.primaryDark : const Color(0xFF64748B),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ),

                const SizedBox(height: 16),

                // Error Banner
                if (_error != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF2F2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFECACA)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Iconsax.warning_2, color: Color(0xFFDC2626), size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _error!,
                            style: const TextStyle(color: Color(0xFFDC2626), fontSize: 13, fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Main Form Card (Login or Sign Up)
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 260),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0.0, 0.03),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      );
                    },
                    child: KeyedSubtree(
                      key: ValueKey<bool>(_isSignUp),
                      child: _isSignUp ? _buildSignUpForm() : _buildLoginForm(),
                    ),
                  ),
                ),

                const SizedBox(height: 20),
                Center(
                  child: Text(
                    'CareMind v1.0 • BUBT Capstone Project',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // LOGIN FORM WIDGET
  Widget _buildLoginForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.t('স্বাগতম', 'Welcome Back'),
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          context.t('আপনার অ্যাকাউন্টে প্রবেশ করতে তথ্য দিন', 'Enter your email and password to log in'),
          style: const TextStyle(
            fontSize: 13.5,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 20),

        // Email Field
        TextField(
          controller: _emailCtrl,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            labelText: context.t('ইমেইল অ্যাড্রেস', 'Email Address'),
            hintText: 'name@caremind.app',
            prefixIcon: const Icon(Iconsax.sms, size: 20),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
          ),
        ),
        const SizedBox(height: 16),

        // Password Field
        TextField(
          controller: _passCtrl,
          obscureText: _obscurePass,
          decoration: InputDecoration(
            labelText: context.t('পাসওয়ার্ড', 'Password'),
            hintText: '••••••••',
            prefixIcon: const Icon(Iconsax.lock, size: 20),
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePass ? Iconsax.eye_slash : Iconsax.eye,
                size: 20,
                color: const Color(0xFF64748B),
              ),
              onPressed: () => setState(() => _obscurePass = !_obscurePass),
            ),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: _loading ? null : _showForgotPasswordDialog,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              context.t('পাসওয়ার্ড ভুলে গেছেন?', 'Forgot Password?'),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.primaryDark,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Submit Button
        AppButton(
          text: context.t('লগইন করুন', 'Log In'),
          icon: const Icon(Iconsax.login, size: 20, color: Colors.white),
          isLoading: _loading,
          onPressed: _loading ? null : _login,
        ),

        const SizedBox(height: 16),
        Center(
          child: TextButton(
            onPressed: () => setState(() {
              _isSignUp = true;
              _error = null;
            }),
            child: RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 13.5, color: Color(0xFF64748B)),
                children: [
                  TextSpan(text: context.t('অ্যাকাউন্ট নেই? ', "Don't have an account? ")),
                  TextSpan(
                    text: context.t('নতুন অ্যাকাউন্ট তৈরি করুন', 'Create New Account'),
                    style: const TextStyle(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // SIGN UP FORM WIDGET WITH ROLE-SPECIFIC INPUTS
  Widget _buildSignUpForm() {
    final isCaregiver = _regRole == 'Caregiver';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.t('নতুন অ্যাকাউন্ট তৈরি', 'Create New Account'),
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          context.t('আপনার ভূমিকার প্রয়োজনীয় তথ্য প্রদান করুন', 'Provide the required information for your role'),
          style: const TextStyle(
            fontSize: 13.5,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 18),

        // 1. Role Selection (Caregiver or Elderly only)
        Text(
          context.t('আপনার ভূমিকা নির্বাচন করুন:', 'Select Your Account Role:'),
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF334155)),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _buildRoleOption('Caregiver', context.t('সেবাকারী', 'Caregiver'), Iconsax.profile_2user),
            const SizedBox(width: 8),
            _buildRoleOption('Elderly', context.t('বয়োজ্যেষ্ঠ', 'Elderly'), Iconsax.user),
          ],
        ),
        const SizedBox(height: 18),

        // Role Info Banner
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isCaregiver ? const Color(0xFFECFDF5) : const Color(0xFFFFFBEB),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isCaregiver ? const Color(0xFFA7F3D0) : const Color(0xFFFDE68A),
            ),
          ),
          child: Row(
            children: [
              Icon(
                isCaregiver ? Iconsax.info_circle : Iconsax.health,
                size: 18,
                color: isCaregiver ? const Color(0xFF059669) : const Color(0xFFD97706),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isCaregiver
                      ? context.t('পরিচর্যাকারী হিসেবে পরিবারের সদস্যদের ওষুধ ও বিভ্রান্তি ট্র্যাক করতে পারবেন।', 'As a Caregiver, you can monitor medications, memory confusion, and receive alerts.')
                      : context.t('বয়োজ্যেষ্ঠ হিসেবে যোগ দিতে সেবাকারীর ফ্যামিলি কোড দিয়ে নিবন্ধন সম্পন্ন করুন।', 'As an Elderly member, register with your family connect code to connect with your caregiver.'),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: isCaregiver ? const Color(0xFF065F46) : const Color(0xFF92400E),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 2. Common Fields: First & Last Name
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _regFirstNameCtrl,
                decoration: InputDecoration(
                  labelText: context.t('প্রথম নাম *', 'First Name *'),
                  hintText: context.t('যেমন: নিরা', 'e.g. Nira'),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _regLastNameCtrl,
                decoration: InputDecoration(
                  labelText: context.t('শেষ নাম', 'Last Name'),
                  hintText: context.t('যেমন: রহমান', 'e.g. Rahman'),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // 3. Common Fields: Email
        TextField(
          controller: _regEmailCtrl,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            labelText: context.t('ইমেইল অ্যাড্রেস *', 'Email Address *'),
            hintText: 'example@caremind.app',
            prefixIcon: const Icon(Iconsax.sms, size: 20),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
          ),
        ),
        const SizedBox(height: 14),

        // 4. Common Fields: Password
        TextField(
          controller: _regPassCtrl,
          obscureText: _obscureRegPass,
          decoration: InputDecoration(
            labelText: context.t('পাসওয়ার্ড (কমপক্ষে ৬ অক্ষর) *', 'Password (min 6 characters) *'),
            hintText: '••••••••',
            prefixIcon: const Icon(Iconsax.lock, size: 20),
            suffixIcon: IconButton(
              icon: Icon(
                _obscureRegPass ? Iconsax.eye_slash : Iconsax.eye,
                size: 20,
                color: const Color(0xFF64748B),
              ),
              onPressed: () => setState(() => _obscureRegPass = !_obscureRegPass),
            ),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
          ),
        ),
        const SizedBox(height: 14),

        // 5. CAREGIVER-SPECIFIC REQUIRED INPUTS
        if (isCaregiver) ...[
          // Caregiver Phone
          TextField(
            controller: _regPhoneCtrl,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: context.t('জরুরি ফোন নম্বর (অ্যালার্টের জন্য) *', 'Caregiver Phone Number (For Alerts) *'),
              hintText: '017XXXXXXXX',
              prefixIcon: const Icon(Iconsax.call, size: 20),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
            ),
          ),
          const SizedBox(height: 14),

          // Caregiver Relationship to Elderly
          TextField(
            controller: _regRelationshipCtrl,
            decoration: InputDecoration(
              labelText: context.t('বয়োজ্যেষ্ঠের সাথে সম্পর্ক *', 'Relationship to Elderly *'),
              hintText: context.t('যেমন: সন্তান, মেয়ে, নাতি, সেবিকা', 'e.g. Son, Daughter, Grandchild, Nurse'),
              prefixIcon: const Icon(Iconsax.people, size: 20),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
            ),
          ),
          const SizedBox(height: 14),

          // Care Space / Family Name
          TextField(
            controller: _regCareSpaceCtrl,
            decoration: InputDecoration(
              labelText: context.t('পরিবার / কেয়ার স্পেস নাম', 'Care Space / Family Name'),
              hintText: context.t('যেমন: রহমান পরিবার', 'e.g. Rahman Family Care'),
              prefixIcon: const Icon(Iconsax.home_2, size: 20),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
            ),
          ),
        ],

        // 6. ELDERLY-SPECIFIC REQUIRED INPUTS
        if (!isCaregiver) ...[
          // Age / Year of birth
          TextField(
            controller: _regAgeCtrl,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: context.t('বয়স (বছর) *', 'Age (Years) *'),
              hintText: context.t('যেমন: ৭২', 'e.g. 72'),
              prefixIcon: const Icon(Iconsax.calendar, size: 20),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
            ),
          ),
          const SizedBox(height: 14),

          // Caregiver Phone
          TextField(
            controller: _regEmergencyContactCtrl,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: context.t('জরুরি সেবাকারীর নম্বর *', 'Caregiver Phone *'),
              hintText: '017XXXXXXXX',
              prefixIcon: const Icon(Iconsax.call_calling, size: 20),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
            ),
          ),
          const SizedBox(height: 14),

          // Health Condition / Cognitive Status
          TextField(
            controller: _regMedicalConditionCtrl,
            decoration: InputDecoration(
              labelText: context.t('স্মৃতি বা শারীরিক অবস্থা', 'Memory or Health Condition'),
              hintText: context.t('যেমন: মৃদু স্মৃতিভ্রম, প্রাথমিক ডিমেনশিয়া', 'e.g. Mild Memory Loss, Early Dementia'),
              prefixIcon: const Icon(Iconsax.heart, size: 20),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
            ),
          ),
          const SizedBox(height: 14),

          // Family Connect Code (Mandatory)
          TextField(
            controller: _regFamilyCodeCtrl,
            decoration: InputDecoration(
              labelText: context.t('পারিবারিক কানেক্ট কোড *', 'Family Connect Code *'),
              hintText: context.t('সেবাকারীর শেয়ার করা কোড দিন (যেমন: CARE-7KQ2PM)', 'Enter invite code from Caregiver (e.g. CARE-7KQ2PM)'),
              prefixIcon: const Icon(Iconsax.key, size: 20),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
            ),
          ),
        ],

        const SizedBox(height: 22),

        // Submit Button
        AppButton(
          text: context.t('নিবন্ধন সম্পন্ন করুন', 'Complete Registration'),
          icon: const Icon(Iconsax.user_add, size: 20, color: Colors.white),
          isLoading: _loading,
          onPressed: _loading ? null : _register,
        ),

        const SizedBox(height: 14),
        Center(
          child: TextButton(
            onPressed: () => setState(() {
              _isSignUp = false;
              _error = null;
            }),
            child: RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 13.5, color: Color(0xFF64748B)),
                children: [
                  TextSpan(text: context.t('ইতিমধ্যে অ্যাকাউন্ট আছে? ', 'Already have an account? ')),
                  TextSpan(
                    text: context.t('লগইন করুন', 'Sign In'),
                    style: const TextStyle(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRoleOption(String roleKey, String label, IconData icon) {
    final isSelected = _regRole == roleKey;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() {
          _regRole = roleKey;
          _error = null;
        }),
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primaryLight : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppTheme.primary : const Color(0xFFCBD5E1),
              width: isSelected ? 2 : 1,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppTheme.primary.withValues(alpha: 0.18),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    )
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 20,
                color: isSelected ? AppTheme.primaryDark : const Color(0xFF64748B),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                    color: isSelected ? AppTheme.primaryDark : const Color(0xFF475569),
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
