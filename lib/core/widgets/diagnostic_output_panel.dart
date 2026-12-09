import 'package:flutter/material.dart';
import 'package:network_app/core/theme/app_colors.dart';

class DiagnosticOutputPanel extends StatelessWidget {
  const DiagnosticOutputPanel({
    super.key,
    required this.text,
    required this.controller,
    required this.address,
    this.error = false,
  });
  final String text, address;
  final ScrollController controller;
  final bool error;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 720,
    height: (MediaQuery.sizeOf(context).height * .48).clamp(180, 420),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            color: AppColors.surfaceLight,
            borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
          ),
          child: Row(
            children: [
              const Icon(Icons.terminal, size: 18),
              const SizedBox(width: 10),
              Expanded(child: Text(address, textDirection: TextDirection.ltr)),
            ],
          ),
        ),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: const BoxDecoration(
              color: AppColors.sidebar,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(10)),
            ),
            child: Scrollbar(
              controller: controller,
              child: SingleChildScrollView(
                controller: controller,
                child: SelectableText(
                  text,
                  textDirection: TextDirection.ltr,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 13,
                    height: 1.6,
                    color: error
                        ? const Color(0xFFFFBEC3)
                        : const Color(0xFFE5F0F6),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
