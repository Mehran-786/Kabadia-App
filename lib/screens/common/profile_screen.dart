import 'package:flutter/material.dart';
import '../../models/app_user.dart';
import '../../services/auth_service.dart';
import '../../services/supabase_service.dart';
import '../../utils/format.dart';
import '../../widgets/kb_widgets.dart';
import '../../widgets/state_views.dart';

// View and edit my profile, change password.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _businessNameController = TextEditingController();
  final _businessTypeController = TextEditingController();
  final _passwordController = TextEditingController();
  AppUser? _user;
  String? _error;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _businessNameController.dispose();
    _businessTypeController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final u = await AuthService.currentProfile();
      if (u != null) {
        _nameController.text = u.fullName;
        _phoneController.text = u.phone;
        _businessNameController.text = u.businessName ?? '';
        _businessTypeController.text = u.businessType ?? '';
      }
      setState(() => _user = u);
    } catch (e) {
      _error = errorText(e);
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await AuthService.updateProfile(
        fullName: _nameController.text,
        phone: _phoneController.text,
        businessName: _user!.role == 'business' ? _businessNameController.text : null,
        businessType: _user!.role == 'business' ? _businessTypeController.text : null,
      );
      if (mounted) showSnack(context, 'Profile saved');
    } catch (e) {
      if (mounted) showSnack(context, errorText(e), error: true);
    }
    if (mounted) setState(() => _saving = false);
  }

  Future<void> _changePassword() async {
    final text = _passwordController.text;
    if (text.length < 8) {
      showSnack(context, 'New password must be at least 8 characters', error: true);
      return;
    }
    try {
      await AuthService.changePassword(text);
      _passwordController.clear();
      if (mounted) showSnack(context, 'Password changed');
    } catch (e) {
      if (mounted) showSnack(context, errorText(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;
    return Scaffold(
      appBar: AppBar(title: const Text('My profile')),
      body: _loading
          ? const LoadingView()
          : _error != null
              ? ErrorView(message: _error!, onRetry: _load)
              : user == null
                  ? const EmptyView(text: 'Profile not found.')
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Card(
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  children: [
                                    InfoRow('Email', user.email),
                                    InfoRow('Role', roleNames[user.role] ?? user.role),
                                    Row(children: [
                                      const SizedBox(width: 110, child: Text('Account')),
                                      StatusChip(user.verificationStatus),
                                    ]),
                                  ],
                                ),
                              ),
                            ),
                            const SectionTitle('Edit details'),
                            TextFormField(
                              controller: _nameController,
                              decoration: const InputDecoration(labelText: 'Full name'),
                              validator: (v) => (v ?? '').trim().length < 2 ? 'Enter your name' : null,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(labelText: 'Phone'),
                              validator: (v) {
                                final t = (v ?? '').trim();
                                if (t.isEmpty) return null;
                                return RegExp(r'^[0-9+\- ]{7,20}$').hasMatch(t) ? null : 'Enter a valid phone number';
                              },
                            ),
                            if (user.role == 'business') ...[
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _businessNameController,
                                decoration: const InputDecoration(labelText: 'Business name'),
                                validator: (v) => (v ?? '').trim().length < 2 ? 'Enter the business name' : null,
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _businessTypeController,
                                decoration: const InputDecoration(labelText: 'Business type'),
                              ),
                            ],
                            const SizedBox(height: 16),
                            BusyButton(text: 'Save changes', busy: _saving, onPressed: _save),
                            const SectionTitle('Change password'),
                            TextField(
                              controller: _passwordController,
                              obscureText: true,
                              decoration: const InputDecoration(labelText: 'New password'),
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton(onPressed: _changePassword, child: const Text('Change password')),
                          ],
                        ),
                      ),
                    ),
    );
  }
}
