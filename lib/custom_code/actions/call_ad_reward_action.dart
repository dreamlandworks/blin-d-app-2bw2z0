// Automatic FlutterFlow imports
import '/flutter_flow/flutter_flow_util.dart';
// Imports other custom actions
// Imports custom functions
// Begin custom action code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';

Future<dynamic> callAdRewardAction() async {
  try {
    final result = await FirebaseFunctions.instanceFor(region: 'us-central1')
        .httpsCallable(
          'rewardAdWatch',
          options: HttpsCallableOptions(
            timeout: const Duration(seconds: 30),
          ),
        )
        .call();

    final data = result.data;
    if (data is! Map) {
      return {
        'success': false,
        'message': 'Unexpected reward response',
      };
    }

    final coins = int.tryParse(data['coins']?.toString() ?? '') ?? -1;
    final adsToday = int.tryParse(data['adsToday']?.toString() ?? '') ?? -1;
    final coinsAdded = int.tryParse(data['coinsAdded']?.toString() ?? '') ?? 0;

    FFAppState().update(() {
      if (coins >= 0) {
        FFAppState().coins = coins;
      }
      if (adsToday >= 0) {
        FFAppState().adCountDaily = adsToday;
      }
    });

    return {
      'success': data['success'] == true,
      'coins': coins,
      'adsToday': adsToday,
      'coinsAdded': coinsAdded,
      'message': coinsAdded > 0 ? 'You earned 1 coin.' : '',
    };
  } on FirebaseFunctionsException catch (e) {
    if (kDebugMode) {
      print('rewardAdWatch failed: ${e.code} ${e.message}');
    }
    return {
      'success': false,
      'code': e.code,
      'message': e.message ?? 'Could not add the ad reward.',
    };
  } catch (e) {
    if (kDebugMode) {
      print('rewardAdWatch error: $e');
    }
    return {
      'success': false,
      'message': 'Could not add the ad reward.',
    };
  }
}
