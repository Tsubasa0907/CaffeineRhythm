# カフェインリズム

[English](README.md) · [简体中文](README.zh-CN.md) · [Android 用の署名済み APK](https://github.com/Tsubasa0907/CaffeineRhythm/releases/latest)

午後にもう一杯？ 飲み物とサイズを選ぶと、寝る頃にどのくらいカフェインが残りそうか確認できます。実際に飲んだ分だけ記録しましょう。1.1 では起動後すぐ使えます。登録・課金・広告・クラウド同期はありません。

## インストールとデータ

- Android 8 以降：リリースの `.apk` と SHA-256 を確認してください。Google Play 版やデバッグ版と署名が異なる場合、上書きできません。すぐにアンインストールせず、まず記録を書き出して確認してください。CSV は閲覧用のコピーで、自動復元はできません。
- iOS 18 以降：このリポジトリは 1.1 のソースです。[App Store](https://apps.apple.com/app/id6804570601) は別途審査されるため、バージョンをご確認ください。更新前に端末の記録を書き出してください。1.0 のバックアップ先は利用できません。旧版でのクラウド操作は避け、復元コードを他人に渡さないでください。1.1 から旧バックアップにはアクセスできません。更新だけでは以前のサブスクリプションは解約されません。[旧版のサポート](https://caffeine-cutoff-tool.netlify.app/support/)
- Web 版は軽量な計算ツールです。データはブラウザ内に保存され、モバイルプレビューとは別です。

モバイル版は日本語・簡体字中国語・英語に対応。飲み物の登録、グラフ、傾向の確認、CSV 書き出しができます。iOS には共有できる年間レポートもあります。計算結果は目安であり、個人の安全上限や医療上の助言ではありません。端末の変更やデータ削除の前に記録を書き出してください。OS のバックアップは端末の設定に従います。

## 個人用ビルド

- Android：JDK 17 以上、Android SDK 36。`android/` で `./gradlew testDebugUnitTest assembleDebug` を実行。
- iOS：Xcode で `ios/CaffeineRhythm.xcodeproj` を開き、CaffeineRhythm と iOS 18 以降のシミュレータを選択。UI テストは CaffeineRhythmInteractionTests を使用。
- Web：リポジトリ全体を取得し、Node 24 で `web/` から `npm ci`、`npm test` を実行。静的ファイルは `out/` に生成されます。`npm run dev` でローカル表示できます。

ソースは閲覧、GitHub でのフォーク、未変更のまま個人用にビルド・実行できます。変更・再配布・再公開には事前の書面による許可が必要です。提案は Issue からお願いします。記録、健康情報や復元コードを公開しないでください。[利用条件](LICENSE) · [第三者ライセンス](THIRD_PARTY.md)
