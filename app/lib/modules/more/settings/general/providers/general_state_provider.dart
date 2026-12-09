import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yomi_vpn/repositories/settings_repository.dart';

final customDnsStateProvider = NotifierProvider<CustomDnsState, String>(
  CustomDnsState.new,
);

class CustomDnsState extends Notifier<String> {
  @override
  String build() => settingsRepository.current.customDns ?? '';

  void set(String value) {
    state = value;
    settingsRepository.update((s) => s.customDns = value);
  }
}
