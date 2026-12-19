import '../models/misc_models.dart';
import 'supabase_service.dart';

class ChatService {
  static Future<List<ChatMessage>> messages(String listingId) async {
    final rows = await db.from('messages').select().eq('listing_id', listingId).order('id').limit(300);
    return rows.map((r) => ChatMessage.fromMap(r)).toList();
  }

  static Future<void> send(String listingId, String text) async {
    await db.rpc('send_message', params: {'p_listing': listingId, 'p_body': text});
  }

  static Future<void> markRead(String listingId) async {
    await db.rpc('mark_chat_read', params: {'p_listing': listingId});
  }
}
