"use client";

import {
  FormEvent,
  useCallback,
  useEffect,
  useMemo,
  useRef,
  useState,
} from "react";
import {
  BEDTIME_REFERENCE_MG,
  CaffeineIntake,
  DAILY_REFERENCE_MG,
  clampCaffeineMg,
  clampVolumeMl,
  cutoffForDose,
  dailyCaffeineStatus,
  dailyReferenceProgress,
  dosePerKg,
  estimateRemaining,
  isSameLocalDay,
  makeCurve,
  nextBedtime,
  reachesSingleDoseReference,
  startOfLocalDay,
  toLocalDateTimeValue,
  totalCaffeine,
} from "@/lib/caffeine";
import {
  COPY,
  CopyKey,
  DRINKS,
  Language,
  detectLanguage,
} from "@/lib/content";

type Profile = {
  bedtime: string;
  weightKg: number | null;
  reminderEnabled: boolean;
};

type StoredState = {
  records: CaffeineIntake[];
  profile: Profile;
  favoriteIds: string[];
  language: Language;
};

type DeletedRecord = {
  record: CaffeineIntake;
  index: number;
};

type BeforeInstallPromptEvent = Event & {
  prompt: () => Promise<void>;
  userChoice: Promise<{ outcome: "accepted" | "dismissed" }>;
};

const STORAGE_KEY = "caffeine-rhythm-state-v1";
const DEFAULT_PROFILE: Profile = {
  bedtime: "23:00",
  weightKg: null,
  reminderEnabled: false,
};
const DEFAULT_FAVORITES = ["brewed-coffee", "green-tea", "latte"];
const LOCALES: Record<Language, string> = {
  zh: "zh-CN",
  en: "en-US",
  ja: "ja-JP",
};

function createId() {
  if (typeof crypto !== "undefined" && "randomUUID" in crypto) {
    return crypto.randomUUID();
  }
  return `${Date.now()}-${Math.random().toString(16).slice(2)}`;
}

function roundMg(value: number) {
  return Math.max(0, Math.round(value));
}

function formatDecimal(value: number, language: Language, digits = 1) {
  return new Intl.NumberFormat(LOCALES[language], {
    maximumFractionDigits: digits,
    minimumFractionDigits: digits,
  }).format(value);
}

function formatTime(date: Date, language: Language) {
  return new Intl.DateTimeFormat(LOCALES[language], {
    hour: "2-digit",
    minute: "2-digit",
    hour12: false,
  }).format(date);
}

function formatShortDateTime(date: Date, language: Language) {
  return new Intl.DateTimeFormat(LOCALES[language], {
    month: "short",
    day: "numeric",
    hour: "2-digit",
    minute: "2-digit",
    hour12: false,
  }).format(date);
}

function getSelectedPreset(id: string) {
  return DRINKS.find((drink) => drink.id === id) ?? DRINKS[0];
}

