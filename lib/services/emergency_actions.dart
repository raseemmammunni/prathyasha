import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/app_theme.dart';
import 'location_service.dart';

/// Real-world dialing, SMS GPS SOS, WhatsApp share, and Maps directions helpers
/// using `url_launcher` with graceful SnackBar feedback on devices without a
/// dialer or messaging app.
abstract final class EmergencyActions {
  static Future<void> callNumber(
    BuildContext context, {
    required String number,
    String? label,
  }) async {
    final cleaned = number.replaceAll(RegExp(r'[^0-9+]'), '');
    final uri = Uri(scheme: 'tel', path: cleaned);
    var launched = false;
    try {
      if (await canLaunchUrl(uri)) {
        launched = await launchUrl(uri);
      }
    } catch (_) {
      launched = false;
    }
    if (!context.mounted) return;
    if (!launched) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Dial $number${label != null ? ' ($label)' : ''} on your phone.',
            ),
            backgroundColor: AppColors.navy,
          ),
        );
    }
  }

  static String buildGpsSosMessage(DetectedLocation location) {
    final hasCoords = location.latitude != null && location.longitude != null;
    final mapsLink = hasCoords
        ? 'https://maps.google.com/?q=${location.latitude!.toStringAsFixed(5)},${location.longitude!.toStringAsFixed(5)}'
        : 'https://maps.google.com/?q=${Uri.encodeComponent('${location.district}, Kerala')}';
    return 'SOS via Prathyasha Kerala: I need urgent assistance near '
        '${location.displayLabel} (${location.district}). '
        'Location: $mapsLink';
  }

  static Future<void> sendGpsSms(
    BuildContext context, {
    required DetectedLocation location,
    String recipient = '',
  }) async {
    final body = buildGpsSosMessage(location);
    final uri = Uri(
      scheme: 'sms',
      path: recipient,
      queryParameters: {'body': body},
    );
    var launched = false;
    try {
      if (await canLaunchUrl(uri)) {
        launched = await launchUrl(uri);
      }
    } catch (_) {
      launched = false;
    }
    if (!context.mounted) return;
    if (!launched) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('SMS SOS ready: $body'),
            backgroundColor: AppColors.emergencyRed,
          ),
        );
    }
  }

  static Future<void> shareWhatsAppSos(
    BuildContext context, {
    required DetectedLocation location,
  }) async {
    final body = buildGpsSosMessage(location);
    final uri = Uri.https('wa.me', '/', {'text': body});
    var launched = false;
    try {
      launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      launched = false;
    }
    if (!context.mounted) return;
    if (!launched) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('WhatsApp SOS ready: ${location.displayLabel}'),
            backgroundColor: AppColors.green,
          ),
        );
    }
  }

  static Future<void> openDirections(
    BuildContext context, {
    required double latitude,
    required double longitude,
    required String label,
  }) async {
    final uri = Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': '$latitude,$longitude',
    });
    var launched = false;
    try {
      launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      launched = false;
    }
    if (!context.mounted) return;
    if (!launched) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Directions target: $label ($latitude, $longitude)'),
            backgroundColor: AppColors.navy,
          ),
        );
    }
  }
}
