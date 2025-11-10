// lib/presentation/swaps/swaps_provider.dart
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../data/models/swap_model.dart';
import '../../data/sources/swap_service.dart';

class SwapsProvider extends ChangeNotifier {
  final _service = SwapService();

  StreamSubscription<List<SwapModel>>? _outSub;
  StreamSubscription<List<SwapModel>>? _inSub;

  List<SwapModel> _outgoing = [];
  List<SwapModel> _incoming = [];

  List<SwapModel> get outgoing => _outgoing;
  List<SwapModel> get incoming => _incoming;

  void start() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    _outSub = _service.outgoingOffers(uid).listen((list) {
      _outgoing = list;
      notifyListeners();
    });

    _inSub = _service.incomingOffers(uid).listen((list) {
      _incoming = list;
      notifyListeners();
    });
  }

  Future<void> accept(String swapId) => _service.acceptSwap(swapId);
  Future<void> reject(String swapId) => _service.rejectSwap(swapId);
  Future<void> cancel(String swapId) => _service.cancelMySwap(swapId);

  @override
  void dispose() {
    _outSub?.cancel();
    _inSub?.cancel();
    super.dispose();
  }
}
