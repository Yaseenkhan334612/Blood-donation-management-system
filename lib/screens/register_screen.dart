import 'package:flutter/material.dart';

import '../models.dart';
import '../services.dart';
import '../theme.dart';
import '../widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _father = TextEditingController();
  final _cnic = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  String? _group;
  String _city = 'Peshawar';
  String _area = peshawarAreas.keys.first;
  bool _busy = false;
  bool _hide = true;

  @override
  void dispose() {
    for (final c in [_name, _father, _cnic, _phone, _email, _pass]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _required(String? v) => (v == null || v.trim().isEmpty) ? 'Required' : null;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    if (_group == null) {
      snack(context, 'Please choose your blood group.');
      return;
    }
    setState(() => _busy = true);
    try {
      await Svc.register(
        email: _email.text,
        password: _pass.text,
        data: {
          'name': _name.text.trim(),
          'fatherName': _father.text.trim(),
          'cnic': _cnic.text.replaceAll(RegExp(r'\D'), ''),
          'phone': _phone.text.trim(),
          'city': _city,
          'area': _city == 'Peshawar' ? _area : otherArea,
          'bloodGroup': _group,
        },
      );
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    } catch (e) {
      if (mounted) snack(context, friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Create account')),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text('Join as a donor.\nAsk for blood any time.',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, height: 1.3)),
              const SizedBox(height: 6),
              const Text(
                'One account works for both. The admin will check your profile before it goes live.',
                style: TextStyle(color: kMuted, height: 1.5),
              ),
              const SizedBox(height: 18),
              Form(
                key: _form,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _name,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(labelText: 'Full name'),
                      validator: _required,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _father,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(labelText: "Father's name"),
                      validator: _required,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _cnic,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                          labelText: 'CNIC (13 digits)', hintText: '1730112345675'),
                      validator: (v) =>
                          RegExp(r'^\d{13}$').hasMatch((v ?? '').replaceAll('-', '').trim())
                              ? null
                              : 'Enter the 13 digits of your CNIC',
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                          labelText: 'Contact number', hintText: '03112345678'),
                      validator: (v) =>
                          (v ?? '').replaceAll(RegExp(r'\D'), '').length >= 10
                              ? null
                              : 'Enter a valid number',
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(labelText: 'Email'),
                      validator: (v) =>
                          (v == null || !v.contains('@')) ? 'Enter a valid email' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _pass,
                      obscureText: _hide,
                      decoration: InputDecoration(
                        labelText: 'Password (min 6 characters)',
                        suffixIcon: IconButton(
                          icon: Icon(_hide ? Icons.visibility : Icons.visibility_off),
                          onPressed: () => setState(() => _hide = !_hide),
                        ),
                      ),
                      validator: (v) =>
                          (v ?? '').length >= 6 ? null : 'At least 6 characters',
                    ),
                    const SizedBox(height: 14),
                    LabeledDropdown(
                      label: 'City',
                      value: _city,
                      items: cities,
                      onChanged: (v) => setState(() => _city = v ?? _city),
                    ),
                    if (_city == 'Peshawar') ...[
                      const SizedBox(height: 12),
                      LabeledDropdown(
                        label: 'Area',
                        value: _area,
                        items: peshawarAreas.keys.toList(),
                        onChanged: (v) => setState(() => _area = v ?? _area),
                      ),
                    ],
                  ],
                ),
              ),
              const SectionTitle('Your blood group'),
              BloodGroupPicker(value: _group, onChanged: (g) => setState(() => _group = g)),
              const SizedBox(height: 24),
              BigButton('Create account', busy: _busy, onPressed: _submit),
            ],
          ),
        ),
      );
}
