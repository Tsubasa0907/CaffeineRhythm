export type CaffeineIntake = {
  id: string;
  drinkId: string;
  name: string;
  caffeineMg: number;
  volumeMl: number | null;
  takenAt: string;
};

export type EstimateRange = {
  fast: number;
  typical: number;
  slow: number;
};

export type CurvePoint = {
  at: Date;
  remaining: EstimateRange;
};

export const HALF_LIFE_HOURS = {
  fast: 2,
  typical: 4,
  slow: 8,
} as const;

// Product reference line, not a medical safety threshold. It lets the product
// turn a dose and the approved half-life model into a readable cutoff estimate.
export const BEDTIME_REFERENCE_MG = 50;
export const SINGLE_DOSE_REFERENCE_MG = 200;
export const DAILY_EARLY_REMINDER_MG = 300;
export const DAILY_REFERENCE_MG = 400;

export type DailyCaffeineStatus = "below" | "approaching" | "reached";

export function dailyCaffeineStatus(totalMg: number): DailyCaffeineStatus {
  if (Number.isFinite(totalMg) && totalMg >= DAILY_REFERENCE_MG) {
    return "reached";
  }
  if (Number.isFinite(totalMg) && totalMg >= DAILY_EARLY_REMINDER_MG) {
    return "approaching";
  }
  return "below";
}

export function dailyReferenceProgress(totalMg: number) {
  if (!Number.isFinite(totalMg)) return 0;
  return Math.min(100, Math.max(0, (totalMg / DAILY_REFERENCE_MG) * 100));
}

export function reachesSingleDoseReference(caffeineMg: number) {
  return (
    Number.isFinite(caffeineMg) &&
    caffeineMg >= SINGLE_DOSE_REFERENCE_MG
  );
}

export function remainingForDose(
  doseMg: number,
  elapsedHours: number,
  halfLifeHours: number,
) {
  if (doseMg <= 0) return 0;
  if (elapsedHours <= 0) return doseMg;
  return doseMg * Math.pow(0.5, elapsedHours / halfLifeHours);
}

export function estimateRemaining(
  intakes: CaffeineIntake[],
  at: Date,
): EstimateRange {
  const sumForHalfLife = (halfLifeHours: number) =>
    intakes.reduce((total, intake) => {
      const intakeDate = new Date(intake.takenAt);
      if (
        Number.isNaN(intakeDate.getTime()) ||
        intakeDate.getTime() > at.getTime()
      ) {
        return total;
      }
      const elapsedHours =
        (at.getTime() - intakeDate.getTime()) / (60 * 60 * 1000);
      return (
        total +
        remainingForDose(intake.caffeineMg, elapsedHours, halfLifeHours)
      );
    }, 0);

  return {
    fast: sumForHalfLife(HALF_LIFE_HOURS.fast),
    typical: sumForHalfLife(HALF_LIFE_HOURS.typical),
    slow: sumForHalfLife(HALF_LIFE_HOURS.slow),
  };
}

export function localDayKey(date: Date) {
  const year = date.getFullYear();
  const month = String(date.getMonth() + 1).padStart(2, "0");
  const day = String(date.getDate()).padStart(2, "0");
  return `${year}-${month}-${day}`;
}

export function isSameLocalDay(a: Date, b: Date) {
  return localDayKey(a) === localDayKey(b);
}

export function startOfLocalDay(date: Date) {
  const start = new Date(date);
  start.setHours(0, 0, 0, 0);
  return start;
}

export function nextBedtime(bedtime: string, from = new Date()) {
  const [hours, minutes] = bedtime.split(":").map(Number);
  const result = new Date(from);
  result.setHours(
    Number.isFinite(hours) ? hours : 23,
    Number.isFinite(minutes) ? minutes : 0,
    0,
    0,
  );

  if (result.getTime() <= from.getTime()) {
    result.setDate(result.getDate() + 1);
  }

  return result;
}

export function bedtimeForDay(bedtime: string, day: Date) {
  const [hours, minutes] = bedtime.split(":").map(Number);
  const result = new Date(day);
  result.setHours(
    Number.isFinite(hours) ? hours : 23,
    Number.isFinite(minutes) ? minutes : 0,
    0,
    0,
  );
  return result;
}

export function hoursToReference(
  doseMg: number,
  halfLifeHours: number,
  referenceMg = BEDTIME_REFERENCE_MG,
) {
  if (doseMg <= referenceMg) return 0;
  return halfLifeHours * Math.log2(doseMg / referenceMg);
}

export function cutoffForDose(
  bedtimeDate: Date,
  doseMg: number,
): { fast: Date; typical: Date; slow: Date } {
  const subtractHours = (hours: number) =>
    new Date(bedtimeDate.getTime() - hours * 60 * 60 * 1000);

  return {
    fast: subtractHours(hoursToReference(doseMg, HALF_LIFE_HOURS.fast)),
    typical: subtractHours(hoursToReference(doseMg, HALF_LIFE_HOURS.typical)),
    slow: subtractHours(hoursToReference(doseMg, HALF_LIFE_HOURS.slow)),
  };
}

export function totalCaffeine(intakes: CaffeineIntake[]) {
  return intakes.reduce((total, intake) => total + intake.caffeineMg, 0);
}

export function dosePerKg(totalMg: number, weightKg: number | null) {
  if (!weightKg || weightKg <= 0) return null;
  return totalMg / weightKg;
}

export function makeCurve(
  intakes: CaffeineIntake[],
  start: Date,
  end: Date,
  stepMinutes = 30,
): CurvePoint[] {
  const points: CurvePoint[] = [];
  const step = Math.max(5, stepMinutes) * 60 * 1000;
  for (let timestamp = start.getTime(); timestamp <= end.getTime(); timestamp += step) {
    const at = new Date(timestamp);
    points.push({ at, remaining: estimateRemaining(intakes, at) });
  }
  return points;
}

export function toLocalDateTimeValue(date: Date) {
  const year = date.getFullYear();
  const month = String(date.getMonth() + 1).padStart(2, "0");
  const day = String(date.getDate()).padStart(2, "0");
  const hours = String(date.getHours()).padStart(2, "0");
  const minutes = String(date.getMinutes()).padStart(2, "0");
  return `${year}-${month}-${day}T${hours}:${minutes}`;
}

export function clampCaffeineMg(value: number) {
  if (!Number.isFinite(value)) return 0;
  return Math.min(1000, Math.max(0, Math.round(value)));
}

export function clampVolumeMl(value: number | null) {
  if (value === null || !Number.isFinite(value)) return null;
  return Math.min(3000, Math.max(1, Math.round(value)));
}
