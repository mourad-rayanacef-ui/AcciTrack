import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/widgets/error_view.dart';
import 'package:mobile/core/widgets/skeleton.dart';

class AsyncValueView<T> extends StatelessWidget {
  const AsyncValueView({
    required this.value,
    required this.data,
    super.key,
    this.loading,
    this.error,
    this.onRetry,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final Widget Function()? loading;
  final Widget Function(Object error, StackTrace stackTrace)? error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return value.when(
      data: data,
      loading: () =>
          loading?.call() ??
          const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: SkeletonListTile(),
            ),
          ),
      error: (err, stack) =>
          error?.call(err, stack) ??
          Center(
            child: ErrorView(
              error: err,
              onRetry: onRetry,
            ),
          ),
    );
  }
}
