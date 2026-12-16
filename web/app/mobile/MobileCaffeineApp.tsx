"use client";

import { FormEvent, useEffect, useMemo, useState } from "react";
import {
  CaffeineIntake,
  DAILY_REFERENCE_MG,
  cutoffForDose,
  dailyCaffeineStatus,
  estimateRemaining,
  isSameLocalDay,
  nextBedtime,
  reachesSingleDoseReference,
  totalCaffeine,
} from "@/lib/caffeine";
import { DRINKS } from "@/lib/content";

type MobileTab = "today" | "history" | "profile";
type MobileTheme =
  | "peach-milk"
  | "grapefruit"
  | "apricot"
  | "mist-blue"
  | "sage";

type MobileProfile = {
  bedtime: string;
  weightKg: number | null;
};

type MobileState = {
  records: CaffeineIntake[];
  profile: MobileProfile;
  theme: MobileTheme;
};

type DrinkChoice = {
  id: string;
  name: string;
  caffeineMg: number;
  volumeMl: number | null;
};

type DeletedRecord = {
  record: CaffeineIntake;
  index: number;
};

const STORAGE_KEY = "caffeine-rhythm-mobile-v1";
const DEFAULT_THEME: MobileTheme = "peach-milk";
const DEFAULT_PROFILE: MobileProfile = {
  bedtime: "23:00",
  weightKg: null,
};
const DEFAULT_DRINK = DRINKS.find((drink) => drink.id === "latte") ?? DRINKS[0];
const THEMES: Array<{
  id: MobileTheme;
  name: string;
  description: string;
  swatches: [string, string, string];
}> = [
  {
    id: "peach-milk",
    name: "蜜桃牛奶",
    description: "明亮、柔和，当前默认",
    swatches: ["#fffbf9", "#ffc4b2", "#ef8a98"],
  },
  {
    id: "grapefruit",
    name: "杏桃西柚",
    description: "清新、有一点果味",
    swatches: ["#fff8f5", "#ffb39b", "#e87886"],
  },
  {
    id: "apricot",
    name: "晨光杏桃",
    description: "温暖、安静、自然",
    swatches: ["#f7f1eb", "#f1ae8b", "#d49a46"],
  },
  {
    id: "mist-blue",
    name: "银雾蓝",
    description: "克制、清晰、偏冷静",
    swatches: ["#ebedf1", "#72a9de", "#c87962"],
  },
  {
    id: "sage",
    name: "清晨鼠尾草",
    description: "轻盈、舒缓、偏自然",
    swatches: ["#f2f7f4", "#69aa9c", "#c98069"],
  },
];

function isMobileTheme(value: unknown): value is MobileTheme {
  return THEMES.some((theme) => theme.id === value);
}

function createId() {
  if (typeof crypto !== "undefined" && "randomUUID" in crypto) {
    return crypto.randomUUID();
  }
  return `${Date.now()}-${Math.random().toString(16).slice(2)}`;
}

function formatTime(date: Date) {
  return new Intl.DateTimeFormat("zh-CN", {
    hour: "2-digit",
    minute: "2-digit",
    hour12: false,
  }).format(date);
}

function formatDate(date: Date) {
  return new Intl.DateTimeFormat("zh-CN", {
    month: "long",
    day: "numeric",
    weekday: "short",
  }).format(date);
}

function choiceFromPreset(preset: (typeof DRINKS)[number]): DrinkChoice {
  return {
    id: preset.id,
    name: preset.names.zh,
    caffeineMg: preset.caffeineMg,
    volumeMl: preset.volumeMl,
  };
}

function roundMg(value: number) {
  return Math.max(0, Math.round(value));
}

