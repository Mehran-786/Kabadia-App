import '../models/listing.dart';
import '../models/wallet.dart';
import 'supabase_service.dart';

// Wallet, payments, and rating a pickup. Money moves only through RPC functions.
class WalletService {
  static Future<double> balance() async {
    final b = await db.rpc('my_balance');
    return (b as num).toDouble();
  }

  static Future<List<LedgerEntry>> ledger() async {
    final rows = await db.from('wallet_ledger').select().eq('user_id', myId).order('id', ascending: false).limit(100);
    return rows.map((r) => LedgerEntry.fromMap(r)).toList();
  }

  static Future<void> withdraw(double amount) async {
    await db.rpc('withdraw_money', params: {'p_amount': amount});
  }

  // Past payments of the logged-in user (as seller or as collector), with ratings.
  static Future<List<Payment>> payments() async {
    final rows = await db
        .from('payments')
        .select('*, listings(area, city)')
        .or('seller_id.eq.$myId,collector_id.eq.$myId')
        .order('created_at', ascending: false);
    final list = rows.map((r) => Payment.fromMap(r)).toList();
    final names = await namesOf(list.map((p) => p.sellerId == myId ? p.collectorId : p.sellerId).toList());
    final ratings = await db.from('ratings').select('listing_id, rating').inFilter('listing_id', list.map((p) => p.listingId).toList());
    for (final p in list) {
      p.otherName = names[p.sellerId == myId ? p.collectorId : p.sellerId] ?? '';
      for (final r in ratings) {
        if (r['listing_id'] == p.listingId) p.rating = r['rating'] as int;
      }
    }
    return list;
  }

  // Seller: weighed listings that wait for "approve payment".
  static Future<List<Listing>> awaitingApproval() async {
    final rows = await db
        .from('listings')
        .select('*, listing_items(*), listing_photos(*)')
        .eq('seller_id', myId)
        .eq('status', 'weighed')
        .order('updated_at', ascending: false);
    return rows.map((r) => Listing.fromMap(r)).toList();
  }

  static Future<void> approve(String listingId) async {
    await db.rpc('approve_payout', params: {'p_listing': listingId});
  }

  static Future<void> rate(String listingId, int stars, String comment) async {
    await db.rpc('rate_pickup', params: {'p_listing': listingId, 'p_rating': stars, 'p_comment': comment});
  }

  // Collector: ratings received.
  static Future<List<Map<String, dynamic>>> ratingsReceived() async {
    final rows = await db.from('ratings').select().eq('collector_id', myId).order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  // Seller dashboard numbers (see seller_stats() in schema.sql).
  static Future<Map<String, dynamic>> sellerStats() async {
    final r = await db.rpc('seller_stats');
    return Map<String, dynamic>.from(r as Map);
  }
}
