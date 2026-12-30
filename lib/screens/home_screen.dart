import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../widgets/common_widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  )..forward();
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const BrandMark(),
        actions: [
          TextButton(
            onPressed: () => Navigator.pushNamed(context, '/about'),
            child: const Text('How it works'),
          ),
          OutlinedButton(
            onPressed: () => Navigator.pushNamed(context, '/auth'),
            child: const Text('Log in'),
          ),
          const SizedBox(width: 12),
          PrimaryButton(
            label: 'Get started',
            onPressed: () => Navigator.pushNamed(context, '/register'),
          ),
          const SizedBox(width: 20),
        ],
      ),
      body: FadeTransition(
        opacity: CurvedAnimation(parent: _controller, curve: Curves.easeOut),
        child: SingleChildScrollView(
          child: Column(
            children: [
              _HeroSection(),
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 58,
                  horizontal: 24,
                ),
                child: Column(
                  children: [
                    const Text(
                      'Everything you need to start',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.ink,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'From your first pitch to your best portfolio piece.',
                      style: TextStyle(color: AppTheme.muted),
                    ),
                    const SizedBox(height: 30),
                    Wrap(
                      spacing: 18,
                      runSpacing: 18,
                      children: const [
                        _Feature(
                          icon: Icons.explore_outlined,
                          title: 'Discover work',
                          text:
                              'Find flexible projects that fit your skills and schedule.',
                        ),
                        _Feature(
                          icon: Icons.rocket_launch_outlined,
                          title: 'Grow faster',
                          text:
                              'Build experience with real clients and real outcomes.',
                        ),
                        _Feature(
                          icon: Icons.groups_outlined,
                          title: 'Meet your people',
                          text:
                              'Join a community of ambitious student freelancers.',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(24, 76, 24, 80),
    color: Colors.white,
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1120),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          runSpacing: 45,
          children: [
            SizedBox(width: 520, child: _HeroCopy()),
            _HeroIllustration(),
          ],
        ),
      ),
    ),
  );
}

class _HeroCopy extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: const Color(0xFFEAF1FF),
          borderRadius: BorderRadius.circular(30),
        ),
        child: const Text(
          'THE CAMPUS TALENT NETWORK',
          style: TextStyle(
            color: AppTheme.blue,
            fontWeight: FontWeight.w700,
            fontSize: 11,
            letterSpacing: 1,
          ),
        ),
      ),
      const SizedBox(height: 21),
      const Text(
        'Your skills.\nYour first client.',
        style: TextStyle(
          fontSize: 52,
          height: 1.08,
          fontWeight: FontWeight.w900,
          color: AppTheme.ink,
        ),
      ),
      const SizedBox(height: 18),
      const Text(
        'FreelanceHub helps college students find meaningful projects, build proof of work, and get paid for what they love.',
        style: TextStyle(color: AppTheme.muted, fontSize: 17, height: 1.6),
      ),
      const SizedBox(height: 29),
      Wrap(
        spacing: 12,
        children: [
          PrimaryButton(
            label: 'Find a project',
            icon: Icons.arrow_forward_rounded,
            onPressed: () => Navigator.pushNamed(context, '/browse'),
          ),
          OutlinedButton.icon(
            onPressed: () => Navigator.pushNamed(context, '/post-project'),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Post a project'),
          ),
        ],
      ),
      const SizedBox(height: 28),
      const Row(
        children: [
          Icon(Icons.verified_rounded, color: AppTheme.blue, size: 18),
          SizedBox(width: 7),
          Text(
            'Built for students, trusted by teams',
            style: TextStyle(color: AppTheme.muted, fontSize: 13),
          ),
        ],
      ),
    ],
  );
}

class _HeroIllustration extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    width: 390,
    height: 320,
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [AppTheme.blue, Color(0xFF6D5DFE)],
      ),
      borderRadius: BorderRadius.circular(28),
    ),
    child: Stack(
      children: [
        Positioned(
          left: 30,
          top: 45,
          child: Container(
            width: 300,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Project match', style: TextStyle(color: AppTheme.muted)),
                SizedBox(height: 8),
                Text(
                  'Design a brand identity',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
                ),
                SizedBox(height: 14),
                Text(
                  '98% skill match',
                  style: TextStyle(
                    color: AppTheme.blue,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          bottom: 25,
          right: 23,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Text(
              '₹12,000 earned',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    ),
  );
}

class _Feature extends StatelessWidget {
  const _Feature({required this.icon, required this.title, required this.text});
  final IconData icon;
  final String title;
  final String text;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 300,
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppTheme.blue, size: 30),
            const SizedBox(height: 17),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              text,
              style: const TextStyle(color: AppTheme.muted, height: 1.45),
            ),
          ],
        ),
      ),
    ),
  );
}
