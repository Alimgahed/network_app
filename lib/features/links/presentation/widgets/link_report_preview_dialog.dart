import 'package:flutter/material.dart';
import 'package:network_app/core/theme/app_colors.dart';
import 'package:network_app/core/services/email_service.dart';
import 'package:network_app/core/services/link_report_template.dart';
import 'package:network_app/features/links/domain/entities/link_entity.dart';
import 'package:network_app/l10n/app_localizations.dart';

enum LinkReportAction { edit, send }

class LinkReportDecision {
  const LinkReportDecision(this.action, this.link);
  final LinkReportAction action;
  final LinkEntity link;
}

class LinkReportPreviewDialog extends StatefulWidget {
  const LinkReportPreviewDialog({
    super.key,
    required this.link,
    this.relatedLinks = const [],
  });
  final LinkEntity link;
  final List<LinkEntity> relatedLinks;
  @override
  State<LinkReportPreviewDialog> createState() =>
      _LinkReportPreviewDialogState();
}

class _LinkReportPreviewDialogState extends State<LinkReportPreviewDialog> {
  LinkEntity? _related;
  bool _selectedOnly = false;
  LinkEntity get link => _related == null
      ? (_selectedOnly
            ? widget.link.copyWith(stationName: '', stationLlOrder: '')
            : widget.link)
      : widget.link.copyWith(
          stationName: _related!.name,
          stationLlOrder: LinkReportTemplate.order(_related!),
        );
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final missing = LinkReportTemplate.missingFields(link);
    String label(String field) => switch (field) {
      'name' => l10n.linkName,
      'branchLlOrder' => l10n.branchLlOrder,
      'stationName' => l10n.stationName,
      'stationLlOrder' => l10n.stationLlOrder,
      _ => l10n.siteName,
    };
    return AlertDialog(
      title: Text(l10n.previewReport),
      content: SizedBox(
        width: 720,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.relatedLinks.any(
                (item) => item.id != widget.link.id,
              )) ...[
                DropdownButtonFormField<int>(
                  initialValue:
                      _related?.id ??
                      (widget.link.stationName.isNotEmpty ? -2 : -1),
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l10n.relatedReportLink,
                  ),
                  items: [
                    if (widget.link.stationName.isNotEmpty)
                      DropdownMenuItem(
                        value: -2,
                        child: Text(widget.link.stationName),
                      ),
                    DropdownMenuItem(
                      value: -1,
                      child: Text(l10n.selectedLinkOnly),
                    ),
                    ...widget.relatedLinks
                        .where((item) => item.id != widget.link.id)
                        .map(
                          (item) => DropdownMenuItem(
                            value: item.id,
                            child: Text(
                              item.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                  ],
                  onChanged: (id) => setState(() {
                    _selectedOnly = id == -1;
                    _related = id == null || id < 0
                        ? null
                        : widget.relatedLinks.firstWhere(
                            (item) => item.id == id,
                          );
                  }),
                ),
                const SizedBox(height: 16),
              ],
              SelectableText(
                '${l10n.emailFrom}: ${EmailService.senderAddress}',
              ),
              SelectableText(
                '${l10n.emailTo}: ${EmailService.reportRecipient}',
              ),
              const SizedBox(height: 12),
              Text(l10n.emailCc, style: Theme.of(context).textTheme.labelSmall),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: EmailService.reportCc
                    .map(
                      (email) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceLight,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: SelectableText(
                          email,
                          textDirection: TextDirection.ltr,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 16),
              SelectableText(
                '${l10n.emailSubject}: ${LinkReportTemplate.subject(link)}',
              ),
              const Divider(height: 24),
              if (missing.isNotEmpty) ...[
                Text(
                  l10n.emailMissingDetails,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
                ...missing.map((field) => Text('• ${label(field)}')),
                const SizedBox(height: 16),
              ],
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SelectableText(
                  LinkReportTemplate.body(link, preview: true),
                  textDirection: TextDirection.rtl,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(height: 1.8),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        OutlinedButton(
          onPressed: () => Navigator.pop(
            context,
            LinkReportDecision(LinkReportAction.edit, link),
          ),
          child: Text(l10n.edit),
        ),
        FilledButton.icon(
          onPressed: missing.isEmpty
              ? () => Navigator.pop(
                  context,
                  LinkReportDecision(LinkReportAction.send, link),
                )
              : null,
          icon: const Icon(Icons.send_outlined),
          label: Text(l10n.sendEmail),
        ),
      ],
    );
  }
}
