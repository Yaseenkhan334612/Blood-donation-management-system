import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

import '../models.dart';
import '../services.dart';
import '../theme.dart';
import '../widgets.dart';
import 'donor_details_screen.dart';

class MapScreen extends StatefulWidget {
  final AppUser me;
  const MapScreen({super.key, required this.me});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late String _group = widget.me.bloodGroup;

  @override
  Widget build(BuildContext context) {
    final me = widget.me;
    return StreamBuilder<List<AppUser>>(
      stream: Svc.approvedDonors(),
      builder: (context, snap) {
        if (snap.hasError) return Empty(friendlyError(snap.error!));
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator(color: kRed));
        }
        final donors = snap.data!
            .where((d) =>
                d.uid != me.uid &&
                d.available &&
                d.bloodGroup == _group &&
                d.city == me.city)
            .toList()
          ..sort((a, b) =>
              kmBetween(me.pos, a.pos).compareTo(kmBetween(me.pos, b.pos)));

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Map',
                      style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
                  Tag.green('${donors.length} available'),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: SizedBox(
                  height: 260,
                  child: FlutterMap(
                    options: MapOptions(initialCenter: me.pos, initialZoom: 12),
                    children: [
                      TileLayer(
                        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.uetpeshawar.blood_donation_management',
                      ),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: me.pos,
                            width: 26,
                            height: 26,
                            child: Container(
                              decoration: BoxDecoration(
                                color: kMaroon,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 3),
                              ),
                            ),
                          ),
                          ...donors.map((d) => Marker(
                                point: d.mapPos,
                                width: 38,
                                height: 38,
                                child: GestureDetector(
                                  onTap: () => Navigator.of(context).push(
                                      MaterialPageRoute(
                                          builder: (_) =>
                                              DonorDetailsScreen(donor: d, me: me))),
                                  child: BloodBadge(d.bloodGroup, size: 38),
                                ),
                              )),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 4),
              const Text('Pins show the donor\'s area, not an exact address. Dark dot = you.',
                  style: TextStyle(color: kMuted, fontSize: 10.5)),
              const SizedBox(height: 10),
              SizedBox(
                height: 36,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: bloodGroups
                      .map((g) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChipTab(g,
                                on: g == _group,
                                onTap: () => setState(() => _group = g)),
                          ))
                      .toList(),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: donors.isEmpty
                    ? const Empty('No available donors of this group in your city.')
                    : ListView(
                        padding: const EdgeInsets.only(bottom: 16),
                        children: donors
                            .map((d) => Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: DonorTile(
                                    donor: d,
                                    km: kmBetween(me.pos, d.pos),
                                    onTap: () => Navigator.of(context).push(
                                        MaterialPageRoute(
                                            builder: (_) =>
                                                DonorDetailsScreen(donor: d, me: me))),
                                  ),
                                ))
                            .toList(),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