export function CaffeineApp() {
  const [language, setLanguage] = useState<Language>("zh");
  const [records, setRecords] = useState<CaffeineIntake[]>([]);
  const [profile, setProfile] = useState<Profile>(DEFAULT_PROFILE);
  const [favoriteIds, setFavoriteIds] =
    useState<string[]>(DEFAULT_FAVORITES);
  const [hydrated, setHydrated] = useState(false);
  // Server and browser can use different timezones. Start from identical local
  // date parts so the time-based chart hydrates deterministically, then replace
  // it with the browser's real clock in the mount effect below.
  const [now, setNow] = useState(
    () => new Date(2000, 0, 1, 12, 0, 0, 0),
  );

  const [selectedDrinkId, setSelectedDrinkId] =
    useState<string>("brewed-coffee");
  const selectedPreset = getSelectedPreset(selectedDrinkId);
  const [drinkName, setDrinkName] = useState(selectedPreset.names.zh);
  const [caffeineMg, setCaffeineMg] = useState(selectedPreset.caffeineMg);
  const [volumeMl, setVolumeMl] = useState<number | null>(
    selectedPreset.volumeMl,
  );
  // Keep the server-rendered field timezone-neutral. The browser fills this
  // with its own local time after hydration.
  const [takenAt, setTakenAt] = useState("");
  const [editingId, setEditingId] = useState<string | null>(null);
  const [formError, setFormError] = useState<string | null>(null);
  const [deletedRecord, setDeletedRecord] =
    useState<DeletedRecord | null>(null);

  const [profileOpen, setProfileOpen] = useState(false);
  const [scienceOpen, setScienceOpen] = useState(false);
  const [weightDraft, setWeightDraft] = useState("");
  const [bedtimeDraft, setBedtimeDraft] = useState(DEFAULT_PROFILE.bedtime);
  const [profileMessage, setProfileMessage] = useState<string | null>(null);
  const [reminderMessage, setReminderMessage] = useState<string | null>(null);
  const [installPrompt, setInstallPrompt] =
    useState<BeforeInstallPromptEvent | null>(null);
  const [installMessage, setInstallMessage] = useState<string | null>(null);
  const reminderTimer = useRef<ReturnType<typeof setTimeout> | null>(null);

  const copy = COPY[language];
  const t = useCallback(
    (key: CopyKey) => copy[key],
    [copy],
  );

  useEffect(() => {
    const detected = detectLanguage(navigator.language || "en");
    let stored: Partial<StoredState> = {};
    try {
      stored = JSON.parse(localStorage.getItem(STORAGE_KEY) || "{}");
    } catch {
      stored = {};
    }

    const initialLanguage = stored.language || detected;
    const hydrationFrame = window.requestAnimationFrame(() => {
      const localNow = new Date();
      setLanguage(initialLanguage);
      setDrinkName(getSelectedPreset("brewed-coffee").names[initialLanguage]);
      setNow(localNow);
      setTakenAt((current) => current || toLocalDateTimeValue(localNow));
      if (Array.isArray(stored.records)) setRecords(stored.records);
      if (stored.profile) {
        setProfile({
          bedtime: stored.profile.bedtime || DEFAULT_PROFILE.bedtime,
          weightKg:
            typeof stored.profile.weightKg === "number"
              ? stored.profile.weightKg
              : null,
          reminderEnabled: Boolean(stored.profile.reminderEnabled),
        });
      }
      if (Array.isArray(stored.favoriteIds)) {
        setFavoriteIds(stored.favoriteIds);
      }
      setHydrated(true);
    });

    if ("serviceWorker" in navigator) {
      navigator.serviceWorker.register("/sw.js").catch(() => undefined);
    }

    const handleInstallPrompt = (event: Event) => {
      event.preventDefault();
      setInstallPrompt(event as BeforeInstallPromptEvent);
    };
    window.addEventListener("beforeinstallprompt", handleInstallPrompt);
    return () => {
      window.cancelAnimationFrame(hydrationFrame);
      window.removeEventListener("beforeinstallprompt", handleInstallPrompt);
    };
  }, []);

  useEffect(() => {
    if (!hydrated) return;
    const state: StoredState = {
      records,
      profile,
      favoriteIds,
      language,
    };
    localStorage.setItem(STORAGE_KEY, JSON.stringify(state));
    document.documentElement.lang = language === "zh" ? "zh-CN" : language;
  }, [favoriteIds, hydrated, language, profile, records]);

  useEffect(() => {
    const interval = window.setInterval(() => setNow(new Date()), 60_000);
    return () => window.clearInterval(interval);
  }, []);

  useEffect(() => {
    const closeOnEscape = (event: KeyboardEvent) => {
      if (event.key !== "Escape") return;
      setProfileOpen(false);
      setScienceOpen(false);
    };
    window.addEventListener("keydown", closeOnEscape);
    return () => window.removeEventListener("keydown", closeOnEscape);
  }, []);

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

  const chronologicalToday = useMemo(
    () => [...todayRecords].reverse(),
    [todayRecords],
  );
  const bedtimeDate = useMemo(
    () => nextBedtime(profile.bedtime, now),
    [now, profile.bedtime],
  );
  const remainingNow = useMemo(
    () => estimateRemaining(chronologicalToday, now),
    [chronologicalToday, now],
  );
  const remainingAtBedtime = useMemo(
    () => estimateRemaining(chronologicalToday, bedtimeDate),
    [bedtimeDate, chronologicalToday],
  );
  const todayTotal = useMemo(
    () => totalCaffeine(chronologicalToday),
    [chronologicalToday],
  );
  const dailyStatus = dailyCaffeineStatus(todayTotal);
  const dailyProgress = dailyReferenceProgress(todayTotal);
  const singleDoseWarning = reachesSingleDoseReference(caffeineMg);
  const perKg = useMemo(
    () => dosePerKg(todayTotal, profile.weightKg),
    [profile.weightKg, todayTotal],
  );
  const selectedCutoff = useMemo(
    () => cutoffForDose(bedtimeDate, caffeineMg),
    [bedtimeDate, caffeineMg],
  );

  const curveEnd = useMemo(() => {
    const end = new Date(bedtimeDate);
    end.setHours(end.getHours() + 2);
    return end;
  }, [bedtimeDate]);
  const curve = useMemo(
    () =>
      makeCurve(
        chronologicalToday,
        startOfLocalDay(now),
        curveEnd,
        30,
      ),
    [chronologicalToday, curveEnd, now],
  );

  const favorites = useMemo(
    () =>
      favoriteIds
        .map((id) => DRINKS.find((drink) => drink.id === id))
        .filter((drink): drink is (typeof DRINKS)[number] => Boolean(drink)),
    [favoriteIds],
  );

  const scheduleReminder = useCallback(
    (enabled: boolean, baseNow = new Date()) => {
      if (reminderTimer.current) {
        clearTimeout(reminderTimer.current);
        reminderTimer.current = null;
      }
      if (!enabled || typeof Notification === "undefined") return;

      let reminderAt = cutoffForDose(
        nextBedtime(profile.bedtime, baseNow),
        100,
      ).typical;
      if (reminderAt.getTime() <= baseNow.getTime()) {
        const tomorrow = new Date(baseNow);
        tomorrow.setDate(tomorrow.getDate() + 1);
        reminderAt = cutoffForDose(
          nextBedtime(profile.bedtime, tomorrow),
          100,
        ).typical;
      }

      const delay = reminderAt.getTime() - baseNow.getTime();
      if (delay > 2_147_000_000) return;
      reminderTimer.current = setTimeout(async () => {
        const title = COPY[language].brand;
        const body =
          language === "zh"
            ? "已到今天的咖啡因参考截止时间。"
            : language === "ja"
              ? "今日のカフェイン参考最終時刻です。"
              : "You’ve reached today’s reference caffeine cutoff.";
        try {
          const registration = await navigator.serviceWorker?.ready;
          if (registration) {
            await registration.showNotification(title, {
              body,
              icon: "/icon-192.png",
              badge: "/icon-192.png",
            });
          } else {
            new Notification(title, { body, icon: "/icon-192.png" });
          }
        } catch {
          // The visible cutoff remains available if notifications fail.
        }
      }, delay);
    },
    [language, profile.bedtime],
  );

  useEffect(() => {
    if (!hydrated) return;
    scheduleReminder(profile.reminderEnabled);
    return () => {
      if (reminderTimer.current) clearTimeout(reminderTimer.current);
    };
  }, [hydrated, profile.reminderEnabled, scheduleReminder]);

  function selectPreset(id: string) {
    setSelectedDrinkId(id);
    if (id === "custom") {
      setDrinkName("");
      setCaffeineMg(0);
      setVolumeMl(null);
      return;
    }
    const preset = getSelectedPreset(id);
    setDrinkName(preset.names[language]);
    setCaffeineMg(preset.caffeineMg);
    setVolumeMl(preset.volumeMl);
  }

  function resetForm() {
    const preset = getSelectedPreset("brewed-coffee");
    setSelectedDrinkId(preset.id);
    setDrinkName(preset.names[language]);
    setCaffeineMg(preset.caffeineMg);
    setVolumeMl(preset.volumeMl);
    setTakenAt(toLocalDateTimeValue(new Date()));
    setEditingId(null);
    setFormError(null);
  }

  function submitDrink(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const parsedDate = new Date(takenAt);
    const cleanName = drinkName.trim();
    const cleanMg = clampCaffeineMg(Number(caffeineMg));
    const cleanVolume = clampVolumeMl(
      volumeMl === null ? null : Number(volumeMl),
    );

    if (
      !cleanName ||
      cleanMg <= 0 ||
      Number.isNaN(parsedDate.getTime())
    ) {
      setFormError(t("invalidForm"));
      return;
    }
    if (parsedDate.getTime() > Date.now() + 5 * 60 * 1000) {
      setFormError(t("futureTime"));
      return;
    }

    if (editingId) {
      setRecords((current) =>
        current.map((record) =>
          record.id === editingId
            ? {
                ...record,
                drinkId: selectedDrinkId,
                name: cleanName,
                caffeineMg: cleanMg,
                volumeMl: cleanVolume,
                takenAt: parsedDate.toISOString(),
              }
            : record,
        ),
      );
    } else {
      setRecords((current) => [
        ...current,
        {
          id: createId(),
          drinkId: selectedDrinkId,
          name: cleanName,
          caffeineMg: cleanMg,
          volumeMl: cleanVolume,
          takenAt: parsedDate.toISOString(),
        },
      ]);
    }

    setNow(new Date());
    resetForm();
  }

  function quickAdd(drinkId: string) {
    const preset = getSelectedPreset(drinkId);
    setRecords((current) => [
      ...current,
      {
        id: createId(),
        drinkId: preset.id,
        name: preset.names[language],
        caffeineMg: preset.caffeineMg,
        volumeMl: preset.volumeMl,
        takenAt: new Date().toISOString(),
      },
    ]);
    setNow(new Date());
  }

  function editRecord(record: CaffeineIntake) {
    setSelectedDrinkId(record.drinkId);
    setDrinkName(record.name);
    setCaffeineMg(record.caffeineMg);
    setVolumeMl(record.volumeMl);
    setTakenAt(toLocalDateTimeValue(new Date(record.takenAt)));
    setEditingId(record.id);
    setFormError(null);
    document.getElementById("drink-form")?.scrollIntoView({
      behavior: "smooth",
      block: "center",
    });
  }

  function deleteRecord(record: CaffeineIntake) {
    setRecords((current) => {
      const index = current.findIndex((item) => item.id === record.id);
      setDeletedRecord({ record, index: Math.max(0, index) });
      return current.filter((item) => item.id !== record.id);
    });
  }

  function undoDelete() {
    if (!deletedRecord) return;
    setRecords((current) => {
      const next = [...current];
      next.splice(deletedRecord.index, 0, deletedRecord.record);
      return next;
    });
    setDeletedRecord(null);
  }

  function toggleFavorite() {
    if (selectedDrinkId === "custom") return;
    setFavoriteIds((current) =>
      current.includes(selectedDrinkId)
        ? current.filter((id) => id !== selectedDrinkId)
        : [...current, selectedDrinkId],
    );
  }

  function openProfile() {
    setWeightDraft(profile.weightKg ? String(profile.weightKg) : "");
    setBedtimeDraft(profile.bedtime);
    setProfileMessage(null);
    setReminderMessage(null);
    setProfileOpen(true);
  }

  function saveProfile(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const weight = Number(weightDraft);
    if (!Number.isFinite(weight) || weight < 30 || weight > 300) {
      setProfileMessage(t("weightRequired"));
      return;
    }
    setProfile((current) => ({
      ...current,
      weightKg: Math.round(weight * 10) / 10,
      bedtime: bedtimeDraft || DEFAULT_PROFILE.bedtime,
    }));
    setProfileMessage(t("profileSaved"));
  }

  function clearProfile() {
    setWeightDraft("");
    setProfile((current) => ({ ...current, weightKg: null }));
    setProfileMessage(null);
  }

  async function toggleReminder() {
    if (profile.reminderEnabled) {
      setProfile((current) => ({ ...current, reminderEnabled: false }));
      setReminderMessage(null);
      return;
    }
    if (typeof Notification === "undefined") {
      setReminderMessage(t("reminderUnsupported"));
      return;
    }
    const permission = await Notification.requestPermission();
    if (permission !== "granted") {
      setReminderMessage(t("reminderDenied"));
      return;
    }
    setProfile((current) => ({ ...current, reminderEnabled: true }));
    setReminderMessage(t("reminderReady"));
    scheduleReminder(true);
  }

  async function installApp() {
    if (installPrompt) {
      await installPrompt.prompt();
      const choice = await installPrompt.userChoice;
      if (choice.outcome === "accepted") setInstallPrompt(null);
      return;
    }
    setInstallMessage(t("installIos"));
  }

  function scrollToForm() {
    document.getElementById("drink-form")?.scrollIntoView({
      behavior: "smooth",
      block: "center",
    });
  }

  const favoriteSelected =
    selectedDrinkId !== "custom" && favoriteIds.includes(selectedDrinkId);
  const isIos =
    hydrated &&
    /iphone|ipad|ipod/i.test(navigator.userAgent) &&
    !("standalone" in navigator && Boolean(navigator.standalone));
  const showInstall = Boolean(installPrompt) || isIos;

  return (
    <main className="app-shell">
      <header className="topbar">
        <button className="brand-lockup" type="button" onClick={() => window.scrollTo({ top: 0, behavior: "smooth" })}>
          <span className="brand-mark" aria-hidden="true">
            C
          </span>
          <span>
            <strong>{t("brand")}</strong>
            <small>{t("beta")}</small>
          </span>
        </button>

        <nav className="top-actions" aria-label="Product">
          <button
            className="text-button"
            type="button"
            onClick={() => setScienceOpen(true)}
          >
            {t("navScience")}
          </button>
          {showInstall && (
            <button className="text-button" type="button" onClick={installApp}>
              {t("install")}
            </button>
          )}
          <label className="language-control">
            <span className="sr-only">{t("language")}</span>
            <select
              value={language}
              onChange={(event) => {
                const nextLanguage = event.target.value as Language;
                setLanguage(nextLanguage);
                if (!editingId && selectedDrinkId !== "custom") {
                  const preset = getSelectedPreset(selectedDrinkId);
                  setDrinkName(preset.names[nextLanguage]);
                }
              }}
            >
              <option value="zh">中文</option>
              <option value="en">EN</option>
              <option value="ja">日本語</option>
            </select>
          </label>
          <button className="profile-button" type="button" onClick={openProfile}>
            <span aria-hidden="true">{profile.weightKg ? "✓" : "+"}</span>
            {t("profile")}
          </button>
        </nav>
      </header>

      <div className="intro-row">
        <div>
          <p className="eyebrow">{t("navToday")}</p>
          <h1>{t("tagline")}</h1>
        </div>
        <button className="primary-button intro-action" type="button" onClick={scrollToForm}>
          <span aria-hidden="true">＋</span>
          {t("addDrink")}
        </button>
      </div>

      <div className="workspace">
        <section className="results-column" aria-label={t("navToday")}>
          <article className="hero-card">
            <div className="estimate-heading">
              <span className="status-pill">
                {profile.weightKg ? t("doseProfile") : t("basicEstimate")}
              </span>
              <span className="local-note">{t("localOnly")}</span>
            </div>

            {todayRecords.length === 0 ? (
              <div className="empty-hero">
                <span className="empty-orbit" aria-hidden="true">
                  <i />
                </span>
                <div>
                  <h2>{t("noIntake")}</h2>
                  <p>{t("noIntakeBody")}</p>
                </div>
                <button className="primary-button" type="button" onClick={scrollToForm}>
                  {t("startFirst")}
                </button>
              </div>
            ) : (
              <>
                <div className="main-result">
                  <div>
                    <p>{t("remainingNow")}</p>
                    <div className="main-number">
                      <strong>{roundMg(remainingNow.typical)}</strong>
                      <span>{t("mg")}</span>
                    </div>
                  </div>
                  <div className="range-block">
                    <span>{t("possibleRange")}</span>
                    <strong>
                      {roundMg(remainingNow.fast)}–{roundMg(remainingNow.slow)}{" "}
                      {t("mg")}
                    </strong>
                    <small>{t("estimateNote")}</small>
                  </div>
                </div>

                <div className="metric-grid">
                  <div className="metric">
                    <span>{t("atBedtime")}</span>
                    <strong>{roundMg(remainingAtBedtime.typical)} {t("mg")}</strong>
                    <small>
                      {roundMg(remainingAtBedtime.fast)}–
                      {roundMg(remainingAtBedtime.slow)} {t("mg")}
                    </small>
                  </div>
                  <div className="metric">
                    <span>{t("todayTotal")}</span>
                    <strong>{roundMg(todayTotal)} {t("mg")}</strong>
                    <small>
                      {perKg !== null
                        ? `${formatDecimal(perKg, language)} ${t("perKg")}`
                        : t("basicEstimate")}
                    </small>
                  </div>
                  <div className="metric accent-metric">
                    <span>{t("cutoff")}</span>
                    <strong>{formatTime(selectedCutoff.typical, language)}</strong>
                    <small>
                      {t("cutoffRange")} {formatTime(selectedCutoff.slow, language)}
                    </small>
                  </div>
                </div>

                <div
                  className={`daily-reference daily-reference--${dailyStatus}`}
                  aria-live="polite"
                >
                  <div className="daily-reference-heading">
                    <span>{t("dailyReferenceTitle")}</span>
                    <strong>
                      {roundMg(todayTotal)}
                      <small>
                        {" "}/ {DAILY_REFERENCE_MG} {t("mg")}
                      </small>
                    </strong>
                  </div>
                  <div
                    className="daily-reference-track"
                    role="progressbar"
                    aria-label={t("dailyReferenceTitle")}
                    aria-valuemin={0}
                    aria-valuemax={DAILY_REFERENCE_MG}
                    aria-valuenow={roundMg(todayTotal)}
                  >
                    <i style={{ width: `${dailyProgress}%` }} />
                  </div>
                  <p>
                    {dailyStatus === "reached"
                      ? t("dailyReached")
                      : dailyStatus === "approaching"
                        ? t("dailyApproaching")
                        : t("dailyBelow")}
                  </p>
                  <small>{t("dailyReferenceBasis")}</small>
                </div>
              </>
            )}
          </article>

          <article className="chart-card">
            <div className="section-heading">
              <div>
                <h2>{t("timelineTitle")}</h2>
                <p>{t("timelineSubtitle")}</p>
              </div>
              <span className="bedtime-chip">
                {t("bedtime")} {formatTime(bedtimeDate, language)}
              </span>
            </div>
            <CaffeineCurve
              points={curve}
              intakes={chronologicalToday}
              now={now}
              bedtime={bedtimeDate}
              language={language}
              labels={{
                now: t("now"),
                bedtime: t("bedtime"),
                reference: t("referenceLine"),
                mg: t("mg"),
              }}
            />
          </article>

          <article className="records-card">
            <div className="section-heading">
              <div>
                <h2>{t("recordsTitle")}</h2>
                <p>
                  {todayRecords.length} {t("recordsCount")}
                </p>
              </div>
            </div>
            {todayRecords.length === 0 ? (
              <p className="records-empty">{t("emptyRecords")}</p>
            ) : (
              <ol className="records-list">
                {todayRecords.map((record) => (
                  <li key={record.id}>
                    <div className="record-time">
                      {formatTime(new Date(record.takenAt), language)}
                    </div>
                    <div className="record-body">
                      <strong>{record.name}</strong>
                      <span>
                        {record.caffeineMg} {t("mg")}
                        {record.volumeMl
                          ? ` · ${record.volumeMl} ${t("ml")}`
                          : ""}
                      </span>
                    </div>
                    <div className="record-actions">
                      <button type="button" onClick={() => editRecord(record)}>
                        {t("edit")}
                      </button>
                      <button
                        className="danger-action"
                        type="button"
                        onClick={() => deleteRecord(record)}
                      >
                        {t("delete")}
                      </button>
                    </div>
                  </li>
                ))}
              </ol>
            )}
          </article>
        </section>

        <aside className="input-column">
          <section className="quick-card">
            <div className="section-heading compact">
              <div>
                <h2>{t("quickTitle")}</h2>
                <p>{t("quickHint")}</p>
              </div>
            </div>
            <div className="quick-grid">
              {favorites.map((drink) => (
                <button
                  type="button"
                  key={drink.id}
                  onClick={() => quickAdd(drink.id)}
                >
                  <span className="quick-plus" aria-hidden="true">＋</span>
                  <strong>{drink.names[language]}</strong>
                  <small>
                    {drink.caffeineMg} {t("mg")}
                  </small>
                </button>
              ))}
            </div>
          </section>

          <section className="form-card" id="drink-form">
            <div className="section-heading compact">
              <div>
                <p className="eyebrow">{editingId ? t("edit") : t("navToday")}</p>
                <h2>{editingId ? t("formEditTitle") : t("formTitle")}</h2>
              </div>
              {editingId && (
                <button className="text-button" type="button" onClick={resetForm}>
                  {t("cancelEdit")}
                </button>
              )}
            </div>

            <form onSubmit={submitDrink}>
              <label className="field">
                <span>{t("drink")}</span>
                <select
                  value={selectedDrinkId}
                  onChange={(event) => selectPreset(event.target.value)}
                >
                  {DRINKS.map((drink) => (
                    <option key={drink.id} value={drink.id}>
                      {drink.names[language]} · {drink.caffeineMg} {t("mg")}
                    </option>
                  ))}
                  <option value="custom">{t("custom")}</option>
                </select>
              </label>

              {selectedDrinkId === "custom" && (
                <label className="field">
                  <span>{t("customName")}</span>
                  <input
                    value={drinkName}
                    onChange={(event) => setDrinkName(event.target.value)}
                    placeholder={t("customNamePlaceholder")}
                    maxLength={48}
                  />
                </label>
              )}

              <div className="two-fields">
                <label className="field">
                  <span>{t("caffeineMg")}</span>
                  <div className="unit-input">
                    <input
                      type="number"
                      inputMode="numeric"
                      min="1"
                      max="1000"
                      value={caffeineMg || ""}
                      onChange={(event) =>
                        setCaffeineMg(Number(event.target.value))
                      }
                    />
                    <span>{t("mg")}</span>
                  </div>
                </label>
                <label className="field">
                  <span>{t("volume")}</span>
                  <div className="unit-input">
                    <input
                      type="number"
                      inputMode="numeric"
                      min="1"
                      max="3000"
                      value={volumeMl ?? ""}
                      onChange={(event) =>
                        setVolumeMl(
                          event.target.value
                            ? Number(event.target.value)
                            : null,
                        )
                      }
                    />
                    <span>{t("ml")}</span>
                  </div>
                </label>
              </div>

              {singleDoseWarning && (
                <div className="single-dose-warning" role="status">
                  <strong>{t("singleDoseTitle")}</strong>
                  <span>{t("singleDoseBody")}</span>
                </div>
              )}

              <label className="field">
                <span>{t("takenAt")}</span>
                <input
                  type="datetime-local"
                  value={takenAt}
                  max={hydrated ? toLocalDateTimeValue(now) : undefined}
                  onInput={(event) => setTakenAt(event.currentTarget.value)}
                />
              </label>

              <div className="live-cutoff">
                <span>{t("cutoff")}</span>
                <strong>{formatTime(selectedCutoff.typical, language)}</strong>
                <small>
                  {roundMg(caffeineMg)} {t("mg")} · {t("cutoffRange")}{" "}
                  {formatTime(selectedCutoff.slow, language)}
                </small>
              </div>

              {selectedDrinkId !== "custom" && (
                <button
                  className="favorite-toggle"
                  type="button"
                  onClick={toggleFavorite}
                  aria-pressed={favoriteSelected}
                >
                  <span aria-hidden="true">{favoriteSelected ? "★" : "☆"}</span>
                  {favoriteSelected
                    ? t("removeFavorite")
                    : t("addFavorite")}
                </button>
              )}

              <p className="form-hint">{t("estimatedDrinkData")}</p>
              {formError && <p className="form-error">{formError}</p>}
              <button className="primary-button form-submit" type="submit">
                {editingId ? t("saveChanges") : t("saveDrink")}
              </button>
            </form>
          </section>

          <button className="science-teaser" type="button" onClick={() => setScienceOpen(true)}>
            <span>
              <strong>{t("scienceTitle")}</strong>
              <small>{t("scienceIntro")}</small>
            </span>
            <span aria-hidden="true">→</span>
          </button>
        </aside>
      </div>

      <footer>
        <span>{t("localOnly")}</span>
        <button type="button" onClick={() => setScienceOpen(true)}>
          {t("navScience")}
        </button>
      </footer>

      {deletedRecord && (
        <div className="toast" role="status">
          <span>{t("deleted")}</span>
          <button type="button" onClick={undoDelete}>
            {t("undo")}
          </button>
        </div>
      )}

      {installMessage && (
        <div className="toast install-toast" role="status">
          <span>{installMessage}</span>
          <button type="button" onClick={() => setInstallMessage(null)}>
            {t("close")}
          </button>
        </div>
      )}

      {profileOpen && (
        <div className="modal-backdrop" role="presentation" onMouseDown={() => setProfileOpen(false)}>
          <section
            className="modal-panel profile-panel"
            role="dialog"
            aria-modal="true"
            aria-labelledby="profile-title"
            onMouseDown={(event) => event.stopPropagation()}
          >
            <div className="modal-heading">
              <div>
                <p className="eyebrow">{t("basicEstimate")}</p>
                <h2 id="profile-title">{t("profileTitle")}</h2>
                <p>{t("profileBody")}</p>
              </div>
              <button
                className="close-button"
                type="button"
                aria-label={t("close")}
                onClick={() => setProfileOpen(false)}
              >
                ×
              </button>
            </div>

            <form onSubmit={saveProfile}>
              <div className="two-fields">
                <label className="field">
                  <span>{t("weight")}</span>
                  <div className="unit-input">
                    <input
                      type="number"
                      inputMode="decimal"
                      min="30"
                      max="300"
                      step="0.1"
                      value={weightDraft}
                      onChange={(event) => setWeightDraft(event.target.value)}
                    />
                    <span>{t("kg")}</span>
                  </div>
                </label>
                <label className="field">
                  <span>{t("sleepTime")}</span>
                  <input
                    type="time"
                    value={bedtimeDraft}
                    onChange={(event) => setBedtimeDraft(event.target.value)}
                  />
                </label>
              </div>
              <p className="form-hint">{t("weightHint")}</p>
              {profileMessage && (
                <p className={profile.weightKg ? "form-success" : "form-error"}>
                  {profileMessage}
                </p>
              )}
              <div className="modal-actions">
                <button className="primary-button" type="submit">
                  {t("saveProfile")}
                </button>
                {profile.weightKg && (
                  <button className="secondary-button" type="button" onClick={clearProfile}>
                    {t("clearProfile")}
                  </button>
                )}
              </div>
            </form>

            <div className="reminder-box">
              <div>
                <strong>{t("reminder")}</strong>
                <p>{t("reminderHint")}</p>
              </div>
              <button
                className={profile.reminderEnabled ? "secondary-button" : "primary-button"}
                type="button"
                onClick={toggleReminder}
              >
                {profile.reminderEnabled
                  ? t("disableReminder")
                  : t("enableReminder")}
              </button>
              {reminderMessage && <small>{reminderMessage}</small>}
            </div>

            <p className="safety-note">{t("specialWarning")}</p>
          </section>
        </div>
      )}

      {scienceOpen && (
        <div className="modal-backdrop" role="presentation" onMouseDown={() => setScienceOpen(false)}>
          <section
            className="modal-panel science-panel"
            role="dialog"
            aria-modal="true"
            aria-labelledby="science-title"
            onMouseDown={(event) => event.stopPropagation()}
          >
            <div className="modal-heading">
              <div>
                <p className="eyebrow">{t("navScience")}</p>
                <h2 id="science-title">{t("scienceTitle")}</h2>
                <p>{t("scienceIntro")}</p>
              </div>
              <button
                className="close-button"
                type="button"
                aria-label={t("close")}
                onClick={() => setScienceOpen(false)}
              >
                ×
              </button>
            </div>

            <div className="science-grid">
              <article>
                <span>01</span>
                <h3>{t("scienceModelTitle")}</h3>
                <p>{t("scienceModelBody")}</p>
                <code>
                  remaining = dose × 0.5<sup>hours ÷ half-life</sup>
                </code>
              </article>
              <article>
                <span>02</span>
                <h3>{t("scienceRangeTitle")}</h3>
                <p>{t("scienceRangeBody")}</p>
              </article>
              <article>
                <span>03</span>
                <h3>{t("scienceWeightTitle")}</h3>
                <p>{t("scienceWeightBody")}</p>
              </article>
              <article>
                <span>04</span>
                <h3>{t("scienceCutoffTitle")}</h3>
                <p>{t("scienceCutoffBody")}</p>
              </article>
            </div>

            <div className="source-links">
              <a href="https://www.efsa.europa.eu/en/topics/topic/caffeine" target="_blank" rel="noreferrer">
                {t("sourceEfsa")} ↗
              </a>
              <a href="https://www.fda.gov/consumers/consumer-updates/spilling-beans-how-much-caffeine-too-much" target="_blank" rel="noreferrer">
                {t("sourceFda")} ↗
              </a>
              <a href="https://pubmed.ncbi.nlm.nih.gov/39377163/" target="_blank" rel="noreferrer">
                {t("sourceSleep")} ↗
              </a>
            </div>
            <p className="safety-note">{t("specialWarning")}</p>
          </section>
        </div>
      )}
    </main>
  );
}

