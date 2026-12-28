// Automatic FlutterFlow imports
import '/flutter_flow/flutter_flow_util.dart';
// Imports other custom actions
// Imports custom functions
// Begin custom action code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

const _androidCoinsAdUnit = 'ca-app-pub-9129740451441918/4760651165';
const _testRewardedInterstitial = 'ca-app-pub-3940256099942544/5354046379';

Future<bool> showCoinsRewardedAd() async {
  if (kIsWeb || !Platform.isAndroid) {
    return false;
  }

  const adUnitId = kDebugMode
      ? _testRewardedInterstitial
      : _androidCoinsAdUnit;
  final completer = Completer<bool>();
  var earned = false;

  try {
    await MobileAds.instance.initialize();
    await RewardedInterstitialAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      rewardedInterstitialAdLoadCallback: RewardedInterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              if (!completer.isCompleted) {
                completer.complete(earned);
              }
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              if (kDebugMode) {
                print('Coins ad failed to show: $error');
              }
              ad.dispose();
              if (!completer.isCompleted) {
                completer.complete(false);
              }
            },
          );
          ad.show(
            onUserEarnedReward: (ad, reward) {
              earned = true;
            },
          );
        },
        onAdFailedToLoad: (error) {
          if (kDebugMode) {
            print('Coins ad failed to load: $error');
          }
          if (!completer.isCompleted) {
            completer.complete(false);
          }
        },
      ),
    );
  } catch (error) {
    if (kDebugMode) {
      print('Coins ad error: $error');
    }
    if (!completer.isCompleted) {
      completer.complete(false);
    }
  }

  return completer.future.timeout(
    const Duration(minutes: 3),
    onTimeout: () => false,
  );
}
