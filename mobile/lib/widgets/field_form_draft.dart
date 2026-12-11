import 'package:flutter/widgets.dart';

import '../auth/session.dart';
import '../data/local_data.dart';

/// Retains incomplete field data only while the same area and session are open.
class FieldFormDraft<T extends Object> {
  FieldFormDraft(this._session, {Object? recordKey})
      : _data = _session.data,
        _key = (T, _session.user?.areaId, recordKey);

  final Session _session;
  final (Type, String?, Object?) _key;
  final LocalData? _data;
  bool _saved = false;

  T? restore() => _data?.fieldFormDrafts.remove(_key) as T?;

  void markSaved() {
    _saved = true;
    _data?.fieldFormDrafts.remove(_key);
  }

  void remember(T Function() snapshot) {
    final data = _data;
    if (_saved || data == null || !identical(_session.data, data) || _session.user?.areaId != _key.$2) return;
    data.fieldFormDrafts[_key] = snapshot();
  }
}

/// Restores raw text so partially typed numbers and invalid inputs can be edited.
void restoreDraftText(List<TextEditingController> controllers, List<String> text) {
  for (final (index, controller) in controllers.indexed) {
    controller.text = text[index];
  }
}
