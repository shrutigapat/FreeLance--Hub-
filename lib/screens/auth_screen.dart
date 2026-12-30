import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../widgets/common_widgets.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, this.showRegisterInitially = false});

  final bool showRegisterInitially;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  late bool register;

  @override
  void initState() {
    super.initState();
    register = widget.showRegisterInitially;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 470),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const BrandMark(),
              const SizedBox(height: 55),
              Text(
                register ? 'Create your account' : 'Welcome back',
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.ink,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                register
                    ? 'Start building your freelance career today.'
                    : 'Log in to continue where you left off.',
                style: const TextStyle(color: AppTheme.muted),
              ),
              const SizedBox(height: 28),
              if (register) ...[
                const TextField(
                  decoration: InputDecoration(labelText: 'Full name'),
                ),
                const SizedBox(height: 14),
              ],
              const TextField(
                decoration: InputDecoration(
                  labelText: 'Email address',
                  prefixIcon: Icon(Icons.mail_outline),
                ),
              ),
              const SizedBox(height: 14),
              const TextField(
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: Icon(Icons.lock_outline),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: PrimaryButton(
                  label: register ? 'Create account' : 'Log in',
                  onPressed: () => Navigator.pushReplacementNamed(
                    context,
                    '/student-dashboard',
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: TextButton(
                  onPressed: () {
                    if (!register) {
                      Navigator.pushNamed(context, '/register');
                    } else {
                      setState(() => register = false);
                    }
                  },
                  child: Text(
                    register
                        ? 'Already have an account? Log in'
                        : 'New here? Create an account',
                  ),
                ),
              ),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Back to home'),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
