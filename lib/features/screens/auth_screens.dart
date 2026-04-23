import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/common.dart';
import '../providers/app_providers.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Expanded(
              child: EditorialHero(
                imageUrl: 'https://images.unsplash.com/photo-1499856871958-5b9627545d1a?w=1200',
                title: 'Explore like a local',
                subtitle:
                    'Find hidden gems, warm meals, local stories, and neighborhood favorites that never make the guidebooks.',
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Text(
                    'LikeALocal',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            CTAButtonRow(
              primaryLabel: 'Get Started',
              primaryAction: () => context.go('/quiz'),
              secondaryLabel: 'Sign In',
              secondaryAction: () => context.go('/login'),
            ),
          ],
        ),
      ),
    );
  }
}

class TravelStyleQuizScreen extends StatefulWidget {
  const TravelStyleQuizScreen({super.key});

  @override
  State<TravelStyleQuizScreen> createState() => _TravelStyleQuizScreenState();
}

class _TravelStyleQuizScreenState extends State<TravelStyleQuizScreen> {
  static const options = [
    'Foodie',
    'Hidden Gems',
    'Nightlife',
    'Culture',
    'Adventure',
    'Budget',
  ];

  @override
  Widget build(BuildContext context) {
    final profileProvider = context.watch<UserProfileProvider>();
    final selected = profileProvider.selectedTravelStyles.toSet();

    return PageScaffold(
      title: 'Travel Style Quiz',
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const InlineInfoCard(
              title: 'Step 1 of 2',
              body: 'Choose the travel moods you want the AI guide and explore feed to learn from.',
              icon: Icons.tune_rounded,
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: options.map((option) {
                final isSelected = selected.contains(option);
                return FilterChip(
                  label: Text(option),
                  selected: isSelected,
                  onSelected: (value) {
                    final next = selected.toList();
                    if (value) {
                      next.add(option);
                    } else {
                      next.remove(option);
                    }
                    profileProvider.updateTravelStyles(next);
                  },
                );
              }).toList(),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: selected.isEmpty ? null : () => context.go('/signup'),
              child: const Text('Continue'),
            ),
          ],
        ),
      ),
    );
  }
}

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _nameController = TextEditingController(text: 'Maya Soliman');
  final _emailController = TextEditingController(text: 'maya@likealocal.app');
  final _passwordController = TextEditingController(text: 'password123');

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profileProvider = context.watch<UserProfileProvider>();
    return PageScaffold(
      title: 'Join the Community',
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const InlineInfoCard(
            title: 'Warm editorial onboarding',
            body: 'Create your account and we will use your travel style to shape the first recommendations.',
          ),
          const SizedBox(height: 20),
          AppTextField(label: 'Full name', controller: _nameController),
          const SizedBox(height: 14),
          AppTextField(label: 'Email address', controller: _emailController),
          const SizedBox(height: 14),
          AppTextField(
            label: 'Password',
            controller: _passwordController,
            obscureText: true,
          ),
          const SizedBox(height: 18),
          Text('Travel preferences', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: profileProvider.selectedTravelStyles
                .map((style) => BadgeChip(style))
                .toList(),
          ),
          const SizedBox(height: 28),
          ElevatedButton(
            onPressed: () async {
              final error = await context.read<AuthProvider>().signUp(
                    name: _nameController.text,
                    email: _emailController.text,
                    password: _passwordController.text,
                    preferences: profileProvider.selectedTravelStyles,
                  );
              if (!context.mounted) {
                return;
              }
              if (error != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(error)),
                );
                return;
              }
              context.go('/explore');
            },
            child: const Text('Join the Community'),
          ),
          const SizedBox(height: 12),
          const RouteLinkText(
            prefix: 'Already have an account?',
            linkLabel: 'Sign In',
            route: '/login',
          ),
        ],
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController(text: 'maya@likealocal.app');
  final _passwordController = TextEditingController(text: 'password123');

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      title: 'Sign In',
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppTextField(label: 'Email address', controller: _emailController),
          const SizedBox(height: 14),
          AppTextField(
            label: 'Password',
            controller: _passwordController,
            obscureText: true,
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => context.go('/forgot-password'),
              child: const Text('Forgot password?'),
            ),
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () async {
              final error = await context.read<AuthProvider>().signIn(
                    email: _emailController.text,
                    password: _passwordController.text,
                  );
              if (!context.mounted) {
                return;
              }
              if (error != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(error)),
                );
                return;
              }
              context.go('/explore');
            },
            child: const Text('Sign In'),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () {
              context.read<AuthProvider>().signInAsGuest();
              context.go('/explore');
            },
            child: const Text('Explore as Guest'),
          ),
          const SizedBox(height: 12),
          const RouteLinkText(
            prefix: 'Need an account?',
            linkLabel: 'Sign up',
            route: '/signup',
          ),
        ],
      ),
    );
  }
}

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController(text: 'maya@likealocal.app');
  bool _sent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      title: 'Forgot Password',
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppTextField(label: 'Email', controller: _emailController),
          const SizedBox(height: 18),
          ElevatedButton(
            onPressed: () => setState(() => _sent = true),
            child: const Text('Send Reset Link'),
          ),
          const SizedBox(height: 18),
          if (_sent)
            InlineInfoCard(
              title: 'Reset email sent',
              body: 'A reset link was sent to ${_emailController.text}.',
              icon: Icons.mark_email_read_outlined,
            ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => context.go('/login'),
              child: const Text('Back to login'),
            ),
          ),
        ],
      ),
    );
  }
}
