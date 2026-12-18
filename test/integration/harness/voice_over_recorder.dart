/*
 * privacyIDEA Authenticator
 *
 * Copyright (c) 2026 NetKnights GmbH
 *
 * Licensed under the Apache License, Version 2.0 (the 'License');
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 * http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an 'AS IS' BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

/// Records what Flutter tells VoiceOver while a test runs.
///
/// After every frame it compares the semantics tree with the one of the frame
/// before and turns the difference into the notifications that Flutter's iOS
/// accessibility bridge (`accessibility_bridge.mm` and `SemanticsObject.mm`
/// of the engine) posts for it:
///
///  * a live region that appears or whose label changes is announced, queued
///    behind what VoiceOver is saying;
///  * an announcement of `SemanticsService` is spoken at once;
///  * a new route is a screen change;
///  * a node that appears, disappears, moves or resizes is a layout change.
///    VoiceOver drops queued announcements on it. If the focused element is
///    gone, the focus jumps to the first focusable element of the screen.
///
/// It also notes when the focused element reads differently than before,
/// because VoiceOver may read it again then.
///
/// What VoiceOver makes of these notifications is Apple's and cannot be
/// tested here: which announcement interrupts which, and when it reads
/// something again on its own. The recorder shows what the app sends, so a
/// test can expect, for example, an announcement that no layout change
/// follows.
///
/// Create it once the screen under test is built, so the start of the app is
/// not recorded. Move the VoiceOver focus with [focus] or [doubleTap], like a
/// user swipes to an element and double taps it. Call [dispose] at the end of
/// the test, which checks for open semantics handles before its tear downs.
class VoiceOverRecorder {
  VoiceOverRecorder(this.tester) : _semantics = tester.ensureSemantics() {
    _previous = _snapshot();
    tester.takeAnnouncements();
    SchedulerBinding.instance.addPostFrameCallback(_onFrame);
  }

  final WidgetTester tester;
  final SemanticsHandle _semantics;
  late Map<int, _IosNode> _previous;
  final List<String> _events = [];
  int? _focusedId;
  bool _disposed = false;

  /// What VoiceOver was told since the start or the last [clear], in order.
  ///
  /// The entries read like:
  ///  * `announce "Counter increased"`, queued from a live region;
  ///  * `announce now "..."`, from `SemanticsService`;
  ///  * `screen changed "Settings"`;
  ///  * `layout changed ("Door" moved)`, the focus stays where it is;
  ///  * `layout changed (node 12 disappeared), focus moves to "Scan QR code",
  ///    button`;
  ///  * `page scrolled`;
  ///  * `focused element changed to "Increase counter", button, dimmed`;
  ///  * `reads "Increase counter", button`, when [focus] moved the focus.
  List<String> get events {
    _takeAnnouncements();
    return List.unmodifiable(_events);
  }

  /// Forgets the events recorded so far.
  void clear() {
    _takeAnnouncements();
    _events.clear();
  }

  /// Moves the VoiceOver focus to the element of [finder], as a swipe to it
  /// does, and records how VoiceOver reads it.
  void focus(FinderBase<SemanticsNode> finder) {
    final node = finder.evaluate().single;
    final iosNode = _snapshot()[node.id];
    if (iosNode == null || !iosNode.isAccessibilityElement) {
      throw StateError('VoiceOver cannot focus $node.');
    }
    _focusedId = node.id;
    _events.add('reads ${iosNode.spoken}');
  }

  /// Focuses the element of [finder] and activates it, as a double tap does.
  void doubleTap(FinderBase<SemanticsNode> finder) {
    focus(finder);
    tester.semantics.tap(finder);
  }

  /// How VoiceOver reads the focused element, `null` if nothing is focused.
  String? get focused => _previous[_focusedId]?.spoken;

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _semantics.dispose();
  }

  void _takeAnnouncements() {
    for (final announcement in tester.takeAnnouncements()) {
      _events.add('announce now "${announcement.message}"');
    }
  }

  void _onFrame(Duration _) {
    if (_disposed) return;
    _takeAnnouncements();
    final current = _snapshot();
    _compare(_previous, current);
    _previous = current;
    SchedulerBinding.instance.addPostFrameCallback(_onFrame);
  }

  /// Follows `AccessibilityBridge::UpdateSemantics`.
  void _compare(Map<int, _IosNode> before, Map<int, _IosNode> after) {
    final causes = <String>[];
    var scrolled = false;
    for (final node in after.values) {
      final old = before[node.id];
      if (old == node) continue;
      // A new node starts from an empty one on iOS.
      if (old == null) {
        if (node.rect != Rect.zero) causes.add('${node.name} appeared');
      } else if (old.rect != node.rect || old.transform != node.transform) {
        causes.add('${node.name} moved');
      }
      scrolled |=
          old != null &&
          old.scrollPosition != null &&
          node.scrollPosition != null &&
          old.scrollPosition != node.scrollPosition;
      if (node.isLiveRegion &&
          (old == null || !old.isLiveRegion || old.label != node.label)) {
        _events.add('announce "${_readable(node.label)}"');
      }
    }
    for (final old in before.values) {
      if (!after.containsKey(old.id)) causes.add('${old.name} disappeared');
    }
    final layoutChanged = causes.isNotEmpty;
    final because = ' (${causes.join(', ')})';

    final routesBefore = [for (final route in _routes(before)) route.id];
    final routesAfter = _routes(after);
    _IosNode? lastAdded;
    for (final route in routesAfter) {
      if (!routesBefore.contains(route.id)) lastAdded = route;
    }
    lastAdded ??= routesAfter.isEmpty ? null : routesAfter.last;
    final routeChanged =
        lastAdded != null &&
        (lastAdded.id != (routesBefore.isEmpty ? null : routesBefore.last) ||
            routesAfter.length != routesBefore.length);
    if (routeChanged) {
      _events.add('screen changed "${_routeName(after, lastAdded) ?? ''}"');
    }

    if (layoutChanged) {
      final lastFocused = after[_focusedId];
      final next = _focusedId == null
          ? null
          : _firstFocusable(after, lastFocused ?? after[0]);
      if (routeChanged || next?.id != lastFocused?.id) {
        _focusedId = next?.id;
        _events.add(
          next == null
              ? 'layout changed$because, focus is lost'
              : 'layout changed$because, focus moves to ${next.spoken}',
        );
      } else {
        _events.add('layout changed$because');
      }
    } else if (scrolled) {
      _events.add('page scrolled');
    }

    final focusedBefore = before[_focusedId];
    final focusedAfter = after[_focusedId];
    if (!layoutChanged &&
        focusedBefore != null &&
        focusedAfter != null &&
        focusedBefore.spoken != focusedAfter.spoken) {
      _events.add('focused element changed to ${focusedAfter.spoken}');
    }
  }

  /// Follows `SemanticsObject collectRoutes:`, in traversal order.
  List<_IosNode> _routes(Map<int, _IosNode> tree) {
    final routes = <_IosNode>[];
    void visit(_IosNode node) {
      if (node.scopesRoute) routes.add(node);
      for (final child in node.children) {
        visit(tree[child]!);
      }
    }

    final root = tree[0];
    if (root != null) visit(root);
    return routes;
  }

  /// Follows `SemanticsObject routeName`.
  String? _routeName(Map<int, _IosNode> tree, _IosNode node) {
    if (node.namesRoute && node.label.isNotEmpty) return _readable(node.label);
    for (final child in node.children) {
      final name = _routeName(tree, tree[child]!);
      if (name != null) return name;
    }
    return null;
  }

  /// Follows `AccessibilityBridge::FindFirstFocusable`.
  _IosNode? _firstFocusable(Map<int, _IosNode> tree, _IosNode? node) {
    if (node == null) return null;
    if (node.isAccessibilityElement) return node;
    for (final child in node.children) {
      final found = _firstFocusable(tree, tree[child]);
      if (found != null) return found;
    }
    return null;
  }

  /// The tree as the engine gets it: a node that merges its descendants is
  /// sent without children.
  Map<int, _IosNode> _snapshot() {
    final tree = <int, _IosNode>{};
    void visit(SemanticsNode node) {
      final children = node.mergeAllDescendantsIntoThisNode
          ? const <SemanticsNode>[]
          : node.debugListChildrenInOrder(
              DebugSemanticsDumpOrder.traversalOrder,
            );
      tree[node.id] = _IosNode(node, [for (final child in children) child.id]);
      children.forEach(visit);
    }

    for (final view in tester.binding.renderViews) {
      final root = view.owner?.semanticsOwner?.rootSemanticsNode;
      if (root != null) visit(root);
    }
    return tree;
  }
}

/// The zero width spaces the app adds so a live region text changes are not
/// spoken.
String _readable(String label) => label.replaceAll('\u200B', '');

/// What the iOS bridge knows of a semantics node.
class _IosNode {
  _IosNode(SemanticsNode node, this.children)
    : id = node.id,
      rect = node.rect,
      transform = node.transform,
      data = node.getSemanticsData();

  final int id;
  final Rect rect;
  final Matrix4? transform;
  final SemanticsData data;
  final List<int> children;

  String get label => data.label;

  /// Names the node in an event: by its label, else by its id.
  String get name =>
      data.label.isEmpty ? 'node $id' : '"${_readable(data.label)}"';
  SemanticsFlags get _flags => data.flagsCollection;
  bool get isLiveRegion => _flags.isLiveRegion;
  bool get scopesRoute => _flags.scopesRoute;
  bool get namesRoute => _flags.namesRoute;
  double? get scrollPosition => data.scrollPosition;

  static final int _scrollActions =
      SemanticsAction.scrollLeft.index |
      SemanticsAction.scrollRight.index |
      SemanticsAction.scrollUp.index |
      SemanticsAction.scrollDown.index;

  /// Follows `SemanticsObject isAccessibilityElement` and `isFocusable`.
  bool get isAccessibilityElement =>
      !scopesRoute &&
      ((_flags.hasImplicitScrolling && _flags.isHidden) ||
          data.label.isNotEmpty ||
          data.value.isNotEmpty ||
          data.hint.isNotEmpty ||
          data.tooltip.isNotEmpty ||
          (data.actions & ~_scrollActions) != 0);

  /// How VoiceOver reads the element: its label and value, then its traits,
  /// following `SemanticsObject accessibilityLabel` and `accessibilityTraits`.
  String get spoken {
    final text = [
      data.label,
      data.tooltip,
    ].where((part) => part.isNotEmpty).map(_readable).join('\n');
    return [
      '"$text"',
      if (data.value.isNotEmpty) '"${data.value}"',
      if (_flags.isToggled != Tristate.none)
        'switch, ${_flags.isToggled == Tristate.isTrue ? 'on' : 'off'}'
      else if (_flags.isChecked != CheckedState.none || _flags.isButton)
        'button',
      if (_flags.isSelected == Tristate.isTrue) 'selected',
      if (_flags.isHeader) 'heading',
      if (_flags.isImage) 'image',
      if (_flags.isLink) 'link',
      if (_flags.isTextField) 'text field',
      if (_flags.isEnabled == Tristate.isFalse) 'dimmed',
    ].join(', ');
  }

  @override
  bool operator ==(Object other) =>
      other is _IosNode &&
      other.id == id &&
      other.rect == rect &&
      other.transform == transform &&
      other.data == data &&
      listEquals(other.children, children);

  @override
  int get hashCode => Object.hash(id, rect, data);
}
