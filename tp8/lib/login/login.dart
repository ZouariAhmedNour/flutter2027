import 'package:material_ui/material_ui.dart';

import '../home/home.dart';
import '../services/auth_service.dart';
import 'login_widgets.dart';
import 'signup.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, this.auth = const AuthService()});

  final AuthService auth;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _message(String texte) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(texte)));
  }

  Future<void> _onLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    if (email.isEmpty || password.isEmpty) {
      _message('Please enter your email and password');
      return;
    }
    try {
      final utilisateur = await widget.auth.signIn(email, password);
      if (!mounted) return;
      _message('Welcome back, $utilisateur');
      Navigator.pushReplacement(
        context,
        MaterialPageRoute<void>(builder: (context) => Home(auth: widget.auth)),
      );
    } catch (e) {
      if (!mounted) return;
      _message('Login failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Container(
          constraints: BoxConstraints(
            minHeight: MediaQuery.sizeOf(context).height,
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Column(
                children: [
                  Text(
                    'Welcome Back !!',
                    style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
                  ),
                  Text('Enter your credential to login!!'),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LoginField(
                    controller: _emailController,
                    hint: 'Email',
                    icon: Icons.email,
                  ),
                  const SizedBox(height: 10),
                  LoginField(
                    controller: _passwordController,
                    hint: 'Password',
                    icon: Icons.password,
                    obscure: true,
                  ),
                  const SizedBox(height: 10),
                  LoginButton(label: 'Login', onPressed: _onLogin),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Don't have an account ?"),
                  TextButton(
                    onPressed: () => Navigator.pushReplacement(
                      context,
                      MaterialPageRoute<void>(
                        builder: (context) => SignUpPage(auth: widget.auth),
                      ),
                    ),
                    child: const Text(
                      'Sign Up',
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
