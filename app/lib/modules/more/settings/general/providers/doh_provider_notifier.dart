import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yomi_vpn/repositories/settings_repository.dart';
import 'package:yomi_vpn/services/http/doh/doh_custom_store.dart';
import 'package:yomi_vpn/services/http/doh/doh_providers.dart';

class DoHProviderState {
  final bool enabled;
  final int? providerId;
  DoHProviderState({required this.enabled, this.providerId});
  DoHProviderState copyWith({bool? enabled, int? providerId}) =>
      DoHProviderState(
        enabled: enabled ?? this.enabled,
        providerId: providerId ?? this.providerId,
      );
}

final doHProviderStateProvider =
    NotifierProvider<DoHProviderNotifier, DoHProviderState>(
      DoHProviderNotifier.new,
    );

class DoHProviderNotifier extends Notifier<DoHProviderState> {
  @override
  DoHProviderState build() {
    final s = settingsRepository.current;
    return DoHProviderState(
      enabled: s.doHEnabled ?? false,
      providerId: s.doHProviderId,
    );
  }

  void setDoHEnabled(bool enabled) {
    settingsRepository.update((s) {
      s.doHEnabled = enabled;
      if (enabled && s.doHProviderId == null) s.doHProviderId = 0;
    });
    state = state.copyWith(enabled: enabled);
  }

  void setDoHProvider(int providerId) {
    if (DoHProviders.byId[providerId] == null) return;
    settingsRepository.update((s) {
      s.doHProviderId = providerId;
      s.doHEnabled = true;
    });
    state = state.copyWith(enabled: true, providerId: providerId);
  }

  void setCustomDoH(String url) {
    DohCustomStore.setUrl(url.trim());
    settingsRepository.update((s) {
      s.doHProviderId = DoHProviders.customId;
      s.doHEnabled = true;
    });
    state = state.copyWith(enabled: true, providerId: DoHProviders.customId);
  }
}

final availableDoHProvidersProvider = Provider<List<DoHProvider>>(
  (ref) => DoHProviders.all,
);
