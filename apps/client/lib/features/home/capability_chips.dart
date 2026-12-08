import 'package:material_ui/material_ui.dart';
import 'package:setu_platform_interface/setu_platform_interface.dart';

import '../../app/theme.dart';
import '../../core/ui/motion.dart';
import '../../l10n/generated/app_localizations.dart';

/// "Supports" row of the This PC / This phone card (Figma: Capability chip): one chip per feature
/// the platform package reported. Unsupported features are left out, never shown disabled.
class CapabilityChips extends StatelessWidget {
  /// Creates the row for [capabilities]; [desktop] picks the mouse or the touch icon.
  const CapabilityChips({
    super.key,
    required this.capabilities,
    required this.desktop,
  });

  /// What the device reported.
  final SetuCapabilities capabilities;

  /// True on Windows, macOS and Linux.
  final bool desktop;

  /// The chips to show, in display order: (icon, label).
  static List<(IconData, String)> chipsFor(
    SetuCapabilities caps,
    AppLocalizations l10n, {
    required bool desktop,
  }) => [
    if (caps.screenCapture)
      (Icons.screen_share_outlined, l10n.capabilityScreenCapture),
    if (caps.inputInjection)
      (
        desktop ? Icons.mouse_outlined : Icons.touch_app_outlined,
        l10n.capabilityRemoteInput,
      ),
    if (caps.multiMonitor && caps.displayCount > 0)
      (
        Icons.desktop_windows_outlined,
        l10n.capabilityDisplays(caps.displayCount),
      ),
    if (caps.lanDiscovery)
      (Icons.wifi_tethering, l10n.capabilityNearbyDiscovery),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final nv = NvColors.of(context);
    final chips = chipsFor(capabilities, l10n, desktop: desktop);
    if (chips.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.capabilitiesTitle,
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: nv.textSecondary),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (index, (icon, label)) in chips.indexed)
              Reveal(
                index: index,
                offset: const Offset(0, 0.2),
                duration: Motion.medium,
                child: _Chip(icon: icon, label: label),
              ),
          ],
        ),
      ],
    );
  }
}

/// One non-interactive chip: a 16 px accent icon and a label in a pill.
class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final nv = NvColors.of(context);
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: nv.canvas,
        borderRadius: BorderRadius.circular(NvRadius.pill),
        border: Border.all(color: nv.borderSubtle),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // The label says it all; the icon is decoration for screen readers.
          ExcludeSemantics(child: Icon(icon, size: 16, color: nv.accent)),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: nv.textPrimary),
          ),
        ],
      ),
    );
  }
}
