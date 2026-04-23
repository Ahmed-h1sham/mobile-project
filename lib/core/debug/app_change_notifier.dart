import 'package:flutter/foundation.dart';

abstract class AppChangeNotifier extends ChangeNotifier
    with DiagnosticableTreeMixin {
  AppChangeNotifier(this.debugLabel);

  final String debugLabel;

  @protected
  void notifyChange([String reason = 'state updated']) {
    assert(() {
      debugPrint('[$debugLabel] $reason');
      return true;
    }());
    notifyListeners();
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('provider', debugLabel));
  }
}
