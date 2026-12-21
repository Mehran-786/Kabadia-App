import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// Simple maths CAPTCHA ("7 + 4 = ?") for the login and sign-up forms.
// It is a normal form field: the form's validate() fails until the sum is right.
// Use a GlobalKey<MathCaptchaState> to call refresh() (new sum) after a failed attempt.
class MathCaptcha extends StatefulWidget {
  const MathCaptcha({super.key});

  @override
  State<MathCaptcha> createState() => MathCaptchaState();
}

class MathCaptchaState extends State<MathCaptcha> {
  final _random = Random();
  final _answerController = TextEditingController();
  late int _a;
  late int _b;
  late String _op;

  // the right answer of the sum on screen (also used by the tests)
  int get expected => _op == '+' ? _a + _b : (_op == '-' ? _a - _b : _a * _b);

  @override
  void initState() {
    super.initState();
    _newSum();
  }

  @override
  void dispose() {
    _answerController.dispose();
    super.dispose();
  }

  void _newSum() {
    final kind = _random.nextInt(3);
    if (kind == 0) {
      _op = '+';
      _a = 2 + _random.nextInt(18);
      _b = 2 + _random.nextInt(18);
    } else if (kind == 1) {
      _op = '-';
      _a = 10 + _random.nextInt(20);
      _b = 1 + _random.nextInt(9); // never below zero
    } else {
      _op = '×';
      _a = 2 + _random.nextInt(8);
      _b = 2 + _random.nextInt(8);
    }
  }

  // New sum and an empty answer box (after a wrong answer or a failed login).
  void refresh() {
    if (!mounted) return;
    setState(() {
      _newSum();
      _answerController.clear();
    });
  }

  String? _validate(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Solve the sum to continue';
    if (int.tryParse(text) != expected) {
      // show the error now, then give a fresh sum so answers cannot be guessed one by one
      WidgetsBinding.instance.addPostFrameCallback((_) => refresh());
      return 'Wrong answer, try the new sum';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 6, 10),
          decoration: BoxDecoration(gradient: AppColors.limeGradient, borderRadius: BorderRadius.circular(18)),
          child: Row(
            children: [
              const Icon(Icons.verified_user_outlined, color: AppColors.green900, size: 20),
              const SizedBox(width: 8),
              const Expanded(
                child: Text("I'm not a robot",
                    style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.green900, fontSize: 13)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: AppColors.ink, borderRadius: BorderRadius.circular(12)),
                child: Text('$_a $_op $_b = ?',
                    style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
              ),
              IconButton(
                tooltip: 'New sum',
                onPressed: refresh,
                icon: const Icon(Icons.refresh_rounded, color: AppColors.green900),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: _answerController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Answer', prefixIcon: Icon(Icons.calculate_outlined)),
          validator: _validate,
        ),
      ],
    );
  }
}
