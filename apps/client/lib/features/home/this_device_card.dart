import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/native/core_providers.dart';
import '../../core/platform/platform_providers.dart';
import '../../core/ui/motion.dart';
import '../../l10n/generated/app_localizations.dart';
import 'capability_chips.dart';

/// "This PC" / "This phone" card: what this device is, whether the secure core is ready, and
/// what the platform package reports it supports. The ID and one-time code from the design join
/// this card in later phases (P5, P6).
class ThisDeviceCard extends ConsumerWidget {
  /// Creates the card.
  const ThisDeviceCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final nv = NvColors.of(context);
    final text = Theme.of(context).textTheme;
    final status = ref.watch(coreStatusProvider);
    // A failed probe shows no chips (the footer then counts none); features stay hidden.
    final capabilities = ref.watch(capabilitiesProvider).value;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Label left, status right; the pill wraps under the label on narrow screens.
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [
                  Text(
                    _deviceLabel(context, l10n),
                    style: text.labelLarge?.copyWith(color: nv.textSecondary),
                  ),
                  _StatusPill(status: status),
                ],
              ),
            ),
            const SizedBox(height: 16),
            AnimatedSize(
              duration: Motion.medium,
              curve: Motion.enter,
              alignment: Alignment.topLeft,
              child: switch (status) {
                AsyncData(:final value) => SelectableText(
                  value.greeting,
                  key: const Key('core-greeting'),
                  style: text.bodyMedium?.copyWith(
                    fontFamily: 'Cascadia Mono',
                    fontFamilyFallback: const [
                      'Consolas',
                      'Roboto Mono',
                      'monospace',
                    ],
                    color: nv.textPrimary,
                  ),
                ),
                _ => const SizedBox(width: double.infinity),
              },
            ),
            AnimatedSize(
              duration: Motion.medium,
              curve: Motion.enter,
              alignment: Alignment.topLeft,
              child: capabilities == null || capabilities.supported.isEmpty
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: CapabilityChips(
                        key: const Key('capability-chips'),
                        capabilities: capabilities,
                        desktop: _isDesktop,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  static bool get _isDesktop => switch (defaultTargetPlatform) {
    TargetPlatform.windows ||
    TargetPlatform.linux ||
    TargetPlatform.macOS => true,
    TargetPlatform.android ||
    TargetPlatform.iOS ||
    TargetPlatform.fuchsia => false,
  };

  String _deviceLabel(BuildContext context, AppLocalizations l10n) {
    if (_isDesktop) return l10n.thisPc;
    final tablet = MediaQuery.sizeOf(context).shortestSide >= 600;
    return tablet ? l10n.thisTablet : l10n.thisPhone;
  }
}

/// Small status pill: a dot and a label ("Secure core ready · v0.1.0").
class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});

  final AsyncValue<CoreStatus> status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final nv = NvColors.of(context);

    final (Color dot, Color fg, Color bg, String label) = switch (status) {
      AsyncData(:final value) => (
        nv.live,
        nv.accent,
        nv.accentContainer,
        l10n.coreReady(value.version),
      ),
      AsyncError() => (
        nv.dangerFill,
        nv.dangerText,
        Colors.transparent,
        l10n.coreUnavailable,
      ),
      _ => (
        nv.textSecondary,
        nv.textSecondary,
        Colors.transparent,
        l10n.coreLoading,
      ),
    };

    return AnimatedContainer(
      duration: Motion.medium,
      curve: Motion.enter,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(NvRadius.pill),
        border: Border.all(
          color: bg == Colors.transparent ? nv.borderSubtle : bg,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: Motion.medium,
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Flexible(
            fit: FlexFit.loose,
            child: AnimatedSwitcher(
              duration: Motion.short,
              child: KeyedSubtree(
                key: ValueKey(label),
                child: Text(
                  label,
                  key: const Key('core-status'),
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium
                      ?.copyWith(color: fg),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
