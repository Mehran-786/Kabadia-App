import '../utils/format.dart';

// A row of the wallet ledger. Balance = sum of all rows.
class LedgerEntry {
  final int id;
  final double amount;
  final String kind; // topup | withdraw | payout | sale
  final String note;
  final DateTime? createdAt;
  LedgerEntry({required this.id, required this.amount, required this.kind, required this.note, this.createdAt});

  factory LedgerEntry.fromMap(Map<String, dynamic> m) => LedgerEntry(
        id: m['id'] as int,
        amount: toDouble(m['amount']),
        kind: m['kind'] as String,
        note: (m['note'] ?? '') as String,
        createdAt: toDate(m['created_at']),
      );

  String get kindText {
    switch (kind) {
      case 'topup':
        return 'Top-up';
      case 'withdraw':
        return 'Withdrawal';
      case 'payout':
        return 'Paid for pickup';
      case 'sale':
        return 'Scrap sale';
    }
    return kind;
  }
}

class Payment {
  final String id;
  final String listingId;
  final String sellerId;
  final String collectorId;
  final double amount;
  final DateTime? createdAt;
  final String place;
  int? rating;
  String otherName;

  Payment({
    required this.id,
    required this.listingId,
    required this.sellerId,
    required this.collectorId,
    required this.amount,
    this.createdAt,
    this.place = '',
    this.rating,
    this.otherName = '',
  });

  factory Payment.fromMap(Map<String, dynamic> m) {
    final l = m['listings'];
    String place = '';
    if (l is Map) {
      place = [l['area'], l['city']].where((s) => s != null && s.toString().isNotEmpty).join(', ');
    }
    return Payment(
      id: m['id'] as String,
      listingId: m['listing_id'] as String,
      sellerId: m['seller_id'] as String,
      collectorId: m['collector_id'] as String,
      amount: toDouble(m['amount']),
      createdAt: toDate(m['created_at']),
      place: place,
    );
  }
}
