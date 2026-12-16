import assert from "node:assert/strict";
import test from "node:test";
import { readdir, readFile, access } from "node:fs/promises";
import { fileURLToPath } from "node:url";
import { join } from "node:path";

const web = fileURLToPath(new URL("../", import.meta.url));
const repo = web.endsWith("/web/") ? join(web, "..") : web;
const source = (file) => readFile(file, "utf8");

async function check(folder, types, denied) {
  const files = (await readdir(folder, { recursive: true })).filter(x => types.test(x));
  assert.ok(files.length > 0, "Expected application sources");
  for (const file of files) {
    const text = await source(join(folder, file));
    for (const re of denied) assert.ok(!re.test(text), file + " must not use " + re);
  }
}

test("web exports static pages without external fonts, sign-in or record APIs", async () => {
  await assert.rejects(access(join(web, "app/chatgpt-auth.ts")), {code: "ENOENT"});
  await assert.rejects(access(join(web, "app/api")), {code: "ENOENT"});
  assert.match(await source(join(web, "next.config.ts")), /output:\s*"export"/);
  await check(join(web, "app"), /\.tsx?$/, [/\bfetch\s*\(/, /XMLHttpRequest|sendBeacon|next\/font\/google|WebSocket|signInWith|firebase/i]);
  assert.match(await source(join(web, "app/CaffeineApp.tsx")), /localStorage\.setItem/);
});

test("iOS has local storage, no purchase, account or remote persistence runtime", async () => {
  const app = join(repo, "ios/CaffeineRhythm");
  await check(app, /\.swift$/, [/StoreKit|CloudKit|URLSession|AuthenticationServices|NSUbiquitous|CKContainer|Paywall|CloudBackup|Firebase|NWConnection/i]);
  assert.match(await source(join(app, "CaffeineStore.swift")), /defaults\.set\(data, forKey: recordsKey\)/);
  assert.match(await source(join(app, "PrivacyInfo.xcprivacy")), /NSPrivacyCollectedDataTypes<\/key>\s*<array\s*\/>/);
});

test("Android disables data backup, network and billing", async () => {
  const app = join(repo, "android/app");
  const manifest = await source(join(app, "src/main/AndroidManifest.xml"));
  assert.match(manifest, /android:allowBackup="false"/);
  assert.doesNotMatch(manifest, /permission\.(INTERNET|ACCESS_NETWORK_STATE|BILLING)|vending\.BILLING/);
  assert.doesNotMatch(await source(join(app, "build.gradle.kts")), /billingclient|firebase|play-services-auth|retrofit|okhttp/i);
  await check(join(app, "src/main"), /\.kt$/, [/BillingClient|HttpURLConnection|OkHttpClient|Paywall|FirebaseAuth|CredentialManager/]);
});
