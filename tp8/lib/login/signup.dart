import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../home/home.dart';
import '../services/auth_service.dart';
import 'login.dart';
import 'login_widgets.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key, this.auth = const AuthService()});

  final AuthService auth;

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPwdController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPwdController.dispose();
    super.dispose();
  }

  void _message(String texte) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(texte)));
  }

  /// Lance l'inscription, puis remplace la page par l'accueil.
  Future<void> _signUp(Future<String?> Function() inscription) async {
    try {
      final email = await inscription();
      if (!mounted) return;
      _message('Sign-up successful! Welcome, $email');
      Navigator.pushReplacement(
        context,
        MaterialPageRoute<void>(builder: (context) => Home(auth: widget.auth)),
      );
    } catch (e) {
      if (!mounted) return;
      _message('Sign-up failed: $e');
    }
  }

  void _onSignUp() {
    // trim() retire les espaces au début et à la fin.
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPwdController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _message('Please enter your email and password');
      return;
    }
    if (password != confirmPassword) {
      _message('Passwords do not match');
      return;
    }
    _signUp(() => widget.auth.signUp(email, password));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Container(
          constraints: BoxConstraints(
            minHeight: MediaQuery.sizeOf(context).height - 50,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Column(
                children: [
                  SizedBox(height: 40),
                  Text(
                    'Sign Up',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 30),
                  ),
                  SizedBox(height: 8),
                  Text('Create an account'),
                  SizedBox(height: 16),
                ],
              ),
              Column(
                children: [
                  LoginField(
                    controller: _emailController,
                    hint: 'Email',
                    icon: Icons.email,
                  ),
                  const SizedBox(height: 20),
                  LoginField(
                    controller: _passwordController,
                    hint: 'Password',
                    icon: Icons.password,
                    obscure: true,
                  ),
                  const SizedBox(height: 20),
                  LoginField(
                    controller: _confirmPwdController,
                    hint: 'Confirm Password',
                    icon: Icons.password,
                    obscure: true,
                  ),
                  const SizedBox(height: 16),
                ],
              ),
              LoginButton(label: 'Sign Up', onPressed: _onSignUp),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(child: Text('OR')),
              ),
              OutlinedButton.icon(
                onPressed: () => _signUp(widget.auth.signInWithGoogle),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.purple,
                  side: const BorderSide(color: Colors.purple),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: const StadiumBorder(),
                ),
                icon: const FaIcon(FontAwesomeIcons.google, size: 18),
                label: const Text('Sign Up with Google'),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Already have an account ?'),
                  TextButton(
                    onPressed: () => Navigator.pushReplacement(
                      context,
                      MaterialPageRoute<void>(
                        builder: (context) => LoginPage(auth: widget.auth),
                      ),
                    ),
                    child: const Text(
                      'Sign In',
                      style: TextStyle(color: Colors.purple),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
