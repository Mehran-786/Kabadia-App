import 'package:flutter/material.dart';
import '../models/listing.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';

// Small AlertDialogs that ask for one thing and return it (or null if cancelled).

// Collector enters the real weight of every material.
Future<Map<String, double>?> askWeights(BuildContext context, List<ListingItem> items) {
  final controllers = {for (final i in items) i.material: TextEditingController()};
  final formKey = GlobalKey<FormState>();
  return showDialog<Map<String, double>>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Enter real weights'),
      content: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final i in items)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: TextFormField(
                    controller: controllers[i.material],
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: '${materialName(i.material)} (kg)',
                      helperText: 'Seller estimate: ${kg(i.estMinKg)} - ${kg(i.estMaxKg)}',
                    ),
                    validator: (v) {
                      final n = double.tryParse((v ?? '').trim());
                      if (n == null || n < 0) return 'Enter a valid weight';
                      if (n > 100000) return 'Weight is too large';
                      return null;
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        TextButton(
          onPressed: () {
            if (!formKey.currentState!.validate()) return;
            Navigator.pop(ctx, {for (final e in controllers.entries) e.key: double.parse(e.value.text.trim())});
          },
          child: const Text('Submit'),
        ),
      ],
    ),
  );
}

// Stars (1 to 5) and an optional comment.
Future<Map<String, dynamic>?> askRating(BuildContext context) {
  int stars = 5;
  final commentController = TextEditingController();
  return showDialog<Map<String, dynamic>>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setStateDialog) => AlertDialog(
        title: const Text('Rate the collector'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (i) {
                return IconButton(
                  onPressed: () => setStateDialog(() => stars = i + 1),
                  icon: Icon(i < stars ? Icons.star : Icons.star_border, color: AppColors.accent, size: 34),
                );
              }),
            ),
            TextField(
              controller: commentController,
              maxLength: 500,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Comment (optional)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, {'stars': stars, 'comment': commentController.text.trim()}),
            child: const Text('Send'),
          ),
        ],
      ),
    ),
  );
}

// Text of a dispute (at least 10 characters).
Future<String?> askDisputeReason(BuildContext context) {
  final controller = TextEditingController();
  final formKey = GlobalKey<FormState>();
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Raise a dispute'),
      content: Form(
        key: formKey,
        child: TextFormField(
          controller: controller,
          maxLines: 4,
          maxLength: 1000,
          decoration: const InputDecoration(labelText: 'What went wrong?'),
          validator: (v) => (v ?? '').trim().length < 10 ? 'Describe the problem in at least 10 characters' : null,
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        TextButton(
          onPressed: () {
            if (formKey.currentState!.validate()) Navigator.pop(ctx, controller.text.trim());
          },
          child: const Text('Send to admin'),
        ),
      ],
    ),
  );
}

// A number (for withdraw, top-up, rate ...). min/max are checked.
Future<double?> askAmount(BuildContext context, {required String title, required String label, double min = 1, double max = 10000000}) {
  final controller = TextEditingController();
  final formKey = GlobalKey<FormState>();
  return showDialog<double>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Form(
        key: formKey,
        child: TextFormField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: label),
          validator: (v) {
            final n = double.tryParse((v ?? '').trim());
            if (n == null) return 'Enter a number';
            if (n < min) return 'Must be at least $min';
            if (n > max) return 'Too large';
            return null;
          },
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        TextButton(
          onPressed: () {
            if (formKey.currentState!.validate()) Navigator.pop(ctx, double.parse(controller.text.trim()));
          },
          child: const Text('OK'),
        ),
      ],
    ),
  );
}
