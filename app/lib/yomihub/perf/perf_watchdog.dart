import 'dart:io';

/// Yomi-VPN: lighter glass on low-end phones (<= 4 cores) – the blur is the
/// most expensive effect in the UI, and old Android 6 devices stutter with it.
class YomiPerf {
  YomiPerf._();
  static bool reduceEffects =
      Platform.isAndroid && Platform.numberOfProcessors <= 4;
}
