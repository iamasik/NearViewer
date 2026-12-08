import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:setu_protocol/setu_protocol.dart';

import '../../app/brand.dart';
import '../../app/theme.dart';
import '../../core/platform/platform_providers.dart';
import '../../core/ui/motion.dart';
import '../../l10n/generated/app_localizations.dart';
import 'nearby_card.dart';
import 'this_device_card.dart';

/// Home screen (Figma "Home": Android 10:440, Windows 16:440).
///
/// P0 shows what works today: the brand, this device with the secure core status, and the empty
/// nearby list. The ID card, connect field and device list from the design arrive with the phases
/// that make them real (P1 discovery, P2 sessions, P6 IDs); unsupported parts stay hidden.
class HomeScreen extends ConsumerWidget {
  /// Creates the home screen.
  const HomeScreen({super.key});

  /// Width from which the layout uses desktop spacing and type sizes.
  static const double wideBreakpoint = 840;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final nv = NvColors.of(context);
    final text = Theme.of(context).textTheme;
    final capabilities = ref.watch(capabilitiesProvider).value;
    final wide = MediaQuery.sizeOf(context).width >= wideBreakpoint;

    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: wide ? 760 : 560),
            child: ListView(
              padding: EdgeInsets.symmetric(
                horizontal: wide ? 40 : 16,
                vertical: wide ? 32 : 12,
              ),
              children: [
                Reveal(index: 0, child: _BrandHeader(large: wide)),
                SizedBox(height: wide ? 24 : 16),
                Reveal(
                  index: 1,
                  child: Text(
                    l10n.homeTagline,
                    style: (wide ? text.titleLarge : text.titleMedium)
                        ?.copyWith(color: nv.textSecondary),
                  ),
                ),
                SizedBox(height: wide ? 24 : 16),
                const Reveal(index: 2, child: ThisDeviceCard()),
                const SizedBox(height: 16),
                const Reveal(index: 3, child: NearbyCard()),
                const SizedBox(height: 24),
                Reveal(
                  index: 4,
                  child: Text(
                    l10n.homeFooter(
                      kProtocolVersion,
                      capabilities?.supported.length ?? 0,
                    ),
                    key: const Key('home-footer'),
                    style: text.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The realistic app icon next to the wordmark. The icon pops in once.
class _BrandHeader extends StatelessWidget {
  const _BrandHeader({required this.large});

  final bool large;

  @override
  Widget build(BuildContext context) {
    final nv = NvColors.of(context);
    final iconSize = large ? 48.0 : 40.0;
    return Row(
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.8, end: 1),
          duration: Motion.reduced(context) ? Duration.zero : Motion.long,
          curve: Curves.easeOutBack,
          builder: (context, scale, child) =>
              Transform.scale(scale: scale, child: child),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(iconSize * 0.22),
            child: Image.asset(
              'assets/brand/app_icon.png',
              width: iconSize,
              height: iconSize,
              filterQuality: FilterQuality.medium,
              // The wordmark next to it already says the name.
              excludeFromSemantics: true,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          Brand.name,
          style: TextStyle(
            fontSize: large ? 26 : 22,
            height: 1.2,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
            color: nv.textPrimary,
          ),
        ),
      ],
    );
  }
}
