import 'package:flutter/material.dart';
import '../../models/listing.dart';
import '../../models/wallet.dart';
import '../../services/dispute_service.dart';
import '../../services/supabase_service.dart';
import '../../services/wallet_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/kb_widgets.dart';
import '../../widgets/state_views.dart';
import 'listing_detail_screen.dart';

// Everything loaded for this screen at once.
class _WalletData {
  final double balance;
  final List<LedgerEntry> ledger;
  final List<Listing> awaiting;
  _WalletData(this.balance, this.ledger, this.awaiting);
}

// Wallet for sellers and collectors: balance, withdraw, ledger.
// Sellers also see weighed listings that wait for "approve payment".
class WalletScreen extends StatefulWidget {
  final bool isSeller;
  const WalletScreen({super.key, required this.isSeller});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  late Future<_WalletData> _future;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_WalletData> _load() async {
    final balance = await WalletService.balance();
    final ledger = await WalletService.ledger();
    final awaiting = widget.isSeller ? await WalletService.awaitingApproval() : <Listing>[];
    return _WalletData(balance, ledger, awaiting);
  }

  void _reload() => setState(() => _future = _load());

  Future<void> _withdraw() async {
    final amount = await askAmount(context, title: 'Withdraw', label: 'Amount (Rs)');
    if (amount == null) return;
    try {
      await WalletService.withdraw(amount);
      if (mounted) showSnack(context, 'Withdrawal recorded');
      _reload();
    } catch (e) {
      if (mounted) showSnack(context, errorText(e), error: true);
    }
  }

  Future<void> _approve(Listing l) async {
    final ok = await confirmDialog(
      context,
      'Approve payment',
      'Release ${money(l.totalAmount)} to your wallet? The collector will be charged this amount.',
      yes: 'Approve',
    );
    if (!ok) return;
    setState(() => _busy = true);
    try {
      await WalletService.approve(l.id);
      if (mounted) showSnack(context, 'Payment released');
      _reload();
    } catch (e) {
      if (mounted) showSnack(context, errorText(e), error: true);
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _dispute(Listing l) async {
    final reason = await askDisputeReason(context);
    if (reason == null) return;
    try {
      await DisputeService.raise(l.id, reason);
      if (mounted) showSnack(context, 'Dispute sent to admin');
      _reload();
    } catch (e) {
      if (mounted) showSnack(context, errorText(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureView<_WalletData>(
      future: _future,
      onRetry: _reload,
      builder: (context, data) {
        return RefreshIndicator(
          onRefresh: () async => _reload(),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: AppColors.green900, borderRadius: BorderRadius.circular(22)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Wallet balance', style: TextStyle(color: Colors.white70)),
                    const SizedBox(height: 4),
                    Text(money(data.balance),
                        style: const TextStyle(color: AppColors.lime, fontSize: 32, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white54)),
                      onPressed: _withdraw,
                      icon: const Icon(Icons.arrow_downward),
                      label: const Text('Withdraw'),
                    ),
                    if (!widget.isSeller)
                      const Padding(
                        padding: EdgeInsets.only(top: 10),
                        child: Text(
                          'Keep enough balance: when a seller approves a pickup, the amount is taken from your wallet.',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ),
                  ],
                ),
              ),
              if (widget.isSeller && data.awaiting.isNotEmpty) ...[
                const SectionTitle('Waiting for your approval'),
                for (final l in data.awaiting)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.place.isEmpty ? 'Weighed listing' : l.place, style: const TextStyle(fontWeight: FontWeight.w800)),
                          const SizedBox(height: 6),
                          for (final i in l.items)
                            Text('${materialName(i.material)}: ${kg(i.finalWeightKg)} x ${money(i.acceptedRate)} = '
                                '${money((i.finalWeightKg ?? 0) * (i.acceptedRate ?? 0))}'),
                          const Divider(),
                          Text('Total ${money(l.totalAmount)}',
                              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppColors.green700)),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: BusyButton(text: 'Approve payment', busy: _busy, onPressed: () => _approve(l)),
                              ),
                              const SizedBox(width: 8),
                              OutlinedButton(onPressed: () => _dispute(l), child: const Text('Dispute')),
                            ],
                          ),
                          TextButton(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => ListingDetailScreen(listingId: l.id)),
                            ),
                            child: const Text('Open listing'),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
              const SectionTitle('Ledger'),
              if (data.ledger.isEmpty)
                const Padding(padding: EdgeInsets.all(20), child: EmptyView(text: 'No money movements yet.'))
              else
                for (final e in data.ledger)
                  Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: e.amount >= 0 ? AppColors.green100 : AppColors.red100,
                        child: Icon(e.amount >= 0 ? Icons.arrow_downward : Icons.arrow_upward,
                            color: e.amount >= 0 ? AppColors.green700 : AppColors.red),
                      ),
                      title: Text(e.kindText, style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text('${e.note}${e.note.isEmpty ? '' : '\n'}${formatDate(e.createdAt)}'),
                      isThreeLine: e.note.isNotEmpty,
                      trailing: Text(
                        '${e.amount >= 0 ? '+' : ''}${money(e.amount)}',
                        style: TextStyle(
                            fontWeight: FontWeight.w800, color: e.amount >= 0 ? AppColors.green700 : AppColors.red),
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
