import 'package:flutter_riverpod/flutter_riverpod.dart';

class MockApiDebugSwitches {
  MockApiDebugSwitches({
    bool failFirstLoad = false,
    bool failFirstSave = false,
    bool emptyFirstLoad = false,
  }) : _failNextLoad = failFirstLoad,
       _failNextSave = failFirstSave,
       _serveEmptyNextLoad = emptyFirstLoad;

  bool _failNextLoad;
  bool _failNextSave;
  bool _serveEmptyNextLoad;

  bool get loadFailurePending => _failNextLoad;
  bool get saveFailurePending => _failNextSave;
  bool get emptyLoadPending => _serveEmptyNextLoad;

  void failNextLoad() => _failNextLoad = true;

  void failNextSave() => _failNextSave = true;

  void serveEmptyNextLoad() => _serveEmptyNextLoad = true;

  bool consumeLoadFailure() {
    final pending = _failNextLoad;
    _failNextLoad = false;
    return pending;
  }

  bool consumeSaveFailure() {
    final pending = _failNextSave;
    _failNextSave = false;
    return pending;
  }

  bool consumeEmptyLoad() {
    final pending = _serveEmptyNextLoad;
    _serveEmptyNextLoad = false;
    return pending;
  }

  void reset() {
    _failNextLoad = false;
    _failNextSave = false;
    _serveEmptyNextLoad = false;
  }
}

final mockApiDebugSwitchesProvider = Provider<MockApiDebugSwitches>(
  (ref) => MockApiDebugSwitches(),
);
