import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Remembers where each tab was scrolled to, for tabs that share one
/// `CustomScrollView` and so one scroll offset.
///
/// Give [controller] to the scroll view and call [switchTo] in the same place
/// the body is swapped:
///
/// ```dart
/// final memory = TabScrollMemory(scrollController, headerExtent: 200);
/// // ...
/// memory.switchTo(tabController.index);
/// setState(() => tab = tabController.index);
/// ```
///
/// It holds no resources of its own; [controller] is yours to dispose.
class TabScrollMemory {
  /// Creates a memory for the scroll view driven by [controller].
  TabScrollMemory(
    this.controller, {
    int initialIndex = 0,
    this.headerExtent = 0,
  }) : assert(headerExtent >= 0, 'headerExtent must not be negative'),
       _index = initialIndex;

  /// The shared scroll view's controller.
  final ScrollController controller;

  /// How much of the top of the scroll view is shared by every tab, such as a
  /// collapsing header. While less than this is scrolled away, switching tabs
  /// leaves the offset alone; past it, a tab never restores to above it.
  final double headerExtent;

  final Map<int, double> _offsets = <int, double>{};
  int _index;
  bool _pending = false;

  /// The tab last switched to.
  int get index => _index;

  /// Records the current tab's offset and restores the one for [index] once the
  /// new body is laid out. A tab not seen before starts just below the header.
  void switchTo(int index) {
    if (index == _index) return;
    if (!controller.hasClients) {
      _index = index;
      return;
    }
    // Until a pending restore has run, the offset is still the previous tab's.
    if (!_pending) _offsets[_index] = controller.offset;
    _index = index;
    if (_pending) return;
    _pending = true;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => _restore())
      ..ensureVisualUpdate();
  }

  /// Forgets every remembered offset, such as after the content is replaced.
  void clear() => _offsets.clear();

  void _restore() {
    _pending = false;
    if (!controller.hasClients) return;
    final ScrollPosition position = controller.position;
    if (position.pixels < headerExtent) return;
    final double target = math.max(_offsets[_index] ?? 0, headerExtent);
    controller.jumpTo(
      target.clamp(position.minScrollExtent, position.maxScrollExtent),
    );
  }
}
