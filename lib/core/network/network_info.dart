import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart'; // Import for debugPrint

/// Abstract class to check for network connectivity.
abstract class NetworkInfo {
  Future<bool> get isConnected;
}

/// Concrete implementation of [NetworkInfo] using the `connectivity_plus` package.
class NetworkInfoImpl implements NetworkInfo {
  final Connectivity _connectivity;

  NetworkInfoImpl(this._connectivity);

  @override
  Future<bool> get isConnected async {
    final result = await _connectivity.checkConnectivity();

    // ADDED: Debug print to see the raw result from the package.
    debugPrint('[NetworkInfo] Connectivity check result: $result');

    final hasConnection = result.contains(ConnectivityResult.mobile) ||
        result.contains(ConnectivityResult.wifi) ||
        result.contains(ConnectivityResult.ethernet);

    debugPrint('[NetworkInfo] isConnected evaluated to: $hasConnection');

    return hasConnection;
  }
}
