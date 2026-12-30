import 'package:flutter/material.dart';

import '../models.dart';
import '../services.dart';
import '../theme.dart';
import '../widgets.dart';

class DonorDetailsScreen extends StatelessWidget {
  final AppUser donor;
  final AppUser me;
  const DonorDetailsScreen({super.key, required this.donor, required this.me});

  Future<void> _report(BuildContext context) async {
    const reasons = ['Number does not work', 'Fake profile', 'Wrong information', 'Other'];
    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Why are you reporting this profile?'),
        children: reasons
            .map((r) => SimpleDialogOption(
                  onPressed: () => Navigator.of(ctx).pop(r),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Text(r),
                  ),
                ))
            .toList(),
      ),
    );
    if (reason == null) return;
    try {
      await Svc.reportUser(reported: donor, reportedBy: me.uid, reason: reason);
      if (context.mounted) snack(context, 'Thank you. The admin will check this profile.');
    } catch (e) {
      if (context.mounted) snack(context, friendlyError(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final km = donor.city == me.city ? kmBetween(me.pos, donor.pos) : null;
    return Scaffold(
      appBar: AppBar(title: const Text('Donor details')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Column(
              children: [
                Avatar(donor.name, size: 78),
                const SizedBox(height: 12),
                Text(donor.name,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(
                  'Blood group ${donor.bloodGroup} · ${donor.available ? 'Available now' : 'Resting'}',
                  style: const TextStyle(color: kMuted),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(child: StatBox(donor.bloodGroup, 'Group')),
                const SizedBox(width: 10),
                Expanded(child: StatBox('${donor.donations}', 'Donations')),
                const SizedBox(width: 10),
                Expanded(child: StatBox(km == null ? '-' : km.toStringAsFixed(1), 'km away')),
              ],
            ),
            const SizedBox(height: 16),
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  InfoRow("Father's name", donor.fatherName),
                  InfoRow('CNIC', maskCnic(donor.cnic)),
                  InfoRow('Contact', donor.phone),
                  InfoRow('Email', donor.email),
                  InfoRow('Address', donor.address),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: BigButton('Call donor',
                      icon: Icons.call,
                      onPressed: () => openLink(context, telUri(donor.phone))),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: BigButton('Email donor',
                      icon: Icons.email_outlined,
                      color: kGreen,
                      onPressed: () => openLink(context, mailUri(donor.email))),
                ),
              ],
            ),
            const SizedBox(height: 10),
            BigButton('Report this profile',
                outlined: true, onPressed: () => _report(context)),
          ],
        ),
      ),
    );
  }
}
