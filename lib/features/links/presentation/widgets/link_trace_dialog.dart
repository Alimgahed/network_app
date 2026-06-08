import 'dart:async';

import 'package:flutter/material.dart';
import 'package:network_app/core/services/trace_service.dart';
import 'package:network_app/core/theme/app_colors.dart';
import 'package:network_app/core/theme/app_spacing.dart';
import 'package:network_app/l10n/app_localizations.dart';

/// Dialog showing live traceroute output for a link.
class LinkTraceDialog extends StatefulWidget {
  const LinkTraceDialog({
    super.key,
    required this.linkName,
    required this.ipAddress,
  });

  final String linkName;
  final String ipAddress;

  @override
  State<LinkTraceDialog> createState() => _LinkTraceDialogState();
}

class _LinkTraceDialogState extends State<LinkTraceDialog> {
  final _traceService = TraceService();
  final _scrollController = ScrollController();
  StreamSubscription<String>? _subscription;
  String _output = '';
  bool _running = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _startTrace();
  }

  void _startTrace() {
    _subscription = _traceService.traceStream(widget.ipAddress).listen(
      (chunk) {
        if (!mounted) return;
        setState(() => _output = chunk);
        _scrollToBottom();
      },
      onError: (Object error) {
        if (!mounted) return;
        setState(() {
          _error = error.toString();
          _running = false;
        });
      },
      onDone: () {
        if (!mounted) return;
        setState(() => _running = false);
        _scrollToBottom();
      },
    );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = _error ?? (_output.isEmpty ? l10n.loading : _output);

    return AlertDialog(
      title: Row(
        children: [
          Expanded(child: Text('${l10n.trace} — ${widget.linkName}')),
          if (_running)
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
        ],
      ),
      content: SizedBox(
        width: 640,
        height: 420,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border.withValues(alpha: 0.3)),
          ),
          child: Scrollbar(
            controller: _scrollController,
            child: SingleChildScrollView(
              controller: _scrollController,
              child: SelectableText(
                text,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
      ],
    );
  }
}
