import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../widgets/custom_text_field.dart';
// lib/presentation/screens/auth/login_screen.dart


class LoginScreen extends StatefulWidget {
  final bool isWebDashboard;
  const LoginScreen({super.key, this.isWebDashboard = false});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthProvider>().clearError();

    final success = await context.read<AuthProvider>().signIn(
          email: _emailCtrl.text.trim(),
          password: _passCtrl.text,
          isWebDashboard: widget.isWebDashboard,
        );

    if (!mounted) return;

    if (success) {
      final role = context.read<AuthProvider>().currentUser?.role;
      switch (role) {
        case AppConstants.roleAdmin:
          Navigator.pushReplacementNamed(context, '/admin-dashboard');
          break;
        case AppConstants.rolePharmacy:
          Navigator.pushReplacementNamed(context, '/pharmacy-dashboard');
          break;
        default:
          Navigator.pushReplacementNamed(context, '/user-home');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWeb = kIsWeb || widget.isWebDashboard;
    final size = MediaQuery.of(context).size;

    if (isWeb) {
      return _buildWebLayout(size);
    }
    return _buildMobileLayout();
  }

  // ─── Web Layout ─────────────────────────────────────────────────────────

  Widget _buildWebLayout(Size size) {
    return Scaffold(
      body: Row(
        children: [
          // Left panel - branding
          if (size.width > 900)
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF0A1628), Color(0xFF0D47A1), Color(0xFF01579B)],
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(56),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(
                          Icons.local_pharmacy_rounded,
                          size: 48,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'MedAvail\nWah Cantt',
                        style: TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Emergency Medicine Availability System\nfor Wah Cantonment Region',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white.withValues(alpha: 0.7),
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 32),
                      _buildFeatureTile(Icons.search_rounded, 'Real-time Medicine Search'),
                      const SizedBox(height: 16),
                      _buildFeatureTile(Icons.location_on_rounded, 'Pharmacy Location Mapping'),
                      const SizedBox(height: 16),
                      _buildFeatureTile(Icons.bookmark_rounded, 'Quick Medicine Reservations'),
                    ],
                  ),
                ),
              ),
            ),

          // Right panel - form
          SizedBox(
            width: size.width > 900 ? 480 : size.width,
            child: Container(
              color: const Color(AppColors.bgLight),
              padding: const EdgeInsets.all(48),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 380),
                  child: _buildForm(isWeb: true),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureTile(IconData icon, String label) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: Colors.white, size: 18),
        ),
        const SizedBox(width: 12),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 14)),
      ],
    );
  }

  // ─── Mobile Layout ───────────────────────────────────────────────────────

  Widget _buildMobileLayout() {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 48),
              // Logo
              Center(
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1565C0), Color(0xFF0277BD)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF1565C0).withValues(alpha: 0.35),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.local_pharmacy_rounded,
                    size: 40,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                'Welcome Back',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: Color(AppColors.textPrimary),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Sign in to find medicines near you',
                style: TextStyle(
                  fontSize: 15,
                  color: Color(AppColors.textSecondary),
                ),
              ),
              const SizedBox(height: 36),
              _buildForm(isWeb: false),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Shared Form ─────────────────────────────────────────────────────────

  Widget _buildForm({required bool isWeb}) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        return Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (isWeb) ...[
                // Back to landing page
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => Navigator.pushReplacementNamed(context, '/landing'),
                    icon: const Icon(Icons.arrow_back_rounded, size: 16),
                    label: const Text('Back to Home'),
                    style: TextButton.styleFrom(
                      foregroundColor: Color(AppColors.textSecondary),
                      padding: EdgeInsets.zero,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Sign In',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: Color(AppColors.textPrimary),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.isWebDashboard
                      ? 'Pharmacy & Admin Portal'
                      : 'User Portal',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(AppColors.textSecondary),
                  ),
                ),
                const SizedBox(height: 32),
              ],

              // Email
              CustomTextField(
                controller: _emailCtrl,
                label: 'Email Address',
                hint: 'Enter your email',
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Email is required';
                  if (!val.contains('@')) return 'Enter a valid email';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Password
              CustomTextField(
                controller: _passCtrl,
                label: 'Password',
                hint: 'Enter your password',
                prefixIcon: Icons.lock_outline_rounded,
                obscureText: _obscurePassword,
                suffixIcon: IconButton(
                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                  icon: Icon(
                    _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    color: const Color(AppColors.textHint),
                  ),
                ),
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Password is required';
                  if (val.length < 6) return 'Password must be at least 6 characters';
                  return null;
                },
              ),
              const SizedBox(height: 8),

              // Forgot password
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _showForgotPassword,
                  child: const Text('Forgot Password?'),
                ),
              ),

              // Error message
              if (auth.errorMessage != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEBEE),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFFFCDD2)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: Color(AppColors.error), size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          auth.errorMessage!,
                          style: const TextStyle(
                            color: Color(AppColors.error),
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // Login button
              LoadingButton(
                onPressed: _login,
                isLoading: auth.isLoading,
                label: 'Sign In',
                icon: Icons.login_rounded,
              ),

              const SizedBox(height: 24),
              const Row(
                children: [
                  Expanded(child: Divider()),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text('or', style: TextStyle(color: Color(AppColors.textHint))),
                  ),
                  Expanded(child: Divider()),
                ],
              ),
              const SizedBox(height: 24),

              // Register options
              if (!widget.isWebDashboard) ...[
                OutlinedButton(
                  onPressed: () => Navigator.pushNamed(context, '/register'),
                  child: const Text('Create User Account'),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => Navigator.pushNamed(context, '/register-pharmacy'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(AppColors.accent),
                    side: const BorderSide(color: Color(AppColors.accent)),
                  ),
                  child: const Text('Register Your Pharmacy'),
                ),
              ] else ...[
                Center(
                  child: TextButton.icon(
                    onPressed: () => Navigator.pushNamed(context, '/register-pharmacy'),
                    icon: const Icon(Icons.add_business_outlined, size: 18),
                    label: const Text('Register New Pharmacy'),
                  ),
                ),
              ],

              if (!kIsWeb) ...[
                const SizedBox(height: 16),
                Center(
                  child: TextButton(
                    onPressed: () => Navigator.pushNamed(context, '/login-web'),
                    child: const Text('Go to Web Dashboard'),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  void _showForgotPassword() {
    final emailCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset Password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Enter your email to receive a password reset link.'),
            const SizedBox(height: 16),
            TextField(
              controller: emailCtrl,
              decoration: const InputDecoration(
                labelText: 'Email',
                hintText: 'your@email.com',
              ),
              keyboardType: TextInputType.emailAddress,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (emailCtrl.text.contains('@')) {
                final success = await context
                    .read<AuthProvider>()
                    .resetPassword(emailCtrl.text.trim());
                if (!mounted) return;
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(success
                      ? 'Reset link sent to ${emailCtrl.text}'
                      : 'Failed to send reset email'),
                ));
              }
            },
            child: const Text('Send Reset Link'),
          ),
        ],
      ),
    );
  }
}
