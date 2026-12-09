import 'package:flutter/material.dart';
import 'package:network_app/core/widgets/surface_waves.dart';
import 'package:network_app/l10n/app_localizations.dart';

class DashboardBanner extends StatelessWidget {
  const DashboardBanner({super.key});
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentDirectional.centerStart,
            end: AlignmentDirectional.centerEnd,
            colors: [Color(0xFF123F88), Color(0xFF1175CD), Color(0xFF65CAFA)],
          ),
        ),
        child: CustomPaint(
          painter: const SurfaceWaves(Colors.white),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
            child: LayoutBuilder(
              builder: (context, c) => Row(
                children: [
                  if (c.maxWidth > 500) ...[
                    const _ServerArtwork(),
                    const SizedBox(width: 24),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.dashboard,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          l.networkWorkspace,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Color(0xFFE1F2FF),
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ServerArtwork extends StatelessWidget {
  const _ServerArtwork();
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      width: 140,
      height: 102,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            bottom: 0,
            child: Transform.rotate(
              angle: -.08,
              child: Container(
                width: 112,
                height: 62,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF54BAFA), Color(0xFF092D73)],
                  ),
                  border: Border.all(
                    color: const Color(0xFF57CDFF),
                    width: 1.5,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x33051D52),
                      blurRadius: 16,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.dns_rounded,
                  size: 55,
                  color: Color(0xFF9DE6FF),
                ),
              ),
            ),
          ),
          const Positioned(
            top: 0,
            child: Icon(Icons.wifi_rounded, size: 62, color: Color(0xFF38F0C9)),
          ),
        ],
      ),
    ),
  );
}
