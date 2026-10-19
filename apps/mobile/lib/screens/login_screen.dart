import 'package:flutter/material.dart';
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
  final _emailCtrl = TextEditingController(text: 'rahim@caremind.app');
  final _passCtrl = TextEditingController(text: 'password123');
  bool _obscurePass = true;
  String _selectedRole = 'Elderly';

  // Sign up controllers
  final _regFirstNameCtrl = TextEditingController();
  final _regLastNameCtrl = TextEditingController();
  final _regEmailCtrl = TextEditingController();
  final _regPassCtrl = TextEditingController();
  final _regCareSpaceCtrl = TextEditingController();
  String _regRole = 'Caregiver';
  bool _obscureRegPass = true;

  List<Map<String, String>> _getDemoAccounts(BuildContext context) => [
    {
      'role': 'Elderly',
      'label': context.t('👴 রহীম (বয়োজ্যেষ্ঠ)', '👴 Rahim (Elderly)'),
      'email': 'rahim@caremind.app',
      'pass': 'password123',
    },
    {
      'role': 'Caregiver',
      'label': context.t('👩‍⚕️ নিরা (সেবাকারী)', '👩‍⚕️ Nira (Caregiver)'),
      'email': 'nira@caremind.app',
      'pass': 'password123',
    },
    {
      'role': 'Doctor',
      'label': context.t('🩺 ডাঃ কামাল (ডাক্তার)', '🩺 Dr. Kamal (Doctor)'),
      'email': 'dr.kamal@caremind.app',
      'pass': 'password123',
    },
    {
      'role': 'Admin',
      'label': context.t('⚙️ অ্যাডমিন (Admin)', '⚙️ Admin'),
      'email': 'admin@caremind.app',
      'pass': 'password123',
    },
  ];

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _regFirstNameCtrl.dispose();
    _regLastNameCtrl.dispose();
    _regEmailCtrl.dispose();
    _regPassCtrl.dispose();
    _regCareSpaceCtrl.dispose();
    super.dispose();
  }

  void _selectDemoAccount(Map<String, String> acc) {
    setState(() {
      _selectedRole = acc['role']!;
      _emailCtrl.text = acc['email']!;
      _passCtrl.text = acc['pass']!;
      _error = null;
    });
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
    final careSpace = _regCareSpaceCtrl.text.trim();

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

    setState(() {
      _loading = true;
      _error = null;
    });

    final auth = context.read<AuthState>();
    final err = await auth.register(
      email: email,
      password: pass,
      firstName: firstName.isNotEmpty ? firstName : 'নতুন ব্যবহারকারী',
      lastName: lastName,
      careSpaceName: careSpace.isNotEmpty ? careSpace : '${firstName.isNotEmpty ? firstName : "কেয়ার"} পরিবার',
      role: _regRole,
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
                              color: const Color(0xFF0D9488).withOpacity(0.35),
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

                // Auth Mode Tab Switcher (লগইন vs সাইন আপ)
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _isSignUp = false;
                              _error = null;
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: !_isSignUp ? Colors.white : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: !_isSignUp
                                  ? [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.08),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      )
                                    ]
                                  : null,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.login_rounded,
                                  size: 18,
                                  color: !_isSignUp ? AppTheme.primaryDark : const Color(0xFF64748B),
                                ),
                                const SizedBox(width: 6),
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
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _isSignUp = true;
                              _error = null;
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: _isSignUp ? Colors.white : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: _isSignUp
                                  ? [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.08),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      )
                                    ]
                                  : null,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.person_add_alt_1_rounded,
                                  size: 18,
                                  color: _isSignUp ? AppTheme.primaryDark : const Color(0xFF64748B),
                                ),
                                const SizedBox(width: 6),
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
                        const Icon(Icons.error_outline_rounded, color: Color(0xFFDC2626), size: 20),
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

                // Demo Quick Selector Bar (Shown only in Login mode)
                if (!_isSignUp) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.bolt_rounded, size: 18, color: AppTheme.amber),
                            const SizedBox(width: 6),
                            Text(
                              context.t('এক ক্লিকে ডেমো টেস্ট (Quick Demo Login):', 'Quick Demo Account Login:'),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF334155),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _getDemoAccounts(context).map((acc) {
                            final isSelected = _selectedRole == acc['role'];
                            return InkWell(
                              onTap: () => _selectDemoAccount(acc),
                              borderRadius: BorderRadius.circular(10),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                                decoration: BoxDecoration(
                                  color: isSelected ? AppTheme.primaryLight : const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: isSelected ? AppTheme.primary : const Color(0xFFCBD5E1),
                                    width: isSelected ? 1.5 : 1,
                                  ),
                                ),
                                child: Text(
                                  acc['label']!,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                    color: isSelected ? AppTheme.primaryDark : const Color(0xFF475569),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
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
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: _isSignUp ? _buildSignUpForm() : _buildLoginForm(),
                ),

                const SizedBox(height: 20),
                Center(
                  child: Text(
                    'CareMind v1.0 • BUBT Capstone Project',
                    style: TextStyle(fontSize: 12, color: const Color(0xFF94A3B8)),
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
          context.t('লগইন করুন', 'Sign In'),
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          context.t('আপনার অ্যাকাউন্টে প্রবেশ করতে তথ্য দিন', 'Enter your credentials to access your account'),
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
            hintText: 'user@caremind.app',
            prefixIcon: const Icon(Icons.mail_outline_rounded, size: 20),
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
            prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePass ? Icons.visibility_off_outlined : Icons.visibility_outlined,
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
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: _loading ? null : _login,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
                    children: [
                      const Icon(Icons.login_rounded, size: 20, color: Colors.white),
                      const SizedBox(width: 8),
                      Text(
                        context.t('প্রবেশ করুন (Log In)', 'Log In'),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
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

  // SIGN UP FORM WIDGET
  Widget _buildSignUpForm() {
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
          context.t('কেয়ারমাইন্ডে যোগ দিতে নিচের তথ্যগুলো দিন', 'Fill in your details to join CareMind'),
          style: const TextStyle(
            fontSize: 13.5,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 18),

        // Role Picker
        Text(
          context.t('আপনার ভূমিকা (Role):', 'Select Your Role:'),
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF334155)),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _buildRoleOption('Caregiver', context.t('👩‍⚕️ সেবাকারী', '👩‍⚕️ Caregiver')),
            const SizedBox(width: 8),
            _buildRoleOption('Elderly', context.t('👴 বয়োজ্যেষ্ঠ', '👴 Elderly')),
            const SizedBox(width: 8),
            _buildRoleOption('Doctor', context.t('🩺 ডাক্তার', '🩺 Doctor')),
          ],
        ),
        const SizedBox(height: 16),

        // First & Last Name
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _regFirstNameCtrl,
                decoration: InputDecoration(
                  labelText: context.t('প্রথম নাম', 'First Name'),
                  hintText: context.t('যেমন: ফারহানা', 'e.g. Farhana'),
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
                  hintText: context.t('যেমন: ইসলাম', 'e.g. Islam'),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Care Space / Family Name
        TextField(
          controller: _regCareSpaceCtrl,
          decoration: InputDecoration(
            labelText: context.t('পরিবার / কেয়ার স্পেস নাম', 'Care Space / Family Name'),
            hintText: context.t('যেমন: খান পরিবার বা নিরাময় কেয়ার', 'e.g. Khan Family Care'),
            prefixIcon: const Icon(Icons.home_work_outlined, size: 20),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
          ),
        ),
        const SizedBox(height: 14),

        // Email Field
        TextField(
          controller: _regEmailCtrl,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            labelText: context.t('ইমেইল অ্যাড্রেস *', 'Email Address *'),
            hintText: 'example@caremind.app',
            prefixIcon: const Icon(Icons.mail_outline_rounded, size: 20),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
          ),
        ),
        const SizedBox(height: 14),

        // Password Field
        TextField(
          controller: _regPassCtrl,
          obscureText: _obscureRegPass,
          decoration: InputDecoration(
            labelText: context.t('পাসওয়ার্ড (কমপক্ষে ৬ অক্ষর) *', 'Password (min 6 characters) *'),
            hintText: '••••••••',
            prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
            suffixIcon: IconButton(
              icon: Icon(
                _obscureRegPass ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                size: 20,
                color: const Color(0xFF64748B),
              ),
              onPressed: () => setState(() => _obscureRegPass = !_obscureRegPass),
            ),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
          ),
        ),
        const SizedBox(height: 22),

        // Submit Button
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: _loading ? null : _register,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
                    children: [
                      const Icon(Icons.person_add_alt_1_rounded, size: 20, color: Colors.white),
                      const SizedBox(width: 8),
                      Text(
                        context.t('নিবন্ধন সম্পন্ন করুন (Sign Up)', 'Complete Registration'),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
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

  Widget _buildRoleOption(String roleKey, String label) {
    final isSelected = _regRole == roleKey;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _regRole = roleKey),
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primaryLight : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? AppTheme.primary : const Color(0xFFCBD5E1),
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? AppTheme.primaryDark : const Color(0xFF475569),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
