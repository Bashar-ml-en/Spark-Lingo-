import 'package:material_ui/material_ui.dart';

import '../../design/banded_page.dart';
import '../../l10n/app_localizations.dart';

/// One step of the first run: a choice, and Continue, which stays at the
/// bottom of the screen and saves it.
class StepPage extends StatefulWidget {
  const StepPage({
    super.key,
    required this.title,
    this.onBack,
    required this.identifier,
    required this.onContinue,
    required this.children,
  });

  final String title;
  final VoidCallback? onBack;

  /// Finds Continue in a journey test.
  final String identifier;

  /// Saves the choice and moves on; false when it could not be saved. Null
  /// until there is a choice.
  final Future<bool> Function()? onContinue;
  final List<Widget> children;

  @override
  State<StepPage> createState() => _StepPageState();
}

class _StepPageState extends State<StepPage> {
  bool _busy = false;
  bool _failed = false;

  Future<void> _continue() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    final saved = await widget.onContinue!();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _failed = !saved;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            // Continue below already stays clear of the phone's own buttons.
            child: MediaQuery.removePadding(
              context: context,
              removeBottom: true,
              child: BandedPage(title: widget.title, onBack: widget.onBack, namesPage: true, children: widget.children),
            ),
          ),
          SafeArea(
            top: false,
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(
                        liveRegion: true,
                        child: _failed
                            ? ConstrainedBox(
                                // Very large text scrolls here, so Continue stays on screen.
                                constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.4),
                                child: SingleChildScrollView(
                                  padding: const EdgeInsetsDirectional.only(bottom: 12),
                                  child: Text(t.choiceSaveError, style: Theme.of(context).textTheme.bodyLarge),
                                ),
                              )
                            : const SizedBox(width: double.infinity),
                      ),
                      Semantics(
                        identifier: widget.identifier,
                        child: FilledButton(
                          onPressed: widget.onContinue == null ? null : _continue,
                          child: Text(t.continueButton),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
