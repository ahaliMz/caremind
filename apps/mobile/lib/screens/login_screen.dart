import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import '../auth_state.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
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
    final err = await auth.login(email, pass);

    if (err != null && mounted) {
      setState(() {
        _loading = false;
        _error = err;
      });
    }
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
      final emergencyPhone = _regEmergencyContactCtrl.text.trim();
      if (emergencyPhone.isEmpty) {
        setState(() => _error = context.t('জরুরি যোগাযোগ বা সেবাকারীর নম্বর প্রদান করা আবশ্যক', 'Emergency contact phone number is required'));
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
      careSpaceName: careSpace.isNotEmpty ? careSpace : '$firstName পরিবার',
      role: _regRole,
      phone: _regRole == 'Caregiver' ? _regPhoneCtrl.text.trim() : null,
      age: _regRole == 'Elderly' ? _regAgeCtrl.text.trim() : null,
      medicalCondition: _regRole == 'Elderly' ? _regMedicalConditionCtrl.text.trim() : null,
      emergencyContact: _regRole == 'Elderly' ? _regEmergencyContactCtrl.text.trim() : null,
      relationship: _regRole == 'Caregiver' ? _regRelationshipCtrl.text.trim() : null,
      familyCode: _regRole == 'Elderly' ? _regFamilyCodeCtrl.text.trim() : null,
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
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 28.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Language Switcher Bar
                Align(
                  alignment: Alignment.centerRight,
                  child: const LanguageToggle(expanded: true),
                ),
                const SizedBox(height: 12),

                // App Logo & Branding Header
                Center(
                  child: Column(
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF0D9488), Color(0xFF14B8A6)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF0D9488).withValues(alpha: 0.35),
                              blurRadius: 18,
                              offset: const Offset(0, 6),
                            )
                          ],
                        ),
                        child: const Icon(
                          Icons.health_and_safety_rounded,
                          size: 40,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'CareMind',
                        style: Theme.of(context).textTheme.displayLarge?.copyWith(
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF0F172A),
                              letterSpacing: -0.5,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.t('স্মৃতি ও সেবার ডিজিটাল সঙ্গী', 'Digital Memory & Care Assistant'),
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: const Color(0xFF64748B),
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Auth Mode Tab Switcher (লগইন vs সাইন আপ) with smooth sliding pill animation
                Container(
                  height: 48,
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
                                        Text(
                                          context.t('লগইন (Sign In)', 'Sign In'),
                                          style: TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: !_isSignUp ? FontWeight.w700 : FontWeight.w600,
                                            color: !_isSignUp ? AppTheme.primaryDark : const Color(0xFF64748B),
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
                                        Text(
                                          context.t('নিবন্ধন (Sign Up)', 'Sign Up'),
                                          style: TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: _isSignUp ? FontWeight.w700 : FontWeight.w600,
                                            color: _isSignUp ? AppTheme.primaryDark : const Color(0xFF64748B),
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
        const SizedBox(height: 24),

        // Submit Button
        ElevatedButton(
          onPressed: _loading ? null : _login,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primary,
            minimumSize: const Size.fromHeight(56),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            elevation: 2,
          ),
          child: _loading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Icon(Iconsax.login, size: 20, color: Colors.white),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        context.t('প্রবেশ করুন (Log In)', 'Log In'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.25,
                        ),
                      ),
                    ),
                  ],
                ),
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
          context.t('আপনার ভূমিকা নির্বাচন করুন (Select Role):', 'Select Your Account Role:'),
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF334155)),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _buildRoleOption('Caregiver', context.t('👩‍⚕️ সেবাকারী / পরিচর্যাকারী', '👩‍⚕️ Caregiver'), Iconsax.profile_2user),
            const SizedBox(width: 8),
            _buildRoleOption('Elderly', context.t('👴 বয়োজ্যেষ্ঠ / রোগী', '👴 Elderly'), Iconsax.user),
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
                      : context.t('বয়োজ্যেষ্ঠ হিসেবে আপনি ভয়েসে কথা বলতে, ওষুধ চেক করতে এবং জরুরি সাহায্য চাইতে পারবেন।', 'As an Elderly user, you get easy voice memory retrieval, medicine checks, and SOS.'),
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
          Row(
            children: [
              Expanded(
                flex: 2,
                child: TextField(
                  controller: _regAgeCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: context.t('বয়স (বছর) *', 'Age (Years) *'),
                    hintText: context.t('যেমন: ৭২', 'e.g. 72'),
                    prefixIcon: const Icon(Iconsax.calendar, size: 19),
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 3,
                child: TextField(
                  controller: _regEmergencyContactCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: context.t('জরুরি সেবাকারীর নম্বর *', 'Caregiver Phone *'),
                    hintText: '017XXXXXXXX',
                    prefixIcon: const Icon(Iconsax.call_calling, size: 19),
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                  ),
                ),
              ),
            ],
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

          // Family Connect Code (Optional)
          TextField(
            controller: _regFamilyCodeCtrl,
            decoration: InputDecoration(
              labelText: context.t('পরিবারের কোড (ঐচ্ছিক)', 'Family Connect Code (Optional)'),
              hintText: context.t('সেবাকারীর শেয়ার করা কোড (যদি থাকে)', 'Invite code from Caregiver (if any)'),
              prefixIcon: const Icon(Iconsax.key, size: 20),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
            ),
          ),
        ],

        const SizedBox(height: 22),

        // Submit Button
        ElevatedButton(
          onPressed: _loading ? null : _register,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primary,
            minimumSize: const Size.fromHeight(56),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            elevation: 2,
          ),
          child: _loading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Icon(Iconsax.user_add, size: 20, color: Colors.white),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        context.t('নিবন্ধন সম্পন্ন করুন (Sign Up)', 'Complete Registration'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.25,
                        ),
                      ),
                    ),
                  ],
                ),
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
                size: 18,
                color: isSelected ? AppTheme.primaryDark : const Color(0xFF64748B),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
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
