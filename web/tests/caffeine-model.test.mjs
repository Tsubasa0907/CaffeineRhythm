import assert from "node:assert/strict";
import test from "node:test";
import {
  BEDTIME_REFERENCE_MG,
  DAILY_EARLY_REMINDER_MG,
  DAILY_REFERENCE_MG,
  SINGLE_DOSE_REFERENCE_MG,
  cutoffForDose,
  dailyCaffeineStatus,
  dailyReferenceProgress,
  dosePerKg,
  estimateRemaining,
  hoursToReference,
  isSameLocalDay,
  makeCurve,
  nextBedtime,
  reachesSingleDoseReference,
  remainingForDose,
  totalCaffeine,
  toLocalDateTimeValue,
} from "../lib/caffeine.ts";

test("halves a dose at the selected half-life", () => {
  assert.equal(remainingForDose(100, 4, 4), 50);
  assert.equal(remainingForDose(200, 8, 4), 50);
  assert.equal(remainingForDose(0, 4, 4), 0);
});

test("sums multiple drinks and returns fast, center, and slow estimates", () => {
  const at = new Date("2026-07-28T16:00:00.000Z");
  const intakes = [
    {
      id: "a",
      drinkId: "coffee",
      name: "Coffee",
      caffeineMg: 100,
      volumeMl: 240,
      takenAt: "2026-07-28T12:00:00.000Z",
    },
    {
      id: "b",
      drinkId: "tea",
      name: "Tea",
      caffeineMg: 40,
      volumeMl: 240,
      takenAt: "2026-07-28T14:00:00.000Z",
    },
  ];

  const result = estimateRemaining(intakes, at);
  assert.ok(result.fast < result.typical);
  assert.ok(result.typical < result.slow);
  assert.ok(Math.abs(result.typical - 78.284) < 0.01);
});

test("rolls bedtime to the following day after the entered time", () => {
  const from = new Date(2026, 6, 28, 23, 30);
  const bedtime = nextBedtime("23:00", from);
  assert.equal(bedtime.getDate(), 29);
  assert.equal(bedtime.getHours(), 23);
});

test("uses a transparent reference line for cutoff estimates", () => {
  assert.equal(BEDTIME_REFERENCE_MG, 50);
  assert.equal(hoursToReference(100, 4), 4);
  const bedtime = new Date(2026, 6, 28, 23, 0);
  const cutoff = cutoffForDose(bedtime, 100);
  assert.equal(cutoff.fast.getHours(), 21);
  assert.equal(cutoff.typical.getHours(), 19);
  assert.equal(cutoff.slow.getHours(), 15);
});

test("uses weight only for mg per kg context", () => {
  assert.equal(dosePerKg(140, 70), 2);
  assert.equal(dosePerKg(140, null), null);
});

test("builds a continuous curve across the requested period", () => {
  const start = new Date("2026-07-28T00:00:00.000Z");
  const end = new Date("2026-07-28T02:00:00.000Z");
  const curve = makeCurve([], start, end, 30);
  assert.equal(curve.length, 5);
  assert.equal(curve[0].remaining.typical, 0);
});

test("formats datetime-local values in the user's local timezone", () => {
  const originalTimezone = process.env.TZ;
  try {
    process.env.TZ = "Asia/Tokyo";
    assert.equal(
      toLocalDateTimeValue(new Date("2026-07-29T05:17:00.000Z")),
      "2026-07-29T14:17",
    );

    process.env.TZ = "America/New_York";
    assert.equal(
      toLocalDateTimeValue(new Date("2026-07-29T05:17:00.000Z")),
      "2026-07-29T01:17",
    );
  } finally {
    if (originalTimezone === undefined) {
      delete process.env.TZ;
    } else {
      process.env.TZ = originalTimezone;
    }
  }
});

test("uses the approved daily warning boundaries", () => {
  assert.equal(DAILY_EARLY_REMINDER_MG, 300);
  assert.equal(DAILY_REFERENCE_MG, 400);
  assert.equal(dailyCaffeineStatus(299), "below");
  assert.equal(dailyCaffeineStatus(300), "approaching");
  assert.equal(dailyCaffeineStatus(399), "approaching");
  assert.equal(dailyCaffeineStatus(400), "reached");
  assert.equal(dailyReferenceProgress(-1), 0);
  assert.equal(dailyReferenceProgress(200), 50);
  assert.equal(dailyReferenceProgress(500), 100);
});

test("warns at the approved single-dose boundary without blocking data", () => {
  assert.equal(SINGLE_DOSE_REFERENCE_MG, 200);
  assert.equal(reachesSingleDoseReference(199), false);
  assert.equal(reachesSingleDoseReference(200), true);
  assert.equal(reachesSingleDoseReference(350), true);
});

test("daily warning totals respond to multiple records and removal", () => {
  const records = [
    { caffeineMg: 150 },
    { caffeineMg: 150 },
    { caffeineMg: 100 },
  ];
  assert.equal(totalCaffeine(records), 400);
  assert.equal(dailyCaffeineStatus(totalCaffeine(records)), "reached");
  assert.equal(dailyCaffeineStatus(totalCaffeine(records.slice(0, 2))), "approaching");
  assert.equal(dailyCaffeineStatus(totalCaffeine(records.slice(0, 1))), "below");
});

test("local-day filtering resets the warning total across midnight", () => {
  const beforeMidnight = new Date(2026, 6, 29, 23, 59);
  const afterMidnight = new Date(2026, 6, 30, 0, 1);
  assert.equal(isSameLocalDay(beforeMidnight, beforeMidnight), true);
  assert.equal(isSameLocalDay(beforeMidnight, afterMidnight), false);
});
