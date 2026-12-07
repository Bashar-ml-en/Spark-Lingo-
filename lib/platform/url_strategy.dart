// Web addresses are /learn, not /#/learn. Outside a browser this does nothing.
// The host must answer every app path with index.html (set up with hosting).
import 'package:flutter_web_plugins/url_strategy.dart' as web;

void useCleanUrls() => web.usePathUrlStrategy();
