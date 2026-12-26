{{flutter_js}}
{{flutter_build_config}}

// One version of the graphics engine for all browsers, because the site saves
// every file for offline play. tool/build_web.sh deletes the other versions.
_flutter.loader.load({ config: { canvasKitVariant: 'full' } });
