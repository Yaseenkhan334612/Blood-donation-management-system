import 'package:flutter/material.dart';

import '../models.dart';
import '../services.dart';
import '../theme.dart';
import '../widgets.dart';
import 'donor_details_screen.dart';

class SearchScreen extends StatefulWidget {
  final AppUser me;
  const SearchScreen({super.key, required this.me});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late String _group = widget.me.bloodGroup;
  late String _city = widget.me.city;

  @override
  Widget build(BuildContext context) {
    final me = widget.me;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      children: [
        const Text('Find a donor',
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
        const SizedBox(height: 14),
        AppCard(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Expanded(
                child: LabeledDropdown(
                  label: 'Blood group',
                  value: _group,
                  items: bloodGroups,
                  onChanged: (v) => setState(() => _group = v ?? _group),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: LabeledDropdown(
                  label: 'City',
                  value: _city,
                  items: cities,
                  onChanged: (v) => setState(() => _city = v ?? _city),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        StreamBuilder<List<AppUser>>(
          stream: Svc.approvedDonors(),
          builder: (context, snap) {
            if (snap.hasError) return Empty(friendlyError(snap.error!));
            if (!snap.hasData) {
              return const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator(color: kRed)),
              );
            }
            final donors = snap.data!
                .where((d) =>
                    d.uid != me.uid && d.bloodGroup == _group && d.city == _city)
                .toList();
            donors.sort((a, b) {
              if (a.available != b.available) return a.available ? -1 : 1;
              return kmBetween(me.pos, a.pos).compareTo(kmBetween(me.pos, b.pos));
            });
            if (donors.isEmpty) {
              return const Empty('No donors found for this blood group and city.');
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${donors.length} donor${donors.length == 1 ? '' : 's'} found',
                    style: const TextStyle(color: kMuted, fontSize: 12)),
                const SizedBox(height: 10),
                ...donors.map((d) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: DonorTile(
                        donor: d,
                        km: d.city == me.city ? kmBetween(me.pos, d.pos) : null,
                        onTap: () => Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) => DonorDetailsScreen(donor: d, me: me))),
                      ),
                    )),
              ],
            );
          },
        ),
      ],
    );
  }
}