type CurveProps = {
  points: ReturnType<typeof makeCurve>;
  intakes: CaffeineIntake[];
  now: Date;
  bedtime: Date;
  language: Language;
  labels: {
    now: string;
    bedtime: string;
    reference: string;
    mg: string;
  };
};

function CaffeineCurve({
  points,
  intakes,
  now,
  bedtime,
  language,
  labels,
}: CurveProps) {
  const width = 760;
  const height = 238;
  const padding = { left: 44, right: 22, top: 18, bottom: 34 };
  const plotWidth = width - padding.left - padding.right;
  const plotHeight = height - padding.top - padding.bottom;
  const startTime = points[0]?.at.getTime() ?? now.getTime();
  const endTime = points.at(-1)?.at.getTime() ?? now.getTime() + 1;
  const maximum = Math.max(
    100,
    BEDTIME_REFERENCE_MG,
    ...points.map((point) => point.remaining.slow),
  );

  const x = (date: Date) =>
    padding.left +
    ((date.getTime() - startTime) / Math.max(1, endTime - startTime)) *
      plotWidth;
  const y = (value: number) =>
    padding.top + plotHeight - (value / maximum) * plotHeight;

  const linePath = points
    .map(
      (point, index) =>
        `${index === 0 ? "M" : "L"} ${x(point.at).toFixed(2)} ${y(
          point.remaining.typical,
        ).toFixed(2)}`,
    )
    .join(" ");
  const upper = points
    .map(
      (point, index) =>
        `${index === 0 ? "M" : "L"} ${x(point.at).toFixed(2)} ${y(
          point.remaining.slow,
        ).toFixed(2)}`,
    )
    .join(" ");
  const lower = [...points]
    .reverse()
    .map((point) => `L ${x(point.at).toFixed(2)} ${y(point.remaining.fast).toFixed(2)}`)
    .join(" ");
  const areaPath = `${upper} ${lower} Z`;
  const ticks = Array.from({ length: 5 }, (_, index) => {
    const at = new Date(
      startTime + ((endTime - startTime) * index) / 4,
    );
    return { at, x: x(at) };
  });
  const nowX = x(now);
  const bedtimeX = x(bedtime);
  const nowVisible = nowX >= padding.left && nowX <= width - padding.right;
  const bedtimeVisible =
    bedtimeX >= padding.left && bedtimeX <= width - padding.right;

  return (
    <div className="curve-wrap">
      <svg
        className="curve"
        viewBox={`0 0 ${width} ${height}`}
        role="img"
        aria-labelledby="curve-title curve-desc"
      >
        <title id="curve-title">Caffeine estimate over time</title>
        <desc id="curve-desc">
          Estimated caffeine remaining today with a central line and a faster
          to slower possible range.
        </desc>
        <defs>
          <linearGradient id="range-fill" x1="0" y1="0" x2="0" y2="1">
            <stop offset="0%" stopColor="var(--chart-range)" stopOpacity="0.42" />
            <stop offset="100%" stopColor="var(--chart-range)" stopOpacity="0.05" />
          </linearGradient>
        </defs>

        {[0.25, 0.5, 0.75, 1].map((fraction) => (
          <line
            key={fraction}
            className="grid-line"
            x1={padding.left}
            x2={width - padding.right}
            y1={padding.top + plotHeight * (1 - fraction)}
            y2={padding.top + plotHeight * (1 - fraction)}
          />
        ))}

        <line
          className="reference-line"
          x1={padding.left}
          x2={width - padding.right}
          y1={y(BEDTIME_REFERENCE_MG)}
          y2={y(BEDTIME_REFERENCE_MG)}
        />
        <text
          className="reference-label"
          x={width - padding.right}
          y={y(BEDTIME_REFERENCE_MG) - 7}
          textAnchor="end"
        >
          {labels.reference}
        </text>

        {points.length > 0 && <path className="range-area" d={areaPath} />}
        {points.length > 0 && <path className="center-line" d={linePath} />}

        {intakes.map((intake) => {
          const date = new Date(intake.takenAt);
          const cx = x(date);
          if (cx < padding.left || cx > width - padding.right) return null;
          return (
            <g key={intake.id}>
              <line
                className="intake-stem"
                x1={cx}
                x2={cx}
                y1={padding.top}
                y2={padding.top + 14}
              />
              <circle className="intake-dot" cx={cx} cy={padding.top + 14} r="4" />
            </g>
          );
        })}

        {nowVisible && (
          <g>
            <line
              className="now-line"
              x1={nowX}
              x2={nowX}
              y1={padding.top}
              y2={padding.top + plotHeight}
            />
            <text className="moment-label" x={nowX + 6} y={padding.top + 14}>
              {labels.now}
            </text>
          </g>
        )}

        {bedtimeVisible && (
          <g>
            <line
              className="bedtime-line"
              x1={bedtimeX}
              x2={bedtimeX}
              y1={padding.top}
              y2={padding.top + plotHeight}
            />
            <text
              className="moment-label"
              x={bedtimeX - 6}
              y={padding.top + 14}
              textAnchor="end"
            >
              {labels.bedtime}
            </text>
          </g>
        )}

        {ticks.map((tick) => (
          <text
            className="axis-label"
            key={tick.at.toISOString()}
            x={tick.x}
            y={height - 10}
            textAnchor={
              tick.x === padding.left
                ? "start"
                : tick.x === width - padding.right
                  ? "end"
                  : "middle"
            }
          >
            {formatTime(tick.at, language)}
          </text>
        ))}
        <text className="axis-label" x={padding.left} y={padding.top - 4}>
          {Math.round(maximum)} {labels.mg}
        </text>
      </svg>
      <div className="curve-legend" aria-hidden="true">
        <span><i className="legend-line" /> 4h</span>
        <span><i className="legend-band" /> 2–8h</span>
      </div>
      {intakes.length > 0 && (
        <p className="chart-caption">
          {formatShortDateTime(now, language)} · {roundMg(estimateRemaining(intakes, now).typical)} {labels.mg}
        </p>
      )}
    </div>
  );
}
