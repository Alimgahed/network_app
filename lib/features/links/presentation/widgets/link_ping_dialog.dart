import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:network_app/core/widgets/diagnostic_output_panel.dart';
import 'package:network_app/core/services/ping_service.dart';
import 'package:network_app/l10n/app_localizations.dart';

/// Dialog showing live ping output for a link.
class LinkPingDialog extends StatefulWidget {
  const LinkPingDialog({
    super.key,
    required this.linkName,
    required this.ipAddress,
    this.outputStream,
  });

  final String linkName;
  final String ipAddress;
  final Stream<String>? outputStream;

  @override
  State<LinkPingDialog> createState() => _LinkPingDialogState();
}

class _LinkPingDialogState extends State<LinkPingDialog> {
  final _pingService = PingService();
  final _scrollController = ScrollController();
  StreamSubscription<String>? _subscription;
  String _output = '';
  bool _running = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _startPing();
  }

  void _startPing() {
    _subscription =
        (widget.outputStream ?? _pingService.pingStream(widget.ipAddress))
            .listen(
              (chunk) {
                if (!mounted) return;
                setState(() {
                  final lines = ('$_output$chunk').split('\n');
                  _output = lines
                      .skip(lines.length > 500 ? lines.length - 500 : 0)
                      .join('\n');
                  if (_output.length > 65536) {
                    _output = _output.substring(_output.length - 65536);
                  }
                });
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
          Expanded(
            child: Text(
              '${l10n.ping} — ${widget.linkName}\n${l10n.pingOutputLimit}',
            ),
          ),
          if (_running)
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
        ],
      ),
      content: DiagnosticOutputPanel(
        text: text,
        controller: _scrollController,
        address: widget.ipAddress,
        error: _error != null,
      ),
      actions: [
        TextButton.icon(
          onPressed: _output.isEmpty
              ? null
              : () async {
                  await Clipboard.setData(ClipboardData(text: _output));
                  if (context.mounted) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(l10n.copied)));
                  }
                },
          icon: const Icon(Icons.copy_outlined),
          label: Text(l10n.copyOutput),
        ),
        if (_running)
          OutlinedButton.icon(
            onPressed: () async {
              await _subscription?.cancel();
              if (mounted) setState(() => _running = false);
            },
            icon: const Icon(Icons.stop_circle_outlined),
            label: Text(l10n.stopDiagnostics),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.closeDialog),
        ),
      ],
    );
  }
}
