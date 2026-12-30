import 'package:flutter/material.dart';

import '../models.dart';
import '../services.dart';
import '../theme.dart';
import '../widgets.dart';
import 'post_request_screen.dart';
import 'requests_screen.dart';

class HomeScreen extends StatelessWidget {
  final AppUser me;
  final void Function(int) goTo;
  const HomeScreen({super.key, required this.me, required this.goTo});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [const Logo(), Avatar(me.name)],
        ),
        const SizedBox(height: 18),
        Text('Hello, ${me.firstName}',
            style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        const Text('Save a life today, or find a donor.',
            style: TextStyle(color: kMuted)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: kMaroon,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Your blood group',
                          style: TextStyle(
                              color: Color(0xFFE9C3C9), fontSize: 12)),
                      Text(me.bloodGroup,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 36,
                              fontWeight: FontWeight.w800)),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(me.available ? 'Available to donate' : 'Resting',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 12)),
                      Switch(
                        value: me.available,
                        activeThumbColor: kGreen,
                        onChanged: (v) => Svc.setAvailable(me.uid, v),
                      ),
                    ],
                  ),
                ],
              ),
              Text('${me.donations} donations so far',
                  style:
                      const TextStyle(color: Color(0xFFE9C3C9), fontSize: 12)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        BigButton('Request blood', icon: Icons.add, onPressed: () {
          Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => PostRequestScreen(me: me)));
        }),
        const SizedBox(height: 10),
        BigButton('Find donors',
            icon: Icons.search, outlined: true, onPressed: () => goTo(1)),
        const SectionTitle('Requests that match you'),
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
                .where((r) =>
                    r.isOpen &&
                    r.bloodGroup == me.bloodGroup &&
                    r.city == me.city &&
                    r.requesterUid != me.uid)
                .toList();
            if (list.isEmpty) {
              return const Empty(
                  'No open requests for your blood group right now.',
                  icon: Icons.favorite_border);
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
