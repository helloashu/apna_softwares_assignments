import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';
import '../../domain/repositories/product_repository.dart';

class ConnectivityService extends GetxService {
  final Connectivity _connectivity = Connectivity();
  final ProductRepository _repository;

  ConnectivityService(this._repository);

  final RxList<ConnectivityResult> connectivityStatus = <ConnectivityResult>[ConnectivityResult.none].obs;

  @override
  void onInit() {
    super.onInit();
    _connectivity.onConnectivityChanged.listen((List<ConnectivityResult> results) {
      connectivityStatus.value = results;
      if (results.any((result) => result != ConnectivityResult.none)) {
        // Reconnected: trigger sync
        _repository.syncPendingActions();
      }
    });
    _checkInitialConnectivity();
  }

  Future<void> _checkInitialConnectivity() async {
    connectivityStatus.value = await _connectivity.checkConnectivity();
  }

  bool get isOnline => connectivityStatus.any((result) => result != ConnectivityResult.none);
}
