import 'package:flutter/material.dart';

import '../models.dart';
import '../services.dart';
import '../theme.dart';
import '../widgets.dart';

class AdminShell extends StatefulWidget {
  final AppUser me;
  const AdminShell({super.key, required this.me});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _i = 0;

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      const _Overview(),
      const _Users(),
      const _Reports(),
      const _AllRequests(),
    ];
    return Scaffold(
      body: SafeArea(child: IndexedStack(index: _i, children: pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _i,
        onDestinationSelected: (i) => setState(() => _i = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Overview'),
          NavigationDestination(icon: Icon(Icons.people_outline), label: 'Users'),
          NavigationDestination(icon: Icon(Icons.flag_outlined), label: 'Reports'),
          NavigationDestination(icon: Icon(Icons.list_alt), label: 'Requests'),
        ],
      ),
    );
  }
}

Widget _loading() => const Padding(
      padding: EdgeInsets.all(30),
      child: Center(child: CircularProgressIndicator(color: kRed)),
    );

/// A user row with Approve / Reject buttons.
class _PendingCard extends StatelessWidget {
  final AppUser user;
  const _PendingCard(this.user);

  @override
  Widget build(BuildContext context) => AppCard(
        child: Column(
          children: [
            Row(
              children: [
                BloodBadge(user.bloodGroup, size: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.name,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                      const SizedBox(height: 2),
                      Text('Father: ${user.fatherName} · CNIC ${maskCnic(user.cnic)}',
                          style: const TextStyle(color: kMuted, fontSize: 11)),
                      Text('${user.phone} · ${user.address}',
                          style: const TextStyle(color: kMuted, fontSize: 11)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: kGreen, foregroundColor: Colors.white),
                    onPressed: () => Svc.setStatus(user.uid, 'approved'),
                    child: const Text('Approve'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Svc.setStatus(user.uid, 'rejected'),
                    child: const Text('Reject'),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
}

class _Overview extends StatelessWidget {
  const _Overview();

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Logo(),
              IconButton(
                tooltip: 'Log out',
                onPressed: Svc.logout,
                icon: const Icon(Icons.logout, color: kRed),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text("Today's overview",
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
          const SizedBox(height: 14),
          StreamBuilder<List<AppUser>>(
            stream: Svc.allUsers(),
            builder: (context, users) => StreamBuilder<List<BloodRequest>>(
              stream: Svc.requests(),
              builder: (context, reqs) => StreamBuilder<List<Report>>(
                stream: Svc.reports(),
                builder: (context, reps) {
                  if (!users.hasData || !reqs.hasData || !reps.hasData) return _loading();
                  final pending = users.data!.where((u) => u.status == 'pending').toList();
                  final donors = users.data!.where((u) => u.status == 'approved').length;
                  final open = reqs.data!.where((r) => r.isOpen).length;
                  final newReports = reps.data!.where((r) => r.isNew).length;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 1.9,
                        children: [
                          StatBox('$donors', 'Registered donors'),
                          StatBox('$open', 'Open requests'),
                          StatBox('${pending.length}', 'Waiting for approval'),
                          StatBox('$newReports', 'Reported profiles'),
                        ],
                      ),
                      const SectionTitle('Waiting for approval'),
                      if (pending.isEmpty)
                        const Empty('No profiles are waiting.', icon: Icons.check_circle_outline)
                      else
                        ...pending.map((u) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _PendingCard(u),
                            )),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      );
}

class _Users extends StatefulWidget {
  const _Users();

  @override
  State<_Users> createState() => _UsersState();
}

class _UsersState extends State<_Users> {
  String _filter = 'approved';

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        children: [
          const Text('Users', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final f in const ['approved', 'pending', 'rejected', 'removed'])
                FilterChipTab(f[0].toUpperCase() + f.substring(1),
                    on: _filter == f, onTap: () => setState(() => _filter = f)),
            ],
          ),
          const SizedBox(height: 14),
          StreamBuilder<List<AppUser>>(
            stream: Svc.allUsers(),
            builder: (context, snap) {
              if (snap.hasError) return Empty(friendlyError(snap.error!));
              if (!snap.hasData) return _loading();
              final list = snap.data!.where((u) => u.status == _filter).toList();
              if (list.isEmpty) return const Empty('No users here.');
              return Column(
                children: list.map((u) {
                  if (u.status == 'pending') {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _PendingCard(u),
                    );
                  }
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: AppCard(
                      child: Row(
                        children: [
                          BloodBadge(u.bloodGroup, size: 40),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(u.name,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700, fontSize: 13.5)),
                                Text('${u.phone} · ${u.address}',
                                    style: const TextStyle(color: kMuted, fontSize: 11)),
                              ],
                            ),
                          ),
                          PopupMenuButton<String>(
                            onSelected: (v) => Svc.setStatus(u.uid, v),
                            itemBuilder: (_) => [
                              if (u.status != 'approved')
                                const PopupMenuItem(value: 'approved', child: Text('Approve')),
                              if (u.status == 'approved')
                                const PopupMenuItem(value: 'removed', child: Text('Remove user')),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      );
}

class _Reports extends StatefulWidget {
  const _Reports();

  @override
  State<_Reports> createState() => _ReportsState();
}

class _ReportsState extends State<_Reports> {
  bool _showNew = true;

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        children: [
          const Text('Reports',
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Row(
            children: [
              FilterChipTab('New', on: _showNew, onTap: () => setState(() => _showNew = true)),
              const SizedBox(width: 8),
              FilterChipTab('Resolved',
                  on: !_showNew, onTap: () => setState(() => _showNew = false)),
            ],
          ),
          const SizedBox(height: 14),
          StreamBuilder<List<Report>>(
            stream: Svc.reports(),
            builder: (context, snap) {
              if (snap.hasError) return Empty(friendlyError(snap.error!));
              if (!snap.hasData) return _loading();
              final list = snap.data!.where((r) => r.isNew == _showNew).toList();
              if (list.isEmpty) return const Empty('No reports here.', icon: Icons.flag_outlined);
              return Column(
                children: list
                    .map((r) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: AppCard(
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    BloodBadge(r.reportedGroup, size: 40),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(r.reportedName,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w700, fontSize: 13.5)),
                                          Text('Reason: ${r.reason}',
                                              style: const TextStyle(
                                                  color: kMuted, fontSize: 11.5)),
                                        ],
                                      ),
                                    ),
                                    r.isNew ? const Tag.red('New') : const Tag.green('Resolved'),
                                  ],
                                ),
                                if (r.isNew) ...[
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                              backgroundColor: kRed,
                                              foregroundColor: Colors.white),
                                          onPressed: () => Svc.removeUserFromReport(r),
                                          child: const Text('Remove user'),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: OutlinedButton(
                                          onPressed: () => Svc.dismissReport(r.id),
                                          child: const Text('Dismiss'),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ))
                    .toList(),
              );
            },
          ),
        ],
      );
}

class _AllRequests extends StatelessWidget {
  const _AllRequests();

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        children: [
          const Text('Requests',
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
          const SizedBox(height: 14),
          StreamBuilder<List<BloodRequest>>(
            stream: Svc.requests(),
            builder: (context, snap) {
              if (snap.hasError) return Empty(friendlyError(snap.error!));
              if (!snap.hasData) return _loading();
              if (snap.data!.isEmpty) return const Empty('No requests yet.');
              return Column(
                children: snap.data!
                    .map((r) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: AppCard(
                            child: Row(
                              children: [
                                BloodBadge(r.bloodGroup, size: 40),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(r.patient,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w700, fontSize: 13.5)),
                                      Text(
                                          '${r.hospital} · ${r.city} · ${r.bags} bag${r.bags == 1 ? '' : 's'}',
                                          style: const TextStyle(color: kMuted, fontSize: 11)),
                                    ],
                                  ),
                                ),
                                r.isOpen ? Tag.red(r.neededBy) : const Tag('Closed'),
                                IconButton(
                                  tooltip: 'Delete request',
                                  onPressed: () => Svc.deleteRequest(r.id),
                                  icon: const Icon(Icons.delete_outline, color: kMuted),
                                ),
                              ],
                            ),
                          ),
                        ))
                    .toList(),
              );
            },
          ),
        ],
      );
}
