import 'package:url_launcher/url_launcher.dart';

import '../logger/app_logger.dart';

/// Opens the phone's dialer for [rawPhone]. Does nothing for an empty number.
Future<void> dialPhone(String? rawPhone) async {
  final clean = (rawPhone ?? '').replaceAll(RegExp(r'[^0-9+]'), '');
  if (clean.isEmpty) return;
  final uri = Uri(scheme: 'tel', path: clean);
  try {
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  } on Exception catch (error) {
    AppLogger.warn('Dialer unavailable', error);
  }
}

/// Opens [uri] in the phone's browser. False when nothing could open it.
Future<bool> openInBrowser(Uri uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication) ||
        await launchUrl(uri);
  } on Exception catch (error) {
    AppLogger.warn('Browser unavailable', error);
    return false;
  }
}
