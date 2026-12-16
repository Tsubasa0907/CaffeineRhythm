import Link from "next/link";

export default function PrivacyPage() {
  return (
    <main className="policy-page">
      <article className="policy-card">
        <nav className="policy-nav" aria-label="Policy navigation">
          <Link className="policy-back" href="/">← 返回 / Back / 戻る</Link>
          <Link className="policy-back" href="/support">帮助 / Support / ヘルプ</Link>
        </nav>

        <p className="policy-eyebrow">WEB · PRIVACY</p>
        <h1>网页版隐私政策 / Web privacy / ウェブ版のプライバシー</h1>
        <div className="policy-language-links" aria-label="Languages">
          <a href="#zh">简体中文</a>
          <a href="#en">English</a>
          <a href="#ja">日本語</a>
        </div>

        <section id="zh" lang="zh-Hans">
          <h2>浏览器保存了什么？</h2>
          <p>网页版无需账号。饮用记录、你填写的体重和就寝时间，以及语言、常用饮品或主题等偏好，只保存在当前浏览器中，用于计算和显示估算结果。启用提醒需要浏览器通知权限。</p>
          <p>网页版不上传这些资料，不使用广告、跨站追踪或第三方分析。网站托管服务可能处理 IP 地址和请求日志，用于提供网站和维护安全。清除此站点的数据会删除本地记录，私密浏览结束后也可能丢失记录。</p>
          <h3>与原生 App 的区别</h3>
          <p>iOS 1.1 和 Android 免费版也只在本机保存，不提供跨设备同步。卸载应用前，请先导出并核对记录。详见<a href="https://caffeine-cutoff-tool.netlify.app/privacy/#zh">原生 App 隐私政策</a>。</p>
        </section>

        <section id="en" lang="en">
          <h2>What is stored in my browser?</h2>
          <p>No account is required. The web app saves drink records, any weight and bedtime you enter, and preferences such as language, favorites or theme in this browser for calculations and display. Reminders require notification permission.</p>
          <p>The web app does not upload these details or use ads, cross-site tracking or third-party analytics. The web host may process IP addresses and request logs for delivery and security. Clearing site data deletes local records. Private browsing may discard them when you close the session.</p>
          <h3>Native apps</h3>
          <p>iOS 1.1 and the free Android app also store records on the device without cross-device sync. Before uninstalling either app, export and verify your records. See the <a href="https://caffeine-cutoff-tool.netlify.app/privacy/#en">native app privacy policy</a>.</p>
        </section>

        <section id="ja" lang="ja">
          <h2>ブラウザには何が保存されますか？</h2>
          <p>アカウントは不要です。飲用記録、入力した体重や就寝時刻、言語・よく飲む飲み物・テーマなどの設定は、計算と表示のためにこのブラウザ内に保存されます。リマインダーには通知の許可が必要です。</p>
          <p>ウェブ版はこれらの情報を送信せず、広告、サイト間追跡、第三者のアクセス解析も使用しません。配信事業者はサイトの提供と安全確保のため IP アドレスやリクエストログを処理する場合があります。サイトデータを消去すると記録は削除されます。プライベートブラウズの終了時にも失われる場合があります。</p>
          <h3>アプリ版との違い</h3>
          <p>iOS 1.1 と Android 無料版も端末内にのみ保存し、端末間の同期はありません。アンインストールの前に記録を書き出し、内容を確認してください。詳しくは<a href="https://caffeine-cutoff-tool.netlify.app/privacy/#ja">アプリ版のプライバシーポリシー</a>をご覧ください。</p>
        </section>

        <p className="policy-date">最后更新 / Last updated / 最終更新：2026-12-16</p>
      </article>
    </main>
  );
}