export function MobileCaffeineApp() {
  const [tab, setTab] = useState<MobileTab>("today");
  const [records, setRecords] = useState<CaffeineIntake[]>([]);
  const [profile, setProfile] = useState<MobileProfile>(DEFAULT_PROFILE);
  const [theme, setTheme] = useState<MobileTheme>(DEFAULT_THEME);
  const [selectedDrink, setSelectedDrink] = useState<DrinkChoice>(
    choiceFromPreset(DEFAULT_DRINK),
  );
  const [pickerOpen, setPickerOpen] = useState(false);
  const [hydrated, setHydrated] = useState(false);
  const [now, setNow] = useState(() => new Date(2000, 0, 1, 12));
  const [deleted, setDeleted] = useState<DeletedRecord | null>(null);
  const [announcement, setAnnouncement] = useState<string | null>(null);
  const [customName, setCustomName] = useState("");
  const [customMg, setCustomMg] = useState("80");
  const [bedtimeDraft, setBedtimeDraft] = useState(DEFAULT_PROFILE.bedtime);
  const [weightDraft, setWeightDraft] = useState("");

  useEffect(() => {
    let stored: Partial<MobileState> = {};
    try {
      stored = JSON.parse(localStorage.getItem(STORAGE_KEY) || "{}");
    } catch {
      stored = {};
    }
    const frame = window.requestAnimationFrame(() => {
      if (Array.isArray(stored.records)) setRecords(stored.records);
      if (isMobileTheme(stored.theme)) setTheme(stored.theme);
      if (stored.profile) {
        const nextProfile = {
          bedtime: stored.profile.bedtime || DEFAULT_PROFILE.bedtime,
          weightKg:
            typeof stored.profile.weightKg === "number"
              ? stored.profile.weightKg
              : null,
        };
        setProfile(nextProfile);
        setBedtimeDraft(nextProfile.bedtime);
        setWeightDraft(nextProfile.weightKg ? String(nextProfile.weightKg) : "");
      }
      setNow(new Date());
      setHydrated(true);
    });
    return () => window.cancelAnimationFrame(frame);
  }, []);

  useEffect(() => {
    if (!hydrated) return;
    localStorage.setItem(
      STORAGE_KEY,
      JSON.stringify({ records, profile, theme } satisfies MobileState),
    );
  }, [hydrated, profile, records, theme]);

  useEffect(() => {
    const timer = window.setInterval(() => setNow(new Date()), 60_000);
    return () => window.clearInterval(timer);
  }, []);

  useEffect(() => {
    if (!announcement) return;
    const timer = window.setTimeout(() => setAnnouncement(null), 3200);
    return () => window.clearTimeout(timer);
  }, [announcement]);

  const todayRecords = useMemo(
    () =>
      records
        .filter((record) => isSameLocalDay(new Date(record.takenAt), now))
        .sort(
          (a, b) =>
            new Date(b.takenAt).getTime() - new Date(a.takenAt).getTime(),
        ),
    [now, records],
  );
  const bedtime = useMemo(
    () => nextBedtime(profile.bedtime, now),
    [now, profile.bedtime],
  );
  const previewRecord = useMemo<CaffeineIntake>(
    () => ({
      id: "preview",
      drinkId: selectedDrink.id,
      name: selectedDrink.name,
      caffeineMg: selectedDrink.caffeineMg,
      volumeMl: selectedDrink.volumeMl,
      takenAt: now.toISOString(),
    }),
    [now, selectedDrink],
  );
  const afterRecords = useMemo(
    () => [...todayRecords, previewRecord],
    [previewRecord, todayRecords],
  );
  const afterTotal = useMemo(() => totalCaffeine(afterRecords), [afterRecords]);
  const bedtimeEstimate = useMemo(
    () => estimateRemaining(afterRecords, bedtime),
    [afterRecords, bedtime],
  );
  const currentEstimate = useMemo(
    () => estimateRemaining(todayRecords, now),
    [now, todayRecords],
  );
  const cutoff = useMemo(
    () => cutoffForDose(bedtime, selectedDrink.caffeineMg),
    [bedtime, selectedDrink.caffeineMg],
  );
  const dailyStatus = dailyCaffeineStatus(afterTotal);
  const reachesSingleDose = reachesSingleDoseReference(
    selectedDrink.caffeineMg,
  );
  const progress = Math.min(100, (afterTotal / DAILY_REFERENCE_MG) * 100);
  const isPastTypicalCutoff = now.getTime() > cutoff.typical.getTime();
  const decision =
    dailyStatus === "reached"
      ? {
          title: "今天建议先停一停",
          body: "记录后会达到每日参考量，可以考虑换成无因饮品。",
          tone: "stop",
        }
      : reachesSingleDose
        ? {
            title: "这杯剂量偏高",
            body: "这杯达到单次 200 mg 参考量，建议拆分或换成小杯。",
            tone: "caution",
          }
        : dailyStatus === "approaching"
          ? {
              title: "今天更适合小杯",
              body: "记录后会接近每日 400 mg 参考量，预警不会阻止真实记录。",
              tone: "caution",
            }
          : isPastTypicalCutoff || bedtimeEstimate.slow >= 50
        ? {
            title: "可以喝，但建议小杯",
            body: "较慢代谢情况下，今晚可能仍有明显残留。",
            tone: "caution",
          }
        : {
            title: "现在可以喝",
            body: "按当前记录与睡眠时间，这杯仍在参考范围内。",
            tone: "clear",
          };

  function recordDrink() {
    const record: CaffeineIntake = {
      ...previewRecord,
      id: createId(),
      takenAt: new Date().toISOString(),
    };
    setRecords((current) => [...current, record]);
    setNow(new Date());
    setAnnouncement(`已记录 ${selectedDrink.name} · ${selectedDrink.caffeineMg} mg`);
  }

  function deleteRecord(record: CaffeineIntake) {
    setRecords((current) => {
      const index = current.findIndex((item) => item.id === record.id);
      setDeleted({ record, index: Math.max(0, index) });
      return current.filter((item) => item.id !== record.id);
    });
    setAnnouncement("记录已删除");
  }

  function undoDelete() {
    if (!deleted) return;
    setRecords((current) => {
      const next = [...current];
      next.splice(deleted.index, 0, deleted.record);
      return next;
    });
    setDeleted(null);
    setAnnouncement("已恢复记录");
  }

  function addCustomDrink(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const mg = Math.min(1000, Math.max(1, Math.round(Number(customMg))));
    const name = customName.trim();
    if (!name || !Number.isFinite(mg)) return;
    setSelectedDrink({
      id: `custom-${name.toLowerCase().replace(/\s+/g, "-")}`,
      name,
      caffeineMg: mg,
      volumeMl: null,
    });
    setPickerOpen(false);
  }

  function saveProfile(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const weight = Number(weightDraft);
    setProfile({
      bedtime: bedtimeDraft || DEFAULT_PROFILE.bedtime,
      weightKg:
        Number.isFinite(weight) && weight >= 30 && weight <= 300
          ? Math.round(weight * 10) / 10
          : null,
    });
    setAnnouncement("资料已保存在本机");
  }

  function chooseTheme(nextTheme: MobileTheme, name: string) {
    setTheme(nextTheme);
    setAnnouncement(`已切换至${name}`);
  }

  return (
    <main className="mobile-preview-page" data-theme={theme}>
      <section className="mobile-app" aria-label="Caffeine Calculator 移动端">
        {tab === "today" && (
          <div className="mobile-screen mobile-today">
            <header className="mobile-header">
              <div>
                <p>今天</p>
                <strong>{formatDate(now)}</strong>
              </div>
              <button
                className="mobile-profile-button"
                type="button"
                onClick={() => setTab("profile")}
                aria-label="打开个人资料"
              >
                <span aria-hidden="true" />
              </button>
            </header>

            <button
              className="selected-drink"
              type="button"
              onClick={() => setPickerOpen(true)}
            >
              <span className="cup-symbol" aria-hidden="true">
                ◡
              </span>
              <span>
                <small>准备记录</small>
                <strong>
                  {selectedDrink.name} · {selectedDrink.caffeineMg} mg
                </strong>
              </span>
              <span className="change-drink">换一杯</span>
            </button>

            <section
              className={`decision-panel decision-panel--${decision.tone}`}
              aria-live="polite"
            >
              <p>
                <span aria-hidden="true" />
                现在的建议
              </p>
              <h1>{decision.title}</h1>
              <strong>
                现在喝，{profile.bedtime} 睡前预计残留{" "}
                {roundMg(bedtimeEstimate.fast)}–
                {roundMg(bedtimeEstimate.slow)} mg
              </strong>
              <small>{decision.body}</small>
            </section>

            <section className="time-window" aria-label="今天的时间窗口">
              <div className="time-window-heading">
                <div>
                  <small>今天的时间窗口</small>
                  <strong>
                    {dailyStatus === "reached"
                      ? "已到每日参考量"
                      : dailyStatus === "approaching"
                        ? "接近每日参考量"
                        : "仍在参考范围"}
                  </strong>
                </div>
                <span>估算范围</span>
              </div>

              <div className="time-rail">
                <i aria-hidden="true" />
                <div className="time-point time-point--now">
                  <span aria-hidden="true" />
                  <p>现在 · 这杯{selectedDrink.name}</p>
                  <strong>{selectedDrink.caffeineMg} mg</strong>
                </div>
                <div className="time-point time-point--cutoff">
                  <span aria-hidden="true" />
                  <p>建议最晚时间</p>
                  <strong>{formatTime(cutoff.typical)}</strong>
                </div>
                <div className="time-point time-point--sleep">
                  <span aria-hidden="true" />
                  <p>计划入睡</p>
                  <strong>{profile.bedtime}</strong>
                </div>
              </div>

              <div className="daily-progress">
                <div>
                  <small>喝完后的今日总量</small>
                  <strong>
                    {roundMg(afterTotal)} / {DAILY_REFERENCE_MG} mg
                  </strong>
                </div>
                <span>
                  <i style={{ width: `${progress}%` }} />
                </span>
              </div>
            </section>

            <div className="mobile-primary-wrap">
              <button
                className="mobile-primary"
                type="button"
                onClick={recordDrink}
              >
                记录这杯
              </button>
              <small>记录前看到的是模拟结果，确认后才会保存。</small>
            </div>
          </div>
        )}

        {tab === "history" && (
          <div className="mobile-screen secondary-screen">
            <header className="section-mobile-header">
              <p>今日记录</p>
              <h1>
                {todayRecords.length} 杯 · {roundMg(totalCaffeine(todayRecords))} mg
              </h1>
              <span>
                现在预计剩余约 {roundMg(currentEstimate.typical)} mg
              </span>
            </header>
            {todayRecords.length === 0 ? (
              <div className="mobile-empty">
                <span aria-hidden="true">○</span>
                <h2>今天还没有记录</h2>
                <p>回到“今天”，先查看下一杯对睡前的可能影响。</p>
                <button type="button" onClick={() => setTab("today")}>
                  去看看下一杯
                </button>
              </div>
            ) : (
              <ul className="mobile-record-list">
                {todayRecords.map((record) => (
                  <li key={record.id}>
                    <time>{formatTime(new Date(record.takenAt))}</time>
                    <span>
                      <strong>{record.name}</strong>
                      <small>
                        {record.caffeineMg} mg
                        {record.volumeMl ? ` · ${record.volumeMl} ml` : ""}
                      </small>
                    </span>
                    <button
                      type="button"
                      onClick={() => deleteRecord(record)}
                      aria-label={`删除 ${record.name}`}
                    >
                      删除
                    </button>
                  </li>
                ))}
              </ul>
            )}
          </div>
        )}

        {tab === "profile" && (
          <div className="mobile-screen secondary-screen">
            <header className="section-mobile-header">
              <p>我的</p>
              <h1>资料与外观</h1>
              <span>偏好只保存在当前设备，不需要登录。</span>
            </header>
            <section
              className="mobile-theme-picker"
              aria-labelledby="mobile-theme-title"
            >
              <header>
                <div>
                  <p>外观</p>
                  <h2 id="mobile-theme-title">选择你的节奏</h2>
                </div>
                <small>即时生效</small>
              </header>
              <div className="mobile-theme-options" role="radiogroup">
                {THEMES.map((option) => (
                  <button
                    key={option.id}
                    type="button"
                    role="radio"
                    aria-checked={theme === option.id}
                    className={theme === option.id ? "selected" : ""}
                    onClick={() => chooseTheme(option.id, option.name)}
                  >
                    <span className="theme-swatches" aria-hidden="true">
                      {option.swatches.map((swatch) => (
                        <i key={swatch} style={{ background: swatch }} />
                      ))}
                    </span>
                    <span>
                      <strong>{option.name}</strong>
                      <small>{option.description}</small>
                    </span>
                    <i className="theme-check" aria-hidden="true">
                      {theme === option.id ? "✓" : ""}
                    </i>
                  </button>
                ))}
              </div>
            </section>
            <form className="mobile-profile-form" onSubmit={saveProfile}>
              <label>
                <span>通常几点睡</span>
                <input
                  type="time"
                  value={bedtimeDraft}
                  onChange={(event) => setBedtimeDraft(event.target.value)}
                />
              </label>
              <label>
                <span>体重（可选）</span>
                <div>
                  <input
                    type="number"
                    min="30"
                    max="300"
                    step="0.1"
                    inputMode="decimal"
                    value={weightDraft}
                    placeholder="例如 60"
                    onChange={(event) => setWeightDraft(event.target.value)}
                  />
                  <small>kg</small>
                </div>
              </label>
              <p>
                体重只用于 mg/kg 剂量参考。孕期、哺乳期、未成年人或使用相关药物者，请咨询专业人员。
              </p>
              <button className="mobile-primary" type="submit">
                保存资料
              </button>
            </form>
          </div>
        )}

        <nav className="mobile-tabbar" aria-label="移动端主导航">
          <button
            type="button"
            className={tab === "today" ? "active" : ""}
            onClick={() => setTab("today")}
          >
            <span aria-hidden="true">◷</span>
            今天
          </button>
          <button
            type="button"
            className={tab === "history" ? "active" : ""}
            onClick={() => setTab("history")}
          >
            <span aria-hidden="true">≡</span>
            记录
          </button>
          <button
            type="button"
            className={tab === "profile" ? "active" : ""}
            onClick={() => setTab("profile")}
          >
            <span aria-hidden="true">○</span>
            我的
          </button>
        </nav>

        {pickerOpen && (
          <div
            className="mobile-sheet-backdrop"
            role="presentation"
            onMouseDown={(event) => {
              if (event.target === event.currentTarget) setPickerOpen(false);
            }}
          >
            <section
              className="mobile-sheet"
              role="dialog"
              aria-modal="true"
              aria-labelledby="drink-picker-title"
            >
              <div className="sheet-handle" aria-hidden="true" />
              <header>
                <div>
                  <small>下一杯</small>
                  <h2 id="drink-picker-title">选择饮品</h2>
                </div>
                <button type="button" onClick={() => setPickerOpen(false)}>
                  完成
                </button>
              </header>
              <div className="drink-options">
                {DRINKS.map((drink) => (
                  <button
                    key={drink.id}
                    type="button"
                    className={selectedDrink.id === drink.id ? "selected" : ""}
                    onClick={() => {
                      setSelectedDrink(choiceFromPreset(drink));
                      setPickerOpen(false);
                    }}
                  >
                    <span>{drink.names.zh}</span>
                    <strong>{drink.caffeineMg} mg</strong>
                  </button>
                ))}
              </div>
              <form className="custom-drink" onSubmit={addCustomDrink}>
                <p>自定义饮品</p>
                <div>
                  <input
                    value={customName}
                    onChange={(event) => setCustomName(event.target.value)}
                    placeholder="饮品名称"
                    aria-label="自定义饮品名称"
                  />
                  <label>
                    <input
                      type="number"
                      min="1"
                      max="1000"
                      inputMode="numeric"
                      value={customMg}
                      onChange={(event) => setCustomMg(event.target.value)}
                      aria-label="咖啡因毫克数"
                    />
                    <span>mg</span>
                  </label>
                  <button type="submit">使用</button>
                </div>
              </form>
            </section>
          </div>
        )}

        {announcement && (
          <div className="mobile-toast" role="status">
            <span>{announcement}</span>
            {deleted && (
              <button type="button" onClick={undoDelete}>
                撤销
              </button>
            )}
          </div>
        )}
      </section>
    </main>
  );
}
