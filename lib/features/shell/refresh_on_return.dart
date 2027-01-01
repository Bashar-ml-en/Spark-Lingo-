import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Calls [onReturn] when the learner comes back to the tab at [path], however
/// they left it, and when the app comes back: a tab stays mounted, so its
/// numbers would otherwise be the ones from before the last lesson.
class RefreshOnReturn extends StatefulWidget {
  const RefreshOnReturn({super.key, required this.path, required this.onReturn, required this.child});

  final String path;
  final VoidCallback onReturn;
  final Widget child;

  @override
  State<RefreshOnReturn> createState() => _RefreshOnReturnState();
}

class _RefreshOnReturnState extends State<RefreshOnReturn> {
  late final AppLifecycleListener _lifecycle;
  GoRouterDelegate? _routes;
  var _away = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: () => widget.onReturn());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final routes = GoRouter.of(context).routerDelegate;
    if (routes == _routes) return;
    _routes?.removeListener(_routeChanged);
    _routes = routes..addListener(_routeChanged);
  }

  void _routeChanged() {
    if (!mounted) return;
    if (_routes!.state.uri.path != widget.path) {
      _away = true;
    } else if (_away) {
      _away = false;
      widget.onReturn();
    }
  }

  @override
  void dispose() {
    _routes?.removeListener(_routeChanged);
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
