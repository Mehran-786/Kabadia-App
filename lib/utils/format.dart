// Small helpers to show money, weights, dates and readable names.

const List<String> materialKeys = [
  'paper', 'books', 'cardboard', 'plastic', 'iron', 'aluminium', 'copper', 'ewaste',
];

const Map<String, String> materialNames = {
  'paper': 'Paper', 'books': 'Books', 'cardboard': 'Cardboard', 'plastic': 'Plastic',
  'iron': 'Iron', 'aluminium': 'Aluminium', 'copper': 'Copper', 'ewaste': 'E-waste',
};

const Map<String, String> statusNames = {
  'open': 'Open for bids', 'accepted': 'Bid accepted', 'on_the_way': 'Collector on the way',
  'arrived': 'Collector arrived', 'weighed': 'Weighed, needs approval', 'disputed': 'In dispute',
  'completed': 'Completed', 'cancelled': 'Cancelled', 'expired': 'Expired',
  'pending': 'Pending', 'approved': 'Approved', 'rejected': 'Rejected', 'resolved': 'Resolved',
  'requested': 'Requested', 'paid': 'Paid',
};

const Map<String, String> payoutMethodNames = {
  'easypaisa': 'Easypaisa', 'jazzcash': 'JazzCash', 'bank': 'Bank account',
};

const Map<String, String> roleNames = {
  'household': 'Household', 'business': 'Business', 'collector': 'Collector', 'admin': 'Admin',
};

const List<String> weekdayNames = [
  'Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday',
];

const List<String> photoAngles = ['top', 'bottom', 'left', 'right', 'gate', 'collage', 'other'];

String materialName(String key) => materialNames[key] ?? key;
String statusName(String key) => statusNames[key] ?? key;

String money(num? value) {
  final n = (value ?? 0).toDouble();
  final sign = n < 0 ? '-' : '';
  final a = n.abs();
  final text = a == a.roundToDouble() ? a.toStringAsFixed(0) : a.toStringAsFixed(2);
  final parts = text.split('.');
  final digits = parts[0];
  final buffer = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    final fromEnd = digits.length - i;
    buffer.write(digits[i]);
    if (fromEnd > 1 && fromEnd % 3 == 1) buffer.write(',');
  }
  final decimals = parts.length > 1 ? '.${parts[1]}' : '';
  return '${sign}Rs $buffer$decimals';
}

String kg(num? value) {
  final n = (value ?? 0).toDouble();
  return '${n == n.roundToDouble() ? n.toStringAsFixed(0) : n.toStringAsFixed(2)} kg';
}

const List<String> _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String formatDate(DateTime? d) {
  if (d == null) return '';
  final t = d.toLocal();
  final hour12 = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final minute = t.minute.toString().padLeft(2, '0');
  final ampm = t.hour >= 12 ? 'PM' : 'AM';
  return '${t.day} ${_months[t.month - 1]} ${t.year}, $hour12:$minute $ampm';
}

// "2h 15m left" / "Closed"
String timeLeft(DateTime closesAt) {
  final diff = closesAt.difference(DateTime.now());
  if (diff.isNegative) return 'Closed';
  if (diff.inHours >= 1) return '${diff.inHours}h ${diff.inMinutes % 60}m left';
  return '${diff.inMinutes}m left';
}

double toDouble(dynamic v) => v == null ? 0 : (v as num).toDouble();
DateTime? toDate(dynamic v) => v == null ? null : DateTime.parse(v as String);
