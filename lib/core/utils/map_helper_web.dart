// ignore: uri_does_not_exist
import 'dart:js_util' as js_util;

bool get isGoogleMapsAvailable {
  final google = js_util.getProperty(js_util.globalThis, 'google');
  final maps = google != null ? js_util.getProperty(google, 'maps') : null;
  return maps != null;
}
