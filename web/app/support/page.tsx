import Link from "next/link";

export default function SupportPage() {
  return (
    <main className="policy-page">
      <article className="policy-card">
        <nav className="policy-nav" aria-label="Support navigation">
          <Link className="policy-back" href="/">← 返回 / Back / 戻る</Link>
          <Link className="policy-back" href="/privacy">隐私 / Privacy / プライバシー</Link>
        </nav>

        <p className="policy-eyebrow">WEB · SUPPORT</p>
        <h1>帮助与支持 / Help &amp; Support / ヘルプ</h1>
        <div className="policy-language-links" aria-label="Languages">
          <a href="#zh">简体中文</a>
          <a href="#en">English</a>
          <a href="#ja">日本語</a>
        </div>

        <section id="zh" lang="zh-Hans">
          <h2>为什么换了设备就看不到记录？</h2>
          <p>网页版免费，无需登录。记录保存在当前浏览器中，主页与移动预览的记录分开保存。请打开原来使用的浏览器和页面。清除站点数据后，无法从服务器恢复。</p>
          <p>饮品含量与个人代谢各有差异。结果是参考估算，不能判断你是否适合饮用，也不能代替医疗建议。</p>
          <p>网页版不提供云备份或同步。iOS 年度报告图片只有在你选择分享对象后才会发出。联系支持或查看旧版升级步骤，请前往<a href="https://caffeine-cutoff-tool.netlify.app/support/#zh">App 支持页</a>。请勿发送健康资料。</p>
        </section>

        <section id="en" lang="en">
          <h2>Why are my records missing on another device?</h2>
          <p>The web app is free and requires no account. The main page and the mobile preview keep separate records in this browser. Return to the same browser and page. There is no server copy to restore after clearing site data.</p>
          <p>Drink content and metabolism vary. Estimates cannot tell you whether a drink is safe for you and do not replace medical advice.</p>
          <p>The web app has no cloud backup or sync. On iOS, annual report images are shared only when you choose a destination. Visit <a href="https://caffeine-cutoff-tool.netlify.app/support/#en">app support</a> for contact details and upgrade guidance. Never send health data.</p>
        </section>

        <section id="ja" lang="ja">
          <h2>別の端末で記録が見つからない場合</h2>
          <p>ウェブ版は無料で、登録は不要です。通常版とモバイルプレビューの記録は、このブラウザに別々に保存されます。以前と同じブラウザとページを開いてください。サイトデータの消去後にサーバーから復元することはできません。</p>
          <p>カフェインの含有量や代謝には差があります。推定値は飲んでも安全かどうかを示すものではなく、医療上の助言に代わるものでもありません。</p>
          <p>ウェブ版にクラウドバックアップや同期はありません。iOS 版の年間レポートは共有先を選んだ場合にのみ送信します。お問い合わせや旧版からの更新手順については<a href="https://caffeine-cutoff-tool.netlify.app/support/#ja">アプリのサポート</a>をご覧ください。健康情報は送らないでください。</p>
        </section>

        <p className="policy-date">最后更新 / Last updated / 最終更新：2026-12-16</p>
      </article>
    </main>
  );
}
