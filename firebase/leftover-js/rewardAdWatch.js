// Paste-ready source for rewardAdWatch.
// Deploy ONLY this function from:
//   F:\PK Patnala\blin-d-functions-v2\rewardAdWatch
// Do NOT firebase deploy the leftover-js / v2-run set.
//
// Callable: rewardAdWatch
// Region: us-central1
// URL: https://us-central1-blindapp-489217.cloudfunctions.net/rewardAdWatch
//
// Auth required. After a successful AdMob view the app calls this.
// Every 3 ads today (IST) add 1 coin to appStats/{uid}/c.
// Daily cap: 3 ads.

import { onCall, HttpsError } from "firebase-functions/v2/https";
import admin from "firebase-admin";

if (!admin.apps.length) {
  admin.initializeApp({
    databaseURL:
      "https://blindapp-489217-default-rtdb.asia-southeast1.firebasedatabase.app/",
  });
}

const ADS_PER_COIN = 3;
const DAILY_AD_CAP = 3;
const MIN_GAP_MS = 5000;

function istDateKey(nowMs = Date.now()) {
  const ist = new Date(nowMs + 5.5 * 60 * 60 * 1000);
  const year = ist.getUTCFullYear();
  const month = String(ist.getUTCMonth() + 1).padStart(2, "0");
  const day = String(ist.getUTCDate()).padStart(2, "0");
  return `${year}-${month}-${day}`;
}

function asInt(value) {
  const n = Number(value);
  return Number.isFinite(n) ? Math.trunc(n) : 0;
}

export const rewardAdWatch = onCall(
  { region: "us-central1" },
  async (request) => {
    const uid = request.auth?.uid;
    if (!uid) {
      throw new HttpsError("unauthenticated", "Sign in to claim the ad reward.");
    }

    const today = istDateKey();
    const now = Date.now();
    const statsRef = admin.database().ref(`appStats/${uid}`);

    const tx = await statsRef.transaction((current) => {
      const stats = current && typeof current === "object" ? { ...current } : {};
      const storedDay = String(stats.ad_d || "");
      let adsToday = storedDay === today ? asInt(stats.ad_n) : 0;
      const lastAt = asInt(stats.ad_t);

      if (adsToday >= DAILY_AD_CAP) {
        return;
      }
      if (lastAt > 0 && now - lastAt < MIN_GAP_MS) {
        return;
      }

      adsToday += 1;
      const coinsAdded = adsToday % ADS_PER_COIN === 0 ? 1 : 0;
      stats.ad_d = today;
      stats.ad_n = adsToday;
      stats.ad_t = now;
      stats.c = asInt(stats.c) + coinsAdded;
      return stats;
    });

    if (!tx.committed) {
      const snap = await statsRef.get();
      const stats = snap.val() || {};
      const adsToday =
        String(stats.ad_d || "") === today ? asInt(stats.ad_n) : 0;
      if (adsToday >= DAILY_AD_CAP) {
        throw new HttpsError(
          "resource-exhausted",
          "Daily ad limit reached. Come back tomorrow.",
        );
      }
      throw new HttpsError(
        "failed-precondition",
        "Wait a few seconds before claiming another ad.",
      );
    }

    const stats = tx.snapshot.val() || {};
    const adsToday = asInt(stats.ad_n);
    const coinsAdded = adsToday % ADS_PER_COIN === 0 ? 1 : 0;

    return {
      success: true,
      adsToday,
      dailyCap: DAILY_AD_CAP,
      adsPerCoin: ADS_PER_COIN,
      coinsAdded,
      coins: asInt(stats.c),
    };
  },
);
