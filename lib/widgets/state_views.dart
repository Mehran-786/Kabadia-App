import 'dart:async';
import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import '../theme/app_theme.dart';

// The three states every list screen needs: loading, error, empty.

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator(color: AppColors.green700));
  }
}

class ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const ErrorView({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: AppColors.red),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.red)),
            const SizedBox(height: 16),
            OutlinedButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh), label: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}

class EmptyView extends StatelessWidget {
  final IconData icon;
  final String text;
  const EmptyView({super.key, required this.text, this.icon = Icons.inbox_outlined});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: AppColors.muted),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted, fontSize: 16)),
          ],
        ),
      ),
    );
  }
}

// Shows loading / error / content for any Future (a plain FutureBuilder inside).
// It also refreshes itself every few seconds (calls onRetry), so new bids, payments and
// status changes appear without pulling down. The old content stays on screen while it
// reloads, so nothing blinks, and a failed refresh keeps the last good data.
class FutureView<T> extends StatefulWidget {
  final Future<T> future;
  final Widget Function(BuildContext context, T data) builder;
  final VoidCallback onRetry;
  final Duration? refreshEvery; // null = no automatic refresh
  const FutureView({
    super.key,
    required this.future,
    required this.builder,
    required this.onRetry,
    this.refreshEvery = const Duration(seconds: 10),
  });

  @override
  State<FutureView<T>> createState() => _FutureViewState<T>();
}

class _FutureViewState<T> extends State<FutureView<T>> {
  Timer? _timer;
  T? _lastData;
  bool _hasData = false;
  bool _visible = true; // false while another screen covers this one

  @override
  void initState() {
    super.initState();
    final every = widget.refreshEvery;
    if (every != null) {
      _timer = Timer.periodic(every, (_) {
        if (mounted && _visible) widget.onRetry();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _visible = TickerMode.valuesOf(context).enabled;
    return FutureBuilder<T>(
      future: widget.future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done && !snapshot.hasError) {
          _lastData = snapshot.data as T;
          _hasData = true;
        }
        if (_hasData) return widget.builder(context, _lastData as T);
        if (snapshot.connectionState != ConnectionState.done) return const LoadingView();
        return ErrorView(message: errorText(snapshot.error!), onRetry: widget.onRetry);
      },
    );
  }
}
