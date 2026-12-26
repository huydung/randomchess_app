/// Counts plays through the games site's own `window.track`, where it exists.
library;

export 'track_none.dart' if (dart.library.js_interop) 'track_web.dart';
