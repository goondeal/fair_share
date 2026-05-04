import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fair_share/src/features/auth/presentation/auth_controller.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _isSignUp = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final controller = ref.read(authControllerProvider.notifier);

    ref.listen<AsyncValue<void>>(authControllerProvider, (previous, next) {
      next.whenOrNull(
        error: (error, _) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(error.toString())),
          );
        },
      );
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sign in'),
      ),
      body: SafeArea(
        child: FocusTraversalGroup(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Semantics(
                label: 'Email address field',
                child: TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Semantics(
                label: 'Password field',
                child: TextField(
                  controller: _passwordController,
                  obscureText: true,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Semantics(
                label: 'Phone number field',
                child: TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Phone (+countrycode...)',
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Semantics(
                button: true,
                label: _isSignUp ? 'Create account' : 'Sign in with email',
                child: FilledButton(
                  onPressed: authState.isLoading
                      ? null
                      : () async {
                          if (_isSignUp) {
                            await controller.signUpWithEmail(
                              _emailController.text.trim(),
                              _passwordController.text,
                            );
                            return;
                          }
                          await controller.signInWithEmail(
                            _emailController.text.trim(),
                            _passwordController.text,
                          );
                        },
                  child: Text(_isSignUp ? 'Create account' : 'Sign in with email'),
                ),
              ),
              const SizedBox(height: 8),
              Semantics(
                button: true,
                label: 'Sign in with phone',
                child: OutlinedButton(
                  onPressed: authState.isLoading
                      ? null
                      : () => controller.signInWithPhone(
                            _phoneController.text.trim(),
                          ),
                  child: const Text('Send phone verification'),
                ),
              ),
              const SizedBox(height: 8),
              Semantics(
                button: true,
                label: 'Sign in with Google',
                child: OutlinedButton(
                  onPressed:
                      authState.isLoading ? null : controller.signInWithGoogle,
                  child: const Text('Sign in with Google'),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: authState.isLoading
                    ? null
                    : () => setState(() {
                          _isSignUp = !_isSignUp;
                        }),
                child: Text(
                  _isSignUp
                      ? 'Already have an account? Sign in'
                      : 'No account? Create one',
                ),
              ),
              if (authState.isLoading)
                const Padding(
                  padding: EdgeInsets.only(top: 16),
                  child: Center(child: CircularProgressIndicator()),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
