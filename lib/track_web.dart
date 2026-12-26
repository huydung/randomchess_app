import 'dart:js_interop';

@JS('track')
external JSFunction? get _track;

void siteTrack(String event, Map<String, String> data) =>
    _track?.callAsFunction(null, event.toJS, data.jsify());
