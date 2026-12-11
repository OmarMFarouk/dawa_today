import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// `true` when a network interface is up. A failed request still falls back
/// to the offline path, so this only drives the banner and refresh timing.
class ConnectivityCubit extends Cubit<bool> {
  ConnectivityCubit(this._connectivity) : super(true) {
    _connectivity.checkConnectivity().then(_update);
    _sub = _connectivity.onConnectivityChanged.listen(_update);
  }
  final Connectivity _connectivity;
  late final StreamSubscription<List<ConnectivityResult>> _sub;

  void _update(List<ConnectivityResult> r) =>
      emit(!r.every((e) => e == ConnectivityResult.none));

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}
