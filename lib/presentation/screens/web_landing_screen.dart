import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
// lib/presentation/screens/web_landing_screen.dart

class WebLandingScreen extends StatefulWidget {
  const WebLandingScreen({super.key});

  @override
  State<WebLandingScreen> createState() => _WebLandingScreenState();
}

class _WebLandingScreenState extends State<WebLandingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Navbar(
              onSignIn: () =>
                  Navigator.pushReplacementNamed(context, '/login-web'),
              onRegister: () =>
                  Navigator.pushNamed(context, '/register-pharmacy'),
            ),
            FadeTransition(
              opacity: _fade,
              child: SlideTransition(
                position: _slide,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _HeroSection(
                      onFindMedicine: () =>
                          Navigator.pushNamed(context, '/register'),
                      onPharmacyPortal: () =>
                          Navigator.pushReplacementNamed(context, '/login-web'),
                    ),
                    const _StatsBar(),
                    const _FeaturesSection(),
                    const _HowItWorksSection(),
                    const _Footer(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Navbar ──────────────────────────────────────────────────────────────────

class _Navbar extends StatelessWidget {
  final VoidCallback onSignIn;
  final VoidCallback onRegister;
  const _Navbar({required this.onSignIn, required this.onRegister});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
      child: Row(
        children: [
          // Logo
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(AppColors.primaryBlue),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.local_pharmacy_rounded,
                color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          const Text(
            'MedAvail WAH',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(AppColors.textPrimary),
              letterSpacing: -0.3,
            ),
          ),
          const Spacer(),
          TextButton(
            onPressed: onRegister,
            child: const Text('Register Pharmacy',
                style: TextStyle(color: Color(AppColors.primaryBlue))),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: onSignIn,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(AppColors.primaryBlue),
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Sign In'),
          ),
        ],
      ),
    );
  }
}

// ─── Hero ─────────────────────────────────────────────────────────────────────

class _HeroSection extends StatelessWidget {
  final VoidCallback onFindMedicine;
  final VoidCallback onPharmacyPortal;
  const _HeroSection(
      {required this.onFindMedicine, required this.onPharmacyPortal});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0A1628), Color(0xFF0D47A1), Color(0xFF0277BD)],
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 96),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: Colors.white.withValues(alpha: 0.2)),
            ),
            child: const Text(
              '🏥  Emergency Medicine Availability — Wah Cantonment',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ),
          const SizedBox(height: 32),
          const Text(
            'Find Any Medicine\nInstantly in Wah Cantt',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 56,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              height: 1.1,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Real-time medicine availability across pharmacies in Wah Cantonment.\nSearch, locate, and reserve your medicines before you visit.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              color: Colors.white.withValues(alpha: 0.75),
              height: 1.7,
            ),
          ),
          const SizedBox(height: 48),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            alignment: WrapAlignment.center,
            children: [
              FilledButton.icon(
                onPressed: onFindMedicine,
                icon: const Icon(Icons.search_rounded),
                label: const Text('Find Medicine Now',
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600)),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(AppColors.primaryBlue),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 32, vertical: 18),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
              OutlinedButton.icon(
                onPressed: onPharmacyPortal,
                icon: const Icon(Icons.storefront_rounded),
                label: const Text('Pharmacy Portal',
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(
                      color: Colors.white.withValues(alpha: 0.5),
                      width: 1.5),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 32, vertical: 18),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Stats Bar ────────────────────────────────────────────────────────────────

class _StatsBar extends StatelessWidget {
  const _StatsBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 80),
      child: Wrap(
        alignment: WrapAlignment.spaceEvenly,
        runSpacing: 24,
        children: const [
          _StatItem(value: '24/7', label: 'Real-time Updates'),
          _StatItem(value: '100%', label: 'Free to Use'),
          _StatItem(value: 'Fast', label: 'Medicine Search'),
          _StatItem(value: 'Wah Cantt', label: 'Coverage Area'),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  const _StatItem({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: Color(AppColors.primaryBlue),
            )),
        const SizedBox(height: 4),
        Text(label,
            style: const TextStyle(
              fontSize: 14,
              color: Color(AppColors.textSecondary),
            )),
      ],
    );
  }
}

// ─── Features ─────────────────────────────────────────────────────────────────

