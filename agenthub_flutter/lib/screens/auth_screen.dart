import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/user.dart';
import '../services/auth_manager.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  bool _isSignUp = false;
  UserType _userType = UserType.both;

  @override
  void initState() {
    super.initState();
    void refresh() => setState(() {});
    _email.addListener(refresh);
    _password.addListener(refresh);
    _name.addListener(refresh);
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final auth = context.read<AuthManager>();
    try {
      if (_isSignUp) {
        if (_name.text.trim().isEmpty) {
          _showError('Please enter your name');
          return;
        }
        await auth.signUp(
          email: _email.text.trim(),
          password: _password.text,
          name: _name.text.trim(),
          userType: _userType,
        );
      } else {
        await auth.signIn(_email.text.trim(), _password.text);
      }
    } catch (e) {
      if (mounted) _showError(e.toString());
    }
  }

  void _showError(String msg) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Error'),
        content: Text(msg),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthManager>();

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.blue.withOpacity(0.65),
              Colors.purple.withOpacity(0.65),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              children: [
                const SizedBox(height: 40),
                const Icon(Icons.groups, size: 60, color: Colors.white),
                const SizedBox(height: 8),
                Text(
                  'AgentHub',
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Text(
                  'Connect AI agents with clients',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withOpacity(0.95),
                      ),
                ),
                const SizedBox(height: 40),
                if (_isSignUp) ...[
                  TextField(
                    controller: _name,
                    decoration: _fieldDecoration('Full Name'),
                    style: const TextStyle(color: Colors.black87),
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<UserType>(
                    segments: const [
                      ButtonSegment(value: UserType.developer, label: Text('Developer')),
                      ButtonSegment(value: UserType.client, label: Text('Client')),
                      ButtonSegment(value: UserType.both, label: Text('Both')),
                    ],
                    selected: {_userType},
                    onSelectionChanged: (s) => setState(() => _userType = s.first),
                  ),
                  const SizedBox(height: 12),
                ],
                TextField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  decoration: _fieldDecoration('Email'),
                  style: const TextStyle(color: Colors.black87),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _password,
                  obscureText: true,
                  decoration: _fieldDecoration('Password'),
                  style: const TextStyle(color: Colors.black87),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.blue.shade700,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: auth.isLoading ||
                            _email.text.trim().isEmpty ||
                            _password.text.isEmpty
                        ? null
                        : _submit,
                    child: auth.isLoading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(_isSignUp ? 'Sign Up' : 'Sign In'),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() => _isSignUp = !_isSignUp),
                  child: Text(
                    _isSignUp ? 'Already have an account? Sign In' : 'Don\'t have an account? Sign Up',
                    style: TextStyle(color: Colors.white.withOpacity(0.95)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white.withOpacity(0.92),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
    );
  }
}
