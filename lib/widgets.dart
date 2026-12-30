import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'models.dart';
import 'theme.dart';

void snack(BuildContext c, String m) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));

Future<void> openLink(BuildContext c, Uri uri) async {
  try {
    final ok = await launchUrl(uri);
    if (!ok && c.mounted) snack(c, 'Could not open this on your phone.');
  } catch (_) {
    if (c.mounted) snack(c, 'Could not open this on your phone.');
  }
}

Uri telUri(String phone) => Uri(scheme: 'tel', path: phone);
Uri mailUri(String email) => Uri(scheme: 'mailto', path: email);

class Logo extends StatelessWidget {
  final Color color;
  final Color textColor;
  const Logo({super.key, this.color = kRed, this.textColor = kInk});

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.water_drop, color: color, size: 26),
          const SizedBox(width: 6),
          Text('Blood ',
              style: TextStyle(
                  fontSize: 19, fontWeight: FontWeight.w800, color: textColor)),
          Text('Donor',
              style: TextStyle(
                  fontSize: 19, fontWeight: FontWeight.w800, color: color)),
        ],
      );
}

class BloodBadge extends StatelessWidget {
  final String group;
  final double size;
  const BloodBadge(this.group, {super.key, this.size = 46});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: kRed,
          borderRadius: BorderRadius.circular(size * 0.3),
        ),
        child: Text(group,
            style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: size * 0.33)),
      );
}

class Avatar extends StatelessWidget {
  final String name;
  final double size;
  const Avatar(this.name, {super.key, this.size = 42});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: kSoft,
          borderRadius: BorderRadius.circular(size * 0.33),
        ),
        child: Text(initials(name),
            style: TextStyle(
                color: kRed,
                fontWeight: FontWeight.w800,
                fontSize: size * 0.33)),
      );
}

class AppCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(13),
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(18);
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: const BorderSide(color: kLine),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class Tag extends StatelessWidget {
  final String text;
  final Color bg;
  final Color fg;
  const Tag(this.text,
      {super.key,
      this.bg = const Color(0xFFFFF0D4),
      this.fg = const Color(0xFF80570F)});
  const Tag.green(this.text, {super.key})
      : bg = const Color(0xFFDFF4E9),
        fg = const Color(0xFF1F6D4A);
  const Tag.red(this.text, {super.key})
      : bg = kSoft,
        fg = kRed;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration:
            BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
        child: Text(text,
            style: TextStyle(
                color: fg, fontSize: 11, fontWeight: FontWeight.w700)),
      );
}

class BigButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final bool outlined;
  final bool busy;
  final IconData? icon;
  const BigButton(
    this.label, {
    super.key,
    this.onPressed,
    this.color = kRed,
    this.outlined = false,
    this.busy = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 50,
        width: double.infinity,
        child: ElevatedButton(
          onPressed: busy ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: outlined ? Colors.white : color,
            foregroundColor: outlined ? kInk : Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: outlined ? const BorderSide(color: kLine) : BorderSide.none,
            ),
          ),
          child: busy
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 18),
                      const SizedBox(width: 8)
                    ],
                    Text(label,
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                  ],
                ),
        ),
      );
}

class StatBox extends StatelessWidget {
  final String value;
  final String label;
  const StatBox(this.value, this.label, {super.key});

  @override
  Widget build(BuildContext context) => AppCard(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        child: Column(
          children: [
            Text(value,
                style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.w800, color: kRed)),
            const SizedBox(height: 2),
            Text(label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11, color: kMuted)),
          ],
        ),
      );
}

class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 22, bottom: 12),
        child: Text(text,
            style: const TextStyle(
                fontSize: 15, fontWeight: FontWeight.w700, color: kInk)),
      );
}

class Empty extends StatelessWidget {
  final String message;
  final IconData icon;
  const Empty(this.message, {super.key, this.icon = Icons.search_off});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
        child: Column(
          children: [
            Icon(icon, size: 40, color: kMuted),
            const SizedBox(height: 10),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: kMuted)),
          ],
        ),
      );
}

class InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const InfoRow(this.label, this.value, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 110,
              child: Text(label,
                  style: const TextStyle(color: kMuted, fontSize: 12.5)),
            ),
            Expanded(
              child: Text(value,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 13.5)),
            ),
          ],
        ),
      );
}

class BloodGroupPicker extends StatelessWidget {
  final String? value;
  final ValueChanged<String> onChanged;
  const BloodGroupPicker(
      {super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: bloodGroups.map((g) {
          final on = g == value;
          return GestureDetector(
            onTap: () => onChanged(g),
            child: Container(
              width: 64,
              padding: const EdgeInsets.symmetric(vertical: 11),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: on ? kRed : Colors.white,
                border: Border.all(color: on ? kRed : kLine),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(g,
                  style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: on ? Colors.white : kInk)),
            ),
          );
        }).toList(),
      );
}

/// Simple dropdown with a label above it.
class LabeledDropdown extends StatelessWidget {
  final String label;
  final String? value;
  final List<String> items;
  final ValueChanged<String?> onChanged;
  const LabeledDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  color: kMuted, fontSize: 12, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            initialValue: value,
            isExpanded: true,
            items: items
                .map((i) => DropdownMenuItem(value: i, child: Text(i)))
                .toList(),
            onChanged: onChanged,
          ),
        ],
      );
}

class FilterChipTab extends StatelessWidget {
  final String label;
  final bool on;
  final VoidCallback onTap;
  const FilterChipTab(this.label,
      {super.key, required this.on, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          decoration: BoxDecoration(
            color: on ? kMaroon : Colors.white,
            border: Border.all(color: on ? kMaroon : kLine),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(label,
              style: TextStyle(
                  color: on ? Colors.white : kMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600)),
        ),
      );
}

/// One donor row used in search, map and admin lists.
class DonorTile extends StatelessWidget {
  final AppUser donor;
  final double? km;
  final VoidCallback? onTap;
  const DonorTile({super.key, required this.donor, this.km, this.onTap});

  @override
  Widget build(BuildContext context) => AppCard(
        onTap: onTap,
        child: Row(
          children: [
            BloodBadge(donor.bloodGroup),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(donor.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 13.5)),
                  const SizedBox(height: 2),
                  Text(
                    km == null
                        ? donor.address
                        : '${donor.address} · ${kmText(km!)}',
                    style: const TextStyle(color: kMuted, fontSize: 11.5),
                  ),
                ],
              ),
            ),
            donor.available
                ? const Tag.green('Available')
                : const Tag('Resting'),
          ],
        ),
      );
}
