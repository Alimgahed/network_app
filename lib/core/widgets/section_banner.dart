import 'package:flutter/material.dart';
import 'package:network_app/core/widgets/surface_waves.dart';

class SectionBanner extends StatelessWidget {
  const SectionBanner({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
  });
  final String title, subtitle;
  final IconData icon;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(20),
    child: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.centerStart,
          end: AlignmentDirectional.centerEnd,
          colors: [Color(0xFF073D80), Color(0xFF137DC9), Color(0xFF37BFF4)],
        ),
      ),
      child: CustomPaint(
        painter: const SurfaceWaves(Colors.white),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: LayoutBuilder(
            builder: (context, c) => Row(
              children: [
                Icon(icon, color: Colors.white, size: 36),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: Color(0xFFE1F4FF),
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                if (c.maxWidth > 600) ...[
                  const SizedBox(width: 32),
                  const ExcludeSemantics(
                    child: Icon(
                      Icons.history_edu_rounded,
                      size: 80,
                      color: Color(0xFFBDEEFF),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
