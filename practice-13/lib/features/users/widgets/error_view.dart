import 'package:flutter/material.dart';

import '../../../core/api/api_exception.dart';

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry});

  final ApiException error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return switch (error) {
      NoConnectionException() => _Message(
        icon: Icons.wifi_off,
        text: 'No connection',
        onRetry: onRetry,
      ),
      ServerException(:final status) => _Message(
        icon: Icons.cloud_off,
        text: 'Server error ($status)',
        onRetry: onRetry,
      ),
      NotFoundException() ||
      UnauthorizedException() ||
      BadResponseException() => const _Message(
        icon: Icons.error_outline,
        text: 'Something went wrong',
      ),
    };
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text, this.onRetry});

  final IconData icon;
  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(height: MediaQuery.sizeOf(context).height * 0.2),
        Icon(icon, size: 64),
        const SizedBox(height: 16),
        Text(text, textAlign: TextAlign.center),
        if (onRetry != null)
          Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 16),
              child: FilledButton(
                onPressed: onRetry,
                child: const Text('Retry'),
              ),
            ),
          ),
      ],
    );
  }
}
