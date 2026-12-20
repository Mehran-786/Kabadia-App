import 'package:flutter/material.dart';
import '../../services/admin_service.dart';
import '../../services/listing_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/kb_widgets.dart';
import '../../widgets/state_views.dart';
import 'wallet_requests_screen.dart';

// Admin hub: the main numbers and shortcuts to the other tabs.
class AdminDashboardTab extends StatefulWidget {
  final void Function(int tab) goToTab;
  const AdminDashboardTab({super.key, required this.goToTab});

  @override
  State<AdminDashboardTab> createState() => _AdminDashboardTabState();
}

class _AdminDashboardTabState extends State<AdminDashboardTab> {
  late Future<Map<String, dynamic>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<Map<String, dynamic>> _load() async {
    await ListingService.expireOld();
    final stats = await AdminService.stats();
    stats['pending_wallet'] = await AdminService.pendingWalletRequests();
    return stats;
  }

  void _reload() => setState(() => _future = _load());

  @override
  Widget build(BuildContext context) {
    return FutureView<Map<String, dynamic>>(
      future: _future,
      onRetry: _reload,
      builder: (context, s) {
        final roles = Map<String, dynamic>.from(s['users_by_role'] as Map);
        final statuses = Map<String, dynamic>.from(s['listings_by_status'] as Map);
        return RefreshIndicator(
          onRefresh: () async => _reload(),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 1.45,
                crossAxisSpacing: 8,
                children: [
                  StatCard(label: 'Completed sales', value: '${s['completed_count']}', icon: Icons.check_circle_outline),
                  StatCard(label: 'Sales value', value: money(s['completed_value'] as num), icon: Icons.payments_outlined),
                  StatCard(
                      label: 'Waiting for approval',
                      value: '${s['pending_verifications']}',
                      icon: Icons.verified_user_outlined,
                      color: AppColors.accent600),
                  StatCard(label: 'Open disputes', value: '${s['open_disputes']}', icon: Icons.report_problem_outlined, color: AppColors.red),
                  StatCard(
                      label: 'Wallet requests',
                      value: '${s['pending_wallet']}',
                      icon: Icons.account_balance_wallet_outlined,
                      color: AppColors.accent600),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(onPressed: () => widget.goToTab(1), child: const Text('Approve users')),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(onPressed: () => widget.goToTab(3), child: const Text('Disputes')),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () async {
                  await Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletRequestsScreen()));
                  _reload();
                },
                icon: const Icon(Icons.account_balance_wallet_outlined),
                label: const Text('Top-ups and withdrawals'),
              ),
              const SectionTitle('Users'),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      for (final role in ['household', 'business', 'collector', 'admin'])
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [Text(roleNames[role]!), Text('${roles[role] ?? 0}', style: const TextStyle(fontWeight: FontWeight.w800))],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SectionTitle('Listings by status'),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: statuses.isEmpty
                      ? const Text('No listings yet.')
                      : Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final e in statuses.entries)
                              Chip(label: Text('${statusName(e.key)}: ${e.value}'), backgroundColor: AppColors.green50),
                          ],
                        ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
