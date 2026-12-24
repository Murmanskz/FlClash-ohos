import 'dart:convert';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// 鸿蒙原生悬浮页签（HdsTabs）与 Flutter 导航之间的通道。
class OhosNavigation {
  OhosNavigation._() {
    _channel.setMethodCallHandler(_handleMethodCall);
  }

  static final instance = OhosNavigation._();

  final _channel = const MethodChannel('$packageName/navigation');
  String? _lastState;

  ValueChanged<PageLabel>? onSelect;
  VoidCallback? onToggleRunning;

  Future<void> _handleMethodCall(MethodCall call) async {
    switch (call.method) {
      case 'select':
        final label = PageLabel.values.asNameMap()[call.arguments];
        if (label != null) onSelect?.call(label);
      case 'toggleRunning':
        onToggleRunning?.call();
      default:
        throw MissingPluginException();
    }
  }

  Future<void> update({
    required bool visible,
    required List<PageLabel> labels,
    required List<String> titles,
    required int index,
    required bool? running,
    required bool smartReach,
  }) async {
    final state = jsonEncode({
      'visible': visible,
      'labels': [for (final label in labels) label.name],
      'titles': titles,
      'index': index,
      'start': switch (running) {
        null => 0,
        false => 1,
        true => 2,
      },
      'smartReach': smartReach,
    });
    if (state == _lastState) return;
    _lastState = state;
    await _channel.invokeMethod<bool>('update', state);
  }
}
