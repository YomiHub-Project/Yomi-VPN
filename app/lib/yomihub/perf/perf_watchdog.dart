import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:yomi_vpn/utils/log/logger.dart';

/// Yomi-VPN performance guard.
///
/// * [reduceEffects]: lighter glass on low-end phones (<= 4 cores) – the blur
///   is the most expensive effect in the UI, and old Android 6 devices stutter.
/// * 0.0.2 [reduced]: frame-time watchdog. When at least a quarter of the last
///   120 frames miss the budget (build or raster > 1.5 × frame), Liquid Glass
///   lowers its blur for the rest of the session (Note 9, Windows laptops with
///   an overloaded GPU). The check costs nothing until frames are rendered.
class YomiPerf {
  YomiPerf._();
  static bool reduceEffects =
      Platform.isAndroid && Platform.numberOfProcessors <= 4;

  static final reduced = ValueNotifier<bool>(false);
  static bool _started = false;
  static final _slow = <bool>[];

  static void start() {
    if (_started) return;
    _started = true;
    SchedulerBinding.instance.addTimingsCallback(_onTimings);
  }

  static void _onTimings(List<FrameTiming> timings) {
    if (reduced.value) return;
    // ~60 Hz budget; 1.5x leaves room for 90/120 Hz screens and the odd hitch
    const limit = Duration(microseconds: 25000);
    for (final t in timings) {
      _slow.add(t.buildDuration > limit || t.rasterDuration > limit);
      if (_slow.length > 120) _slow.removeAt(0);
    }
    if (_slow.length < 120) return;
    final bad = _slow.where((b) => b).length;
    if (bad >= 30) {
      reduced.value = true;
      AppLogger.log('YomiPerf: $bad/120 slow frames – Liquid Glass blur reduced for this session');
    }
  }
}
