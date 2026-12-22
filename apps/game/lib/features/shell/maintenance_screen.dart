import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Covers the app while the team works on the game. What was open stays under
/// it, so the player goes on where they were.
class MaintenanceGate extends ConsumerStatefulWidget {
  const MaintenanceGate({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<MaintenanceGate> createState() => _MaintenanceGateState();
}

class _MaintenanceGateState extends ConsumerState<MaintenanceGate> {
  Timer? _ending;

  @override
  void dispose() {
    _ending?.cancel();
    super.dispose();
  }

  /// Whether it goes on now. Opens the app again by itself when it's over.
  bool _isOn(Maintenance? work) {
    _ending?.cancel();
    if (work == null) return false;
    final until = work.until;
    if (until == null) return true;
    final left = until.difference(ref.read(servicesProvider).clock.now());
    if (left <= Duration.zero) return false;
    _ending = Timer(left, () => setState(() {}));
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final work = ref.watch(configProvider.select((c) => c.maintenance));
    final isOn = _isOn(work);
    return Stack(
      children: [
        ExcludeFocus(
          excluding: isOn,
          child: ExcludeSemantics(excluding: isOn, child: widget.child),
        ),
        if (isOn) Positioned.fill(child: MaintenanceScreen(work!)),
      ],
    );
  }
}

class MaintenanceScreen extends ConsumerStatefulWidget {
  const MaintenanceScreen(this.work, {super.key});

  final Maintenance work;

  @override
  ConsumerState<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends ConsumerState<MaintenanceScreen> {
  bool _asking = false;
  bool _stillOn = false;

  Future<void> _tryAgain() async {
    setState(() => _asking = true);
    await ref.read(servicesProvider).config.current().load();
    if (!mounted) return;
    // When it's over, this screen is gone by now.
    setState(() {
      _asking = false;
      _stillOn = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final Maintenance(:title, :message, :until) = widget.work;
    final language = Localizations.localeOf(context).languageCode;
    String when(DateTime time) =>
        DateFormat.MMMd(language).add_jm().format(time.toLocal());
    return Scaffold(
      body: PageBackdrop(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(Space.x16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: GamePage.narrow),
                child: GameCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const ExcludeSemantics(child: BigEmoji('🛠️')),
                      CardTitle(
                        title ?? words.backSoon,
                        textAlign: TextAlign.center,
                      ),
                      if (message != null)
                        Lead(message, textAlign: TextAlign.center),
                      if (until != null)
                        Lead(
                          words.expectedBack(when(until)),
                          textAlign: TextAlign.center,
                        ),
                      if (_stillOn)
                        Semantics(
                          liveRegion: true,
                          child: Lead(
                            words.stillWorking,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      GameButton(
                        label: words.tryAgain,
                        kind: GameButtonKind.gold,
                        onPressed: _asking ? null : _tryAgain,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
