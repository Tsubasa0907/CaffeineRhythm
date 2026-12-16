# 咖啡因节律

[English](README.md) · [日本語](README.ja.md) · [下载 Android 正式安装包](https://github.com/Tsubasa0907/CaffeineRhythm/releases/latest)

下午还想喝一杯？先选饮品和杯型，看看睡前可能还剩多少咖啡因。确认喝了再记录。1.1 打开就能用，无需登录、付费或填写个人资料，没有广告和云同步。

## 安装与数据

- Android 8 及以上：在发布页下载以 `.apk` 结尾的安装包，按同页的 SHA-256 核对文件。Google Play 版或调试版可能签名不同，无法覆盖时请勿直接卸载。先导出并核对记录，CSV 是可阅读的副本，不能自动还原。
- iOS 18 及以上：仓库提供 1.1 源码。[App Store](https://apps.apple.com/app/id6804570601) 独立审核，下载时请核对版本。升级前请导出本机记录。1.0 的备份地址已不可用，请勿操作旧版云功能或发送恢复码。1.1 无法读取旧备份，升级也不会自动取消旧订阅。[旧版帮助](https://caffeine-cutoff-tool.netlify.app/support/)
- 网页版为独立的轻量计算器，数据只存在当前浏览器及站点，移动预览与主页分开保存。

手机端支持常见饮品、自定义饮品、当日曲线、趋势和 CSV 导出，iOS 还可生成年度报告并自行分享。支持简体中文、日文、英文。估算不代表实际测量或个人安全上限。卸载、清除数据或换设备前请先保存副本。操作系统级备份由系统设置决定。

## 个人编译

- Android：JDK 17+、Android SDK 36，在 `android/` 运行 `./gradlew testDebugUnitTest assembleDebug`。
- iOS：用 Xcode 打开 `ios/CaffeineRhythm.xcodeproj`，选择 CaffeineRhythm 和 iOS 18+ 模拟器。界面测试选 CaffeineRhythmInteractionTests。
- Web：在完整仓库的 `web/` 使用 Node 24 执行 `npm ci`、`npm test`，静态输出在 `out/`。本地预览用 `npm run dev`。

## 源码授权

源码公开，允许查看、在 GitHub 上 Fork、个人编译运行未经修改的版本。修改、二次开发、再分发源码或安装包、重新上架前须取得书面许可。请先发 Issue 说明想法，不要公开个人饮用记录、健康信息或恢复码。详见 [LICENSE](LICENSE) 和 [第三方声明](THIRD_PARTY.md)。
