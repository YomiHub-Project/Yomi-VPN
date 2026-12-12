import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:yomi_vpn/utils/log/logger.dart';

/// Yomi-VPN performance guard.
///
/// * [reduceEffects]: lighter glass on low-end phones (<= 4 cores) – the blur
///   is the most expensive effect in the UI, and old Android 6 devices stutter.
/// * 0.0.2 [tier]: frame-time watchdog, active only while Liquid Glass blurs
///   ([glassActive]). When at least a quarter of 120 frames miss the budget
///   (build > 25 ms, raster > 22 ms or whole frame > 32 ms) the blur goes one
///   step down for the rest of the session: tier 1 = sigma ≤ 4, tier 2 = no
///   blur (tint only). Audit @glass GLASS_002 §11.
class YomiPerf {
  YomiPerf._();
  static bool reduceEffects =
      Platform.isAndroid && Platform.numberOfProcessors <= 4;

  /// 0 = full effects, 1 = light blur, 2 = no blur.
  static final tier = ValueNotifier<int>(0);
  static bool _started = false;
  static bool _glassActive = false;
  static final _slow = <bool>[];

  static void start() {
    if (_started) return;
    _started = true;
    SchedulerBinding.instance.addTimingsCallback(_onTimings);
  }

  /// Liquid Glass reports whether a blur is on screen; frames are counted
  /// only then (a slow list without glass must not lower the glass).
  static set glassActive(bool v) {
    if (v == _glassActive) return;
    _glassActive = v;
    _slow.clear();
  }

  static void _onTimings(List<FrameTiming> timings) {
    if (!_glassActive || tier.value >= 2) return;
    const build = Duration(milliseconds: 25);
    const raster = Duration(milliseconds: 22);
    const total = Duration(milliseconds: 32);
    for (final t in timings) {
      _slow.add(t.buildDuration > build || t.rasterDuration > raster || t.totalSpan > total);
    }
    if (_slow.length > 120) _slow.removeRange(0, _slow.length - 120);
    if (_slow.length < 120) return;
    final bad = _slow.where((b) => b).length;
    if (bad >= 30) {
      tier.value++;
      _slow.clear();
      AppLogger.log('YomiPerf: $bad/120 slow frames – Liquid Glass blur lowered to tier ${tier.value}');
    }
  }
}
