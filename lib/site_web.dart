import 'dart:js_interop';

@JS('track')
external JSFunction? get _track;

@JS('open')
external JSObject? _open(String url, String target, String features);

/// Counts through the site's own `window.track`, where it exists.
void siteTrack(String event, Map<String, String> data) =>
    _track?.callAsFunction(null, event.toJS, data.jsify());

/// The home page is two folders up from the game, whatever the site's address.
void openSite() => _open('../../', '_blank', 'noopener');
