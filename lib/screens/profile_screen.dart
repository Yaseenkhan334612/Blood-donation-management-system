import 'package:flutter/material.dart';

import '../models.dart';
import '../services.dart';
import '../theme.dart';
import '../widgets.dart';

class ProfileScreen extends StatelessWidget {
  final AppUser me;
  const ProfileScreen({super.key, required this.me});

  Future<void> _donated(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('I donated blood today'),
        content: const Text(
            'This adds one donation to your count and marks you as resting. A donor should wait about 3 months before donating again.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Confirm')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await Svc.markDonatedToday(me);
    } catch (e) {
      if (context.mounted) snack(context, friendlyError(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final next = me.nextDonationDate;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      children: [
        Column(
          children: [
            Avatar(me.name, size: 78),
            const SizedBox(height: 12),
            Text(me.name,
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('Blood group ${me.bloodGroup}',
                style: const TextStyle(color: kMuted)),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(child: StatBox(me.bloodGroup, 'Group')),
            const SizedBox(width: 10),
            Expanded(child: StatBox('${me.donations}', 'Donations')),
            const SizedBox(width: 10),
            Expanded(child: StatBox(me.available ? 'Yes' : 'No', 'Available')),
          ],
        ),
        const SizedBox(height: 16),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            activeThumbColor: kGreen,
            title: const Text('Available to donate',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            subtitle: Text(
              next != null && next.isAfter(DateTime.now())
                  ? 'Next donation possible after ${fmtDate(next)}'
                  : 'Others can see you in search and on the map',
              style: const TextStyle(fontSize: 11.5),
            ),
            value: me.available,
            onChanged: (v) => Svc.setAvailable(me.uid, v),
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            children: [
              InfoRow("Father's name", me.fatherName),
              InfoRow('CNIC', maskCnic(me.cnic)),
              InfoRow('Contact', me.phone),
              InfoRow('Email', me.email),
              InfoRow('Address', me.address),
            ],
          ),
        ),
        const SizedBox(height: 16),
        BigButton('I donated blood today',
            icon: Icons.favorite, onPressed: () => _donated(context)),
        const SizedBox(height: 10),
        BigButton('Log out', outlined: true, onPressed: Svc.logout),
      ],
    );
  }
}
