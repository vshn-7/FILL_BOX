// services/admob_service.dart
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdMobService {
  static RewardedAd? _rewardedAd;

  static String get rewardedAdUnitId {
    // TEST ID - works perfectly before publishing
    return 'ca-app-pub-1947826242775464/1520576202';
    // Real ID example (replace later):
    // return 'ca-app-pub-1234567890123456/1234567890';
  }

  static void loadRewardedAd() {
    RewardedAd.load(
      adUnitId: rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (RewardedAd ad) {
          print('Rewarded Ad loaded.');
          _rewardedAd = ad;
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (RewardedAd ad) {
              ad.dispose();
              loadRewardedAd(); // preload next one
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              loadRewardedAd();
            },
          );
        },
        onAdFailedToLoad: (LoadAdError error) {
          print('RewardedAd failed to load: $error');
          _rewardedAd = null;
        },
      ),
    );
  }

// In admob_service.dart – update this method
  static void showRewardedAd(void Function(num) onUserEarnedReward) {
    if (_rewardedAd == null) {
      print('Ad not loaded yet.');
      return;
    }

    _rewardedAd!.show(
      onUserEarnedReward: (AdWithoutView ad, RewardItem reward) {
        print('User earned reward: ${reward.amount} ${reward.type}');
        onUserEarnedReward(
            reward.amount); // reward.amount is num → perfect match
      },
    );
  }
}
