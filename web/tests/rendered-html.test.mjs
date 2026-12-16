import assert from "node:assert/strict";
import { access, readFile } from "node:fs/promises";
import test from "node:test";

async function render(pathname = "/") {
  const file = new URL(`../out${pathname.replace(/\/$/, "")}/index.html`, import.meta.url);
  return readFile(file, "utf8");
}

test("renders the caffeine product shell", async () => {
  const html = await render();
  assert.match(html, /^<!DOCTYPE html>/i);
  assert.match(html, /<title>Caffeine Calculator<\/title>/i);
  assert.match(html, /记录这一杯，看清它会陪你多久/);
  assert.match(html, /记录一杯/);
  assert.match(html, /今天的咖啡因曲线/);
  assert.match(html, /计算依据与边界/);
  assert.match(html, /manifest\.webmanifest/);
  assert.match(html, /type="datetime-local"[^>]*value=""/);
  assert.match(
    html,
    /class="now-line" x1="377\.12" x2="377\.12"/,
    "SSR should use the hydration-safe noon position for the current-time line",
  );
  assert.doesNotMatch(
    html,
    /type="datetime-local"[^>]*\smax=/,
    "SSR must not emit a UTC-based max for a browser-local datetime field",
  );
  assert.doesNotMatch(html, /codex-preview|Your site is taking shape/);
});

test("renders the separate decision-first mobile experience", async () => {
  const html = await render("/mobile");
  assert.match(html, /Caffeine Calculator 移动端/);
  assert.match(html, /准备记录/);
  assert.match(html, /现在的建议/);
  assert.match(html, /睡前预计残留/);
  assert.match(html, /记录这杯/);
  assert.match(html, /记录前看到的是模拟结果，确认后才会保存/);

  const recordButtonMatches = html.match(/>记录这杯</g) ?? [];
  assert.equal(
    recordButtonMatches.length,
    1,
    "the primary mobile screen should have one clear record action",
  );
});

test("ships PWA assets and removes the starter preview", async () => {
  const root = new URL("../", import.meta.url);
  await Promise.all([
    access(new URL("public/manifest.webmanifest", root)),
    access(new URL("public/sw.js", root)),
    access(new URL("public/icon-192.png", root)),
    access(new URL("public/icon-512.png", root)),
  ]);

  const [manifest, serviceWorker, page, globalStyles, packageJson] = await Promise.all([
    readFile(new URL("public/manifest.webmanifest", root), "utf8"),
    readFile(new URL("public/sw.js", root), "utf8"),
    readFile(new URL("app/page.tsx", root), "utf8"),
    readFile(new URL("app/globals.css", root), "utf8"),
    readFile(new URL("package.json", root), "utf8"),
  ]);

  assert.match(manifest, /"display": "standalone"/);
  assert.match(manifest, /icon-512\.png/);
  assert.match(serviceWorker, /caffeine-rhythm-v1/);
  assert.match(page, /<CaffeineApp \/>/);
  assert.match(
    globalStyles,
    /@media \(max-width: 720px\)[\s\S]*?\.intro-action\s*\{[\s\S]*?position: fixed;/,
  );
  assert.match(globalStyles, /env\(safe-area-inset-bottom\)/);
  assert.match(globalStyles, /\.intro-action\s*>\s*span/);
  assert.doesNotMatch(packageJson, /react-loading-skeleton/);
  await assert.rejects(access(new URL("app/_sites-preview", root)));
});

test("ships five restrained mobile themes with a bright default", async () => {
  const root = new URL("../", import.meta.url);
  const [mobileStyles, mobileApp] = await Promise.all([
    readFile(new URL("app/mobile/mobile.css", root), "utf8"),
    readFile(new URL("app/mobile/MobileCaffeineApp.tsx", root), "utf8"),
  ]);

  assert.match(mobileStyles, /--mobile-canvas:\s*#fffbf9/);
  assert.match(mobileStyles, /--mobile-surface:\s*#fffefd/);
  assert.match(mobileStyles, /--mobile-accent:\s*#ffc4b2/);
  assert.match(mobileStyles, /--mobile-accent-action:\s*#ffc2af/);
  assert.match(mobileStyles, /--mobile-warm-soft:\s*#fff2f4/);
  assert.match(mobileStyles, /--mobile-action-ink:\s*#75323f/);
  assert.match(mobileStyles, /\[data-theme="grapefruit"\]/);
  assert.match(mobileStyles, /\[data-theme="apricot"\]/);
  assert.match(mobileStyles, /\[data-theme="mist-blue"\]/);
  assert.match(mobileStyles, /\[data-theme="sage"\]/);
  assert.match(mobileApp, /JSON\.stringify\(\{ records, profile, theme \}/);
  assert.match(mobileApp, /选择你的节奏/);
  assert.match(mobileApp, /蜜桃牛奶/);
  assert.match(mobileApp, /杏桃西柚/);
  assert.match(mobileApp, /晨光杏桃/);
  assert.match(mobileApp, /银雾蓝/);
  assert.match(mobileApp, /清晨鼠尾草/);
  assert.match(mobileApp, /role="radiogroup"/);
  assert.match(mobileApp, /aria-checked=\{theme === option\.id\}/);
  assert.doesNotMatch(mobileStyles, /(?:linear|radial|conic)-gradient\(/);
  assert.doesNotMatch(mobileStyles, /text-shadow:/);
});

test("keeps normal-size theme text at WCAG AA contrast", async () => {
  const root = new URL("../", import.meta.url);
  const styles = await readFile(new URL("app/mobile/mobile.css", root), "utf8");
  const themeMarkers = [
    ":root",
    '[data-theme="grapefruit"]',
    '[data-theme="apricot"]',
    '[data-theme="mist-blue"]',
    '[data-theme="sage"]',
  ];
  const pairs = [
    ["--mobile-ink", "--mobile-canvas"],
    ["--mobile-ink-soft", "--mobile-canvas"],
    ["--mobile-action-ink", "--mobile-accent-action"],
    ["--mobile-accent-dark", "--mobile-accent-soft"],
    ["--mobile-warm-text", "--mobile-warm-soft"],
    ["--mobile-danger", "--mobile-danger-soft"],
  ];

  function themeBlock(marker) {
    const start = styles.indexOf(marker);
    const open = styles.indexOf("{", start);
    const close = styles.indexOf("}", open);
    assert.notEqual(start, -1, `missing theme marker ${marker}`);
    return styles.slice(open + 1, close);
  }

  function color(block, variable) {
    const match = block.match(new RegExp(`${variable}:\\s*(#[0-9a-f]{6})`, "i"));
    assert.ok(match, `missing ${variable}`);
    return match[1];
  }

  function luminance(hex) {
    const channels = [1, 3, 5].map((index) =>
      Number.parseInt(hex.slice(index, index + 2), 16) / 255
    );
    const linear = channels.map((channel) =>
      channel <= 0.04045
        ? channel / 12.92
        : ((channel + 0.055) / 1.055) ** 2.4
    );
    return 0.2126 * linear[0] + 0.7152 * linear[1] + 0.0722 * linear[2];
  }

  function contrast(first, second) {
    const values = [luminance(first), luminance(second)].sort((a, b) => b - a);
    return (values[0] + 0.05) / (values[1] + 0.05);
  }

  for (const marker of themeMarkers) {
    const block = themeBlock(marker);
    for (const [foreground, background] of pairs) {
      assert.ok(
        contrast(color(block, foreground), color(block, background)) >= 4.5,
        `${marker} ${foreground} on ${background} must be at least 4.5:1`,
      );
    }
  }
});
