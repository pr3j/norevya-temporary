import 'package:connectivity_plus/connectivity_plus.dart';

/// Only used to decide when to show an "offline" state — never gates
/// local-first features, since almost everything in Norevya works
/// without a connection at all. Currently relevant to AI Chat and AI
/// Settings' "Test connection," the only network-dependent features.
class ConnectivityService {
  ConnectivityService({Connectivity? connectivity}) : _connectivity = connectivity ?? Connectivity();
  final Connectivity _connectivity;

  Stream<bool> watchIsOnline() {
    return _connectivity.onConnectivityChanged.map((results) => !results.contains(ConnectivityResult.none));
  }

  Future<bool> isOnline() async {
    final result = await _connectivity.checkConnectivity();
    return !result.contains(ConnectivityResult.none);
  }
}
