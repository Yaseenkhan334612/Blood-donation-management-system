import 'package:flutter/material.dart';

import '../models.dart';
import '../services.dart';
import '../theme.dart';
import '../widgets.dart';
import 'post_request_screen.dart';

class RequestCard extends StatelessWidget {
  final BloodRequest request;
  final AppUser me;
  const RequestCard({super.key, required this.request, required this.me});

  @override
  Widget build(BuildContext context) {
    final r = request;
    final mine = r.requesterUid == me.uid;
    return AppCard(
      child: Column(
        children: [
          Row(
            children: [
              BloodBadge(r.bloodGroup),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.patient,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                    const SizedBox(height: 2),
                    Text('${r.hospital} · ${r.city}',
                        style: const TextStyle(color: kMuted, fontSize: 11.5)),
                  ],
                ),
              ),
              r.isOpen ? Tag.red(r.neededBy) : const Tag('Closed'),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text('${r.bags} bag${r.bags == 1 ? '' : 's'} needed',
                  style: const TextStyle(fontSize: 12, color: kMuted)),
              const Spacer(),
              if (r.isOpen && mine)
                TextButton(
                  onPressed: () => Svc.closeRequest(r.id),
                  child: const Text('Mark fulfilled'),
                ),
              if (r.isOpen && !mine)
                TextButton.icon(
                  onPressed: () => openLink(context, telUri(r.contact)),
                  icon: const Icon(Icons.call, size: 16),
                  label: const Text('Call'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class RequestsScreen extends StatefulWidget {
  final AppUser me;
  const RequestsScreen({super.key, required this.me});

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  bool _mineOnly = false;

  @override
  Widget build(BuildContext context) {
    final me = widget.me;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Blood requests',
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
            IconButton.filled(
              style: IconButton.styleFrom(backgroundColor: kRed),
              onPressed: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => PostRequestScreen(me: me))),
              icon: const Icon(Icons.add),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            FilterChipTab('All open',
                on: !_mineOnly, onTap: () => setState(() => _mineOnly = false)),
            const SizedBox(width: 8),
            FilterChipTab('My requests',
                on: _mineOnly, onTap: () => setState(() => _mineOnly = true)),
          ],
        ),
        const SizedBox(height: 14),
        StreamBuilder<List<BloodRequest>>(
          stream: Svc.requests(),
          builder: (context, snap) {
            if (snap.hasError) return Empty(friendlyError(snap.error!));
            if (!snap.hasData) {
              return const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator(color: kRed)),
              );
            }
            final list = snap.data!
                .where((r) => _mineOnly ? r.requesterUid == me.uid : r.isOpen)
                .toList();
            if (list.isEmpty) {
              return Empty(_mineOnly
                  ? 'You have not posted any request yet.'
                  : 'No open requests right now.');
            }
            return Column(
              children: list
                  .map((r) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: RequestCard(request: r, me: me),
                      ))
                  .toList(),
            );
          },
        ),
      ],
    );
  }
}
