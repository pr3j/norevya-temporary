import 'package:url_launcher/url_launcher.dart';

/// Validates a URL's scheme before ever handing it to the OS. Reused later
/// by the standalone Resources feature (Phase 6) for the same reason.
class ExternalLinkService {
  Future<bool> openUrl(String rawUrl) async {
    final uri = Uri.tryParse(rawUrl.trim());
    if (uri == null || !(uri.scheme == 'http' || uri.scheme == 'https')) {
      return false;
    }
    if (!await canLaunchUrl(uri)) return false;
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
