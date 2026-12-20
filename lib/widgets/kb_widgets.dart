import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';

// ---- snack bars and dialogs ----

void showSnack(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context).hideCurrentSnackBar();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: error ? AppColors.red : AppColors.green700,
      behavior: SnackBarBehavior.floating,
    ),
  );
}

Future<bool> confirmDialog(BuildContext context, String title, String message, {String yes = 'Yes'}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('No')),
        TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(yes)),
      ],
    ),
  );
  return result ?? false;
}

// ---- status chip (colours follow the website chips) ----

class StatusChip extends StatelessWidget {
  final String status;
  final String? label; // use when the status word would read wrongly (a dispute that is "open")
  const StatusChip(this.status, {super.key, this.label});

  @override
  Widget build(BuildContext context) {
    Color bg = AppColors.green100;
    Color fg = AppColors.green700;
    switch (status) {
      case 'open':
      case 'approved':
      case 'completed':
      case 'resolved':
      case 'paid':
        break;
      case 'accepted':
      case 'on_the_way':
      case 'arrived':
        bg = AppColors.blue100;
        fg = AppColors.blue;
        break;
      case 'weighed':
      case 'pending':
      case 'requested':
        bg = AppColors.yellow100;
        fg = AppColors.yellow700;
        break;
      case 'disputed':
      case 'rejected':
      case 'cancelled':
        bg = AppColors.red100;
        fg = AppColors.red;
        break;
      case 'expired':
        bg = AppColors.border;
        fg = AppColors.muted;
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(label ?? statusName(status), style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }
}

// ---- material picture (from the website images) ----

class MaterialAvatar extends StatelessWidget {
  final String material;
  final double size;
  const MaterialAvatar(this.material, {super.key, this.size = 44});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.asset(
        'assets/images/mat-$material.webp',
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (c, e, s) => Container(
          width: size,
          height: size,
          color: AppColors.green100,
          child: const Icon(Icons.recycling, color: AppColors.green700),
        ),
      ),
    );
  }
}

// ---- small building blocks ----

class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 6),
      child: Text(text, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.green900)),
    );
  }
}

class InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const InfoRow(this.label, this.value, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 110, child: Text(label, style: const TextStyle(color: AppColors.muted))),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}

class StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const StatCard({super.key, required this.label, required this.value, required this.icon, this.color = AppColors.green700});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.green900)),
            Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

// Button that shows a small spinner while busy (prevents double taps).
class BusyButton extends StatelessWidget {
  final String text;
  final bool busy;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color? color;
  const BusyButton({super.key, required this.text, required this.busy, required this.onPressed, this.icon, this.color});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: color == null ? null : ElevatedButton.styleFrom(backgroundColor: color),
      onPressed: busy ? null : onPressed,
      child: busy
          ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
                Text(text),
              ],
            ),
    );
  }
}

class StarRow extends StatelessWidget {
  final double value;
  const StarRow(this.value, {super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final filled = i < value.round();
        return Icon(filled ? Icons.star : Icons.star_border, size: 16, color: AppColors.accent);
      }),
    );
  }
}
