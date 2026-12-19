import 'package:flutter/material.dart';
import '../../models/app_user.dart';
import '../../models/listing.dart';
import '../../services/listing_service.dart';
import '../../services/schedule_service.dart';
import '../../services/wallet_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/kb_widgets.dart';
import '../../widgets/listing_card.dart';
import '../../widgets/state_views.dart';
import '../common/listing_detail_screen.dart';

class _DashData {
  final Map<String, dynamic> stats;
  final double balance;
  final List<Listing> recent;
  final int created; // listings created today from weekly schedules
  _DashData(this.stats, this.balance, this.recent, this.created);
}

// Seller home tab: numbers, shortcuts and the latest listings.
class SellerDashboardTab extends StatefulWidget {
  final AppUser user;
  final void Function(int tab) goToTab;
  final VoidCallback onCheckApproval; // reload the profile (to see an approval)
  const SellerDashboardTab({super.key, required this.user, required this.goToTab, required this.onCheckApproval});

  @override
  State<SellerDashboardTab> createState() => _SellerDashboardTabState();
}

class _SellerDashboardTabState extends State<SellerDashboardTab> {
  late Future<_DashData> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_DashData> _load() async {
    int created = 0;
    // Business accounts: create today's listings from the weekly schedules.
    if (widget.user.role == 'business' && widget.user.isApproved) {
      try {
        created = await ScheduleService.runDue();
      } catch (_) {
        // schedules are optional, ignore errors here
      }
    }
    final stats = await WalletService.sellerStats();
    final balance = await WalletService.balance();
    final listings = await ListingService.sellerListings();
    return _DashData(stats, balance, listings.take(3).toList(), created);
  }

  void _reload() => setState(() => _future = _load());

  @override
  Widget build(BuildContext context) {
    return FutureView<_DashData>(
      future: _future,
      onRetry: _reload,
      builder: (context, d) {
        return RefreshIndicator(
          onRefresh: () async => _reload(),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('Hello, ${widget.user.fullName.split(' ').first}!',
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.green900)),
              if (!widget.user.isApproved)
                Container(
                  margin: const EdgeInsets.only(top: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: AppColors.yellow100, borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text('Your account is waiting for admin approval. You can list scrap once it is approved.',
                            style: TextStyle(color: AppColors.yellow700)),
                      ),
                      TextButton(onPressed: widget.onCheckApproval, child: const Text('Check again')),
                    ],
                  ),
                ),
              if (d.created > 0)
                Container(
                  margin: const EdgeInsets.only(top: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: AppColors.blue100, borderRadius: BorderRadius.circular(12)),
                  child: Text('${d.created} listing(s) were created today from your weekly schedules.',
                      style: const TextStyle(color: AppColors.blue)),
                ),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 1.45,
                crossAxisSpacing: 8,
                mainAxisSpacing: 0,
                children: [
                  StatCard(label: 'Wallet balance', value: money(d.balance), icon: Icons.account_balance_wallet_outlined),
                  StatCard(label: 'Total earned', value: money(d.stats['total_amount'] as num), icon: Icons.payments_outlined),
                  StatCard(label: 'Kg sold', value: kg(d.stats['total_kg'] as num), icon: Icons.scale, color: AppColors.blue),
                  StatCard(
                      label: 'Open listings',
                      value: '${d.stats['open_listings']}',
                      icon: Icons.recycling,
                      color: AppColors.accent600),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => widget.goToTab(2),
                      icon: const Icon(Icons.add),
                      label: const Text('New listing'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => widget.goToTab(3),
                      icon: const Icon(Icons.account_balance_wallet_outlined),
                      label: const Text('Wallet'),
                    ),
                  ),
                ],
              ),
              const SectionTitle('Sold by material'),
              if ((d.stats['by_material'] as List).isEmpty)
                const Text('Nothing sold yet.', style: TextStyle(color: AppColors.muted))
              else
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        for (final m in d.stats['by_material'] as List)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                MaterialAvatar(m['material'] as String, size: 32),
                                const SizedBox(width: 10),
                                Expanded(child: Text(materialName(m['material'] as String))),
                                Text('${kg(m['kg'] as num)}  |  ${money(m['amount'] as num)}',
                                    style: const TextStyle(fontWeight: FontWeight.w700)),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              const SectionTitle('Latest listings'),
              if (d.recent.isEmpty)
                const Text('You have not listed any scrap yet.', style: TextStyle(color: AppColors.muted))
              else
                for (final l in d.recent)
                  ListingCard(
                    listing: l,
                    extra: l.status == 'open' ? '${l.bidCount} bid${l.bidCount == 1 ? '' : 's'}' : null,
                    onTap: () async {
                      await Navigator.push(context, MaterialPageRoute(builder: (_) => ListingDetailScreen(listingId: l.id)));
                      _reload();
                    },
                  ),
            ],
          ),
        );
      },
    );
  }
}
