// lib/screens/register_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/auth_service.dart';
import '../constants/app_theme.dart';
import '../constants/app_constants.dart';
import '../widgets/app_widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey      = GlobalKey<FormState>();
  final _emailCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl  = TextEditingController();

  bool _obscurePass    = true;
  bool _obscureConfirm = true;
  bool _isLoading      = false;

  // "Admin" or "User" — exactly what backend validates
  String _role = AppConstants.roleUser; // starts as "User"

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final result = await AuthService.register(
      email:           _emailCtrl.text.trim(),
      password:        _passwordCtrl.text,
      confirmPassword: _confirmCtrl.text,
      role:            _role, // "Admin" or "User"
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result.success) {
      showAppSnackbar(context, 'Account created! Please sign in.', isSuccess: true);
      await Future.delayed(const Duration(milliseconds: 800));
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/login');
    } else {
      showAppSnackbar(context, result.error ?? 'Registration failed', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),

                // ── Title ─────────────────────────────────────
                Text('Create account',
                    style: Theme.of(context).textTheme.displayLarge)
                    .animate().fadeIn(duration: 400.ms).slideY(begin: 0.2, end: 0),
                const SizedBox(height: 8),
                Text('Join TITA to manage your devices',
                    style: Theme.of(context).textTheme.bodyMedium)
                    .animate(delay: 80.ms).fadeIn(duration: 400.ms),
                const SizedBox(height: 40),

                // ── Email ──────────────────────────────────────
                AppTextField(
                  label: 'Email',
                  hint: 'you@example.com',
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Email is required';
                    if (!v.contains('@') || !v.contains('.')) return 'Enter a valid email';
                    return null;
                  },
                ).animate(delay: 120.ms).fadeIn(duration: 400.ms),
                const SizedBox(height: 16),

                // ── Password ───────────────────────────────────
                AppTextField(
                  label: 'Password',
                  hint: '••••••••',
                  controller: _passwordCtrl,
                  obscureText: _obscurePass,
                  textInputAction: TextInputAction.next,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePass ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      color: AppTheme.darkGray, size: 20,
                    ),
                    onPressed: () => setState(() => _obscurePass = !_obscurePass),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Password is required';
                    if (v.length < 6) return 'Minimum 6 characters';
                    return null;
                  },
                ).animate(delay: 160.ms).fadeIn(duration: 400.ms),
                const SizedBox(height: 16),

                // ── Confirm Password ───────────────────────────
                AppTextField(
                  label: 'Confirm Password',
                  hint: '••••••••',
                  controller: _confirmCtrl,
                  obscureText: _obscureConfirm,
                  textInputAction: TextInputAction.done,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirm ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      color: AppTheme.darkGray, size: 20,
                    ),
                    onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Please confirm your password';
                    if (v != _passwordCtrl.text) return 'Passwords do not match';
                    return null;
                  },
                ).animate(delay: 200.ms).fadeIn(duration: 400.ms),
                const SizedBox(height: 24),

                // ── Role Selector ──────────────────────────────
                Text('Select Role',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontSize: 13,
                          color: AppTheme.darkGray,
                        ))
                    .animate(delay: 240.ms).fadeIn(duration: 400.ms),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _RoleChip(
                      label: 'User',
                      icon: Icons.person_outline,
                      selected: _role == AppConstants.roleUser,
                      onTap: () => setState(() => _role = AppConstants.roleUser),
                    ),
                    const SizedBox(width: 12),
                    _RoleChip(
                      label: 'Admin',
                      icon: Icons.admin_panel_settings_outlined,
                      selected: _role == AppConstants.roleAdmin,
                      onTap: () => setState(() => _role = AppConstants.roleAdmin),
                    ),
                  ],
                ).animate(delay: 260.ms).fadeIn(duration: 400.ms),
                const SizedBox(height: 32),

                // ── Submit ─────────────────────────────────────
                PrimaryButton(
                  label: 'Create Account',
                  onPressed: _submit,
                  isLoading: _isLoading,
                ).animate(delay: 300.ms).fadeIn(duration: 400.ms),
                const SizedBox(height: 24),

                // ── Sign in link ───────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Already have an account? ',
                        style: Theme.of(context).textTheme.bodyMedium),
                    GestureDetector(
                      onTap: () => Navigator.pushReplacementNamed(context, '/login'),
                      child: const Text('Sign In',
                          style: TextStyle(
                            color: AppTheme.black,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          )),
                    ),
                  ],
                ).animate(delay: 340.ms).fadeIn(duration: 400.ms),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _RoleChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: selected ? AppTheme.black : AppTheme.lightGray,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AppTheme.black : AppTheme.divider,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18,
                  color: selected ? AppTheme.white : AppTheme.darkGray),
              const SizedBox(width: 8),
              Text(label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: selected ? AppTheme.white : AppTheme.darkGray,
                  )),
            ],
          ),
        ),
      ),
    );
  }
}
