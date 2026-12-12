import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Anuncios de AdMob. Solo en Android; en pruebas o escritorio no se cargan y
/// por tanto no se ofrece ninguno.
class Ads {
  // shortcut: IDs de prueba de Google; antes de publicar, cambiarlos por los de
  // la cuenta de AdMob (estos dos y el de AndroidManifest.xml).
  static const _rewardedId = 'ca-app-pub-3940256099942544/5224354917';
  static const _interstitialId = 'ca-app-pub-3940256099942544/1033173712';

  RewardedAd? _rewarded;
  InterstitialAd? _interstitial;
  bool _ready = false;
  int _sessions = 0;

  bool get hasRewarded => _rewarded != null;

  Future<void> init() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    await MobileAds.instance.initialize();
    // Público de 12 años en adelante.
    await MobileAds.instance.updateRequestConfiguration(
      RequestConfiguration(maxAdContentRating: MaxAdContentRating.pg),
    );
    _ready = true;
    _loadRewarded();
    _loadInterstitial();
  }

  void _loadRewarded() => RewardedAd.load(
    adUnitId: _rewardedId,
    request: const AdRequest(),
    rewardedAdLoadCallback: RewardedAdLoadCallback(
      onAdLoaded: (ad) => _rewarded = ad,
      onAdFailedToLoad: (_) => _rewarded = null,
    ),
  );

  void _loadInterstitial() => InterstitialAd.load(
    adUnitId: _interstitialId,
    request: const AdRequest(),
    adLoadCallback: InterstitialAdLoadCallback(
      onAdLoaded: (ad) => _interstitial = ad,
      onAdFailedToLoad: (_) => _interstitial = null,
    ),
  );

  /// True si el jugador vio el anuncio y se ganó el premio.
  Future<bool> showRewarded() async {
    final ad = _rewarded;
    if (ad == null) return false;
    _rewarded = null;
    final closed = Completer<bool>();
    var earned = false;
    void close(RewardedAd ad) {
      ad.dispose();
      _loadRewarded();
      closed.complete(earned);
    }

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: close,
      onAdFailedToShowFullScreenContent: (ad, _) => close(ad),
    );
    await ad.show(onUserEarnedReward: (_, _) => earned = true);
    return closed.future;
  }

  /// Interstitial suave entre sesiones: una de cada dos, nunca la primera.
  void sessionFinished() {
    if (!_ready) return;
    // Reintenta lo que no se pudo cargar (p. ej. sin conexión).
    if (_rewarded == null) _loadRewarded();
    final ad = _interstitial;
    if (ad == null) return _loadInterstitial();
    _sessions++;
    if (_sessions.isOdd) return;
    _interstitial = null;
    void close(InterstitialAd ad) {
      ad.dispose();
      _loadInterstitial();
    }

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: close,
      onAdFailedToShowFullScreenContent: (ad, _) => close(ad),
    );
    ad.show();
  }
}
