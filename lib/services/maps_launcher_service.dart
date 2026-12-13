import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

class MapsLauncherService {
  static Future<bool> openNavigation({
    required double latitude,
    required double longitude,
    String destinationTitle = 'Safe-Meet Point',
  }) async {
    final googleMapsAppUri = Uri.parse(
      'google.navigation:q=$latitude,$longitude&mode=d',
    );

    final encodedTitle = Uri.encodeComponent(destinationTitle);
    final geoUri = Uri.parse(
      'geo:$latitude,$longitude?q=$latitude,$longitude($encodedTitle)',
    );

    final webMapsUri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$latitude,$longitude&destination_place_id=$encodedTitle',
    );

    try {
      if (await canLaunchUrl(googleMapsAppUri)) {
        return await launchUrl(
          googleMapsAppUri,
          mode: LaunchMode.externalApplication,
        );
      } else if (await canLaunchUrl(geoUri)) {
        return await launchUrl(geoUri, mode: LaunchMode.externalApplication);
      } else {
        return await launchUrl(
          webMapsUri,
          mode: LaunchMode.externalApplication,
        );
      }
    } catch (e) {
      debugPrint('Error launching map intent: $e, falling back to browser URL');
      try {
        return await launchUrl(
          webMapsUri,
          mode: LaunchMode.externalApplication,
        );
      } catch (e2) {
        debugPrint('Failed to launch web maps: $e2');
        return false;
      }
    }
  }
}
