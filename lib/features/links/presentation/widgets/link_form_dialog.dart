import 'package:flutter/material.dart';
import 'package:network_app/core/utils/ll_order_parser.dart';
import 'package:network_app/core/utils/ip_validator.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:network_app/core/constants/app_constants.dart';
import 'package:network_app/core/constants/link_status.dart';
import 'package:network_app/core/providers/app_providers.dart';
import 'package:network_app/core/theme/app_spacing.dart';
import 'package:network_app/features/links/domain/entities/link_entity.dart';
import 'package:network_app/l10n/app_localizations.dart';

/// Dialog for adding or editing a monitored link.
class LinkFormDialog extends ConsumerStatefulWidget {
  const LinkFormDialog({super.key, this.link});

  final LinkEntity? link;

  @override
  ConsumerState<LinkFormDialog> createState() => _LinkFormDialogState();
}

class _LinkFormDialogState extends ConsumerState<LinkFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _ipController;
  late final TextEditingController _siteController;
  late final TextEditingController _intervalController;
  late final TextEditingController _notesController;
  late final TextEditingController _branchLlOrderController;
  late LinkType _selectedType;
  bool _saving = false;

  bool get isEditing => widget.link != null;

  @override
  void initState() {
    super.initState();
    final link = widget.link;
    _nameController = TextEditingController(text: link?.name ?? '');
    _ipController = TextEditingController(text: link?.ipAddress ?? '');
    _siteController = TextEditingController(text: link?.site ?? '');
    _intervalController = TextEditingController(
      text: '${link?.interval ?? AppConstants.defaultPingIntervalSeconds}',
    );
    _notesController = TextEditingController(text: link?.notes ?? '');
    _branchLlOrderController = TextEditingController(
      text: link == null
          ? ''
          : (link.branchLlOrder.trim().isNotEmpty
                ? link.branchLlOrder
                : LlOrderParser.fromNotes(link.notes)),
    );
    _selectedType = link?.type ?? LinkType.fiber;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ipController.dispose();
    _siteController.dispose();
    _intervalController.dispose();
    _notesController.dispose();
    _branchLlOrderController.dispose();
    super.dispose();
  }

  String _linkTypeLabel(LinkType type, AppLocalizations l10n) => switch (type) {
    LinkType.fiber => l10n.fiber,
    LinkType.wireless => l10n.wireless,
    LinkType.microwave => l10n.microwave,
    LinkType.satellite => l10n.satellite,
    LinkType.other => l10n.other,
  };

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final interval = int.parse(_intervalController.text);
      if (isEditing) {
        await ref
            .read(updateLinkUseCaseProvider)
            .call(
              id: widget.link!.id,
              notificationsEnabled: widget.link!.notificationsEnabled,
              name: _nameController.text,
              ipAddress: _ipController.text,
              site: _siteController.text,
              type: _selectedType.name,
              interval: interval,
              notes: _notesController.text,
              branchLlOrder: _branchLlOrderController.text.trim().isNotEmpty
                  ? _branchLlOrderController.text
                  : LlOrderParser.fromNotes(_notesController.text),
            );
      } else {
        await ref
            .read(addLinkUseCaseProvider)
            .call(
              name: _nameController.text,
              ipAddress: _ipController.text,
              site: _siteController.text,
              type: _selectedType.name,
              interval: interval,
              notes: _notesController.text,
              branchLlOrder: _branchLlOrderController.text.trim().isNotEmpty
                  ? _branchLlOrderController.text
                  : LlOrderParser.fromNotes(_notesController.text),
            );
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AlertDialog(
      title: Text(isEditing ? l10n.editLink : l10n.addLink),
      content: SizedBox(
        width: 620,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.connectionHelp,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(labelText: l10n.linkName),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? l10n.fieldRequired : null,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _ipController,
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(labelText: l10n.ipAddress),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return l10n.fieldRequired;
                    }
                    if (!IpValidator.isValid(v)) return l10n.invalidIp;
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _siteController,
                  decoration: InputDecoration(labelText: l10n.siteName),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? l10n.fieldRequired : null,
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<LinkType>(
                  initialValue: _selectedType,
                  decoration: InputDecoration(labelText: l10n.linkType),
                  items: LinkType.values
                      .map(
                        (t) => DropdownMenuItem(
                          value: t,
                          child: Text(_linkTypeLabel(t, l10n)),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _selectedType = v!),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _intervalController,
                  decoration: InputDecoration(labelText: l10n.pingInterval),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (v) {
                    if (v == null || v.isEmpty) return l10n.fieldRequired;
                    final n = int.tryParse(v);
                    if (n == null ||
                        n < AppConstants.minPingIntervalSeconds ||
                        n > AppConstants.maxPingIntervalSeconds) {
                      return l10n.invalidInterval;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                ExpansionTile(
                  initiallyExpanded: isEditing,
                  maintainState: true,
                  tilePadding: EdgeInsets.zero,
                  title: Text(
                    l10n.reportDetails,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  subtitle: Text(l10n.reportDetailsHelp),
                  children: [
                    const SizedBox(height: 16),
                    ListenableBuilder(
                      listenable: Listenable.merge([
                        _nameController,
                        _siteController,
                      ]),
                      builder: (context, _) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${l10n.linkName}: ${_nameController.text}'),
                          const SizedBox(height: 6),
                          Text('${l10n.site}: ${_siteController.text}'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _branchLlOrderController,
                      decoration: InputDecoration(
                        labelText: l10n.branchLlOrder,
                        helperText: l10n.llOrderHelp,
                        helperMaxLines: 4,
                      ),
                      textDirection: TextDirection.ltr,
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _notesController,
                  decoration: InputDecoration(labelText: l10n.notes),
                  maxLines: 3,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.save),
        ),
      ],
    );
  }
}
