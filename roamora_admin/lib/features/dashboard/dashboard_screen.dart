import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/admin_ui.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});
  Stream<int> count(String collection, {String? field, dynamic equals}) =>
      FirebaseFirestore.instance
          .collection(collection)
          .snapshots()
          .map(
            (s) => field == null
                ? s.size
                : s.docs.where((d) => d.data()[field] == equals).length,
          );

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(28),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const PageHeader(
          title: 'Operations overview',
          subtitle:
              'Live platform health, trust, marketplace and community activity.',
        ),
        const SizedBox(height: 24),
        LayoutBuilder(
          builder: (context, c) {
            final cols = c.maxWidth > 1050
                ? 4
                : c.maxWidth > 600
                ? 2
                : 1;
            final width = (c.maxWidth - (cols - 1) * 14) / cols;
            return Wrap(
              spacing: 14,
              runSpacing: 14,
              children: [
                _metric(
                  width,
                  'Total users',
                  'users',
                  Icons.people_alt_outlined,
                ),
                _metric(
                  width,
                  'Pending verification',
                  'users',
                  Icons.verified_user_outlined,
                  field: 'verificationStatus',
                  equals: 'pending',
                ),
                _metric(
                  width,
                  'Experiences',
                  'experiences',
                  Icons.explore_outlined,
                ),
                _metric(
                  width,
                  'Bookings',
                  'bookings',
                  Icons.confirmation_number_outlined,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 22),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 2, child: _recent()),
            if (MediaQuery.sizeOf(context).width > 850) ...[
              const SizedBox(width: 16),
              Expanded(child: _health()),
            ],
          ],
        ),
      ],
    ),
  );

  Widget _metric(
    double width,
    String label,
    String col,
    IconData icon, {
    String? field,
    dynamic equals,
  }) => SizedBox(
    width: width,
    child: StreamBuilder<int>(
      stream: count(col, field: field, equals: equals),
      builder: (c, s) => MetricCard(
        label: label,
        value: s.hasData ? '${s.data}' : '—',
        icon: icon,
        caption: 'Live from Firestore',
      ),
    ),
  );

  Widget _recent() => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recent verification queue',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
        ),
        const SizedBox(height: 16),
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .where('verificationStatus', isEqualTo: 'pending')
              .limit(6)
              .snapshots(),
          builder: (c, s) {
            if (!s.hasData)
              return const SizedBox(height: 180, child: LoadingView());
            if (s.data!.docs.isEmpty)
              return const SizedBox(
                height: 180,
                child: EmptyState(
                  icon: Icons.verified_outlined,
                  title: 'Queue is clear',
                  subtitle: 'No pending identity reviews right now.',
                ),
              );
            return Column(
              children: s.data!.docs.map((d) {
                final x = d.data();
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: AppColors.softOrange,
                    child: Text(
                      (x['displayName'] ?? 'U')
                          .toString()
                          .substring(0, 1)
                          .toUpperCase(),
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  title: Text(
                    (x['displayName'] ?? x['email'] ?? 'User').toString(),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text(
                    '${x['role'] ?? 'user'} · ${x['city'] ?? 'Unknown city'}',
                  ),
                  trailing: const StatusPill('Pending'),
                );
              }).toList(),
            );
          },
        ),
      ],
    ),
  );

  Widget _health() => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppColors.border),
    ),
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Platform controls',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
        ),
        SizedBox(height: 18),
        _Health(
          icon: Icons.verified_user_outlined,
          title: 'Identity verification',
          value: 'Admin reviewed',
        ),
        _Health(
          icon: Icons.storage_rounded,
          title: 'Data source',
          value: 'Cloud Firestore',
        ),
        _Health(
          icon: Icons.security_rounded,
          title: 'Admin access',
          value: 'Role protected',
        ),
        _Health(
          icon: Icons.bolt_rounded,
          title: 'Updates',
          value: 'Real-time streams',
        ),
      ],
    ),
  );
}

class _Health extends StatelessWidget {
  const _Health({required this.icon, required this.title, required this.value});
  final IconData icon;
  final String title, value;
  @override
  Widget build(BuildContext c) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 11),
    child: Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        Text(
          value,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
      ],
    ),
  );
}