class _FeaturesSection extends StatelessWidget {
  const _FeaturesSection();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF4F6FB),
      padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 72),
      child: Column(
        children: [
          const Text('Everything You Need',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w800,
                color: Color(AppColors.textPrimary),
              )),
          const SizedBox(height: 8),
          const Text(
            'Designed for patients and pharmacies in Wah Cantonment',
            style: TextStyle(
                fontSize: 16, color: Color(AppColors.textSecondary)),
          ),
          const SizedBox(height: 52),
          Wrap(
            spacing: 24,
            runSpacing: 24,
            alignment: WrapAlignment.center,
            children: const [
              _FeatureCard(
                icon: Icons.search_rounded,
                color: Color(0xFF1565C0),
                title: 'Smart Medicine Search',
                description:
                    'Search medicines by name or category across all pharmacies in real time.',
              ),
              _FeatureCard(
                icon: Icons.location_on_rounded,
                color: Color(0xFF2E7D32),
                title: 'Pharmacy Map',
                description:
                    'See all pharmacies on an interactive map and find the one nearest to you.',
              ),
              _FeatureCard(
                icon: Icons.bookmark_added_rounded,
                color: Color(0xFF6A1B9A),
                title: 'Reserve Medicine',
                description:
                    'Reserve your medicine online and collect it at the pharmacy — no waiting.',
              ),
              _FeatureCard(
                icon: Icons.inventory_2_rounded,
                color: Color(0xFFC62828),
                title: 'Inventory Management',
                description:
                    'Pharmacies manage stock in real time so patients always see accurate availability.',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String description;
  const _FeatureCard(
      {required this.icon,
      required this.color,
      required this.title,
      required this.description});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(height: 18),
          Text(title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(AppColors.textPrimary),
              )),
          const SizedBox(height: 8),
          Text(description,
              style: const TextStyle(
                fontSize: 14,
                color: Color(AppColors.textSecondary),
                height: 1.6,
              )),
        ],
      ),
    );
  }
}

// ─── How It Works ─────────────────────────────────────────────────────────────

class _HowItWorksSection extends StatelessWidget {
  const _HowItWorksSection();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 72),
      child: Column(
        children: [
          const Text('How It Works',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w800,
                color: Color(AppColors.textPrimary),
              )),
          const SizedBox(height: 8),
          const Text('Get your medicine in 3 simple steps',
              style: TextStyle(
                  fontSize: 16, color: Color(AppColors.textSecondary))),
          const SizedBox(height: 52),
          Wrap(
            spacing: 32,
            runSpacing: 32,
            alignment: WrapAlignment.center,
            children: const [
              _StepCard(
                  step: '01',
                  icon: Icons.app_registration_rounded,
                  title: 'Create Account',
                  description:
                      'Register for free as a patient in under a minute.'),
              _StepCard(
                  step: '02',
                  icon: Icons.manage_search_rounded,
                  title: 'Search Medicine',
                  description:
                      'Type the medicine name and see which pharmacies have it in stock.'),
              _StepCard(
                  step: '03',
                  icon: Icons.check_circle_outline_rounded,
                  title: 'Reserve & Collect',
                  description:
                      'Reserve online, then visit the pharmacy to collect your medicine.'),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  final String step;
  final IconData icon;
  final String title;
  final String description;
  const _StepCard(
      {required this.step,
      required this.icon,
      required this.title,
      required this.description});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 240,
      child: Column(
        children: [
          Stack(
            alignment: Alignment.topRight,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: const Color(AppColors.primaryBlue).withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon,
                    color: const Color(AppColors.primaryBlue), size: 32),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(AppColors.primaryBlue),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(step,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: Color(AppColors.textPrimary),
              )),
          const SizedBox(height: 8),
          Text(description,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: Color(AppColors.textSecondary),
                height: 1.6,
              )),
        ],
      ),
    );
  }
}

// ─── Footer ───────────────────────────────────────────────────────────────────

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF0A1628),
      padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 36),
      child: Row(
        children: [
          const Icon(Icons.local_pharmacy_rounded,
              color: Colors.white54, size: 18),
          const SizedBox(width: 8),
          const Text('MedAvail WAH — Emergency Medicine Availability System',
              style: TextStyle(color: Colors.white54, fontSize: 13)),
          const Spacer(),
          const Text('Wah Cantonment, Pakistan',
              style: TextStyle(color: Colors.white38, fontSize: 13)),
        ],
      ),
    );
  }
}
