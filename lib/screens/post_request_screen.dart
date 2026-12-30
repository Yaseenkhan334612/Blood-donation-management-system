import 'package:flutter/material.dart';

import '../models.dart';
import '../services.dart';
import '../theme.dart';
import '../widgets.dart';

class PostRequestScreen extends StatefulWidget {
  final AppUser me;
  const PostRequestScreen({super.key, required this.me});

  @override
  State<PostRequestScreen> createState() => _PostRequestScreenState();
}

class _PostRequestScreenState extends State<PostRequestScreen> {
  final _form = GlobalKey<FormState>();
  final _patient = TextEditingController();
  final _hospital = TextEditingController();
  late final TextEditingController _contact =
      TextEditingController(text: widget.me.phone);
  String? _group;
  int _bags = 1;
  String _neededBy = neededByOptions.first;
  late String _city = widget.me.city;
  bool _busy = false;

  @override
  void dispose() {
    _patient.dispose();
    _hospital.dispose();
    _contact.dispose();
    super.dispose();
  }

  String? _required(String? v) => (v == null || v.trim().isEmpty) ? 'Required' : null;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    if (_group == null) {
      snack(context, 'Please choose the blood group needed.');
      return;
    }
    setState(() => _busy = true);
    try {
      await Svc.postRequest(
        uid: widget.me.uid,
        patient: _patient.text.trim(),
        bloodGroup: _group!,
        bags: _bags,
        neededBy: _neededBy,
        hospital: _hospital.text.trim(),
        city: _city,
        contact: _contact.text.trim(),
      );
      if (mounted) {
        final messenger = ScaffoldMessenger.of(context);
        Navigator.of(context).pop();
        messenger.showSnackBar(SnackBar(
            content: Text('Request posted. Matching donors in $_city can see it now.')));
      }
    } catch (e) {
      if (mounted) snack(context, friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('New request')),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text('Tell donors what you need.',
                  style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800)),
              const SizedBox(height: 16),
              Form(
                key: _form,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _patient,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(labelText: 'Patient name'),
                      validator: _required,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _hospital,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(labelText: 'Hospital'),
                      validator: _required,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _contact,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(labelText: 'Contact number'),
                      validator: (v) =>
                          (v ?? '').replaceAll(RegExp(r'\D'), '').length >= 10
                              ? null
                              : 'Enter a valid number',
                    ),
                  ],
                ),
              ),
              const SectionTitle('Blood group needed'),
              BloodGroupPicker(value: _group, onChanged: (g) => setState(() => _group = g)),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: LabeledDropdown(
                      label: 'Bags needed',
                      value: '$_bags',
                      items: const ['1', '2', '3', '4', '5', '6'],
                      onChanged: (v) => setState(() => _bags = int.parse(v ?? '1')),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: LabeledDropdown(
                      label: 'Needed by',
                      value: _neededBy,
                      items: neededByOptions,
                      onChanged: (v) => setState(() => _neededBy = v ?? _neededBy),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              LabeledDropdown(
                label: 'City',
                value: _city,
                items: cities,
                onChanged: (v) => setState(() => _city = v ?? _city),
              ),
              const SizedBox(height: 22),
              BigButton('Post request', busy: _busy, onPressed: _submit),
              const SizedBox(height: 12),
              const Text('Matching donors in your city will see this request on their home screen.',
                  style: TextStyle(color: kMuted, fontSize: 12, height: 1.6)),
            ],
          ),
        ),
      );
}
