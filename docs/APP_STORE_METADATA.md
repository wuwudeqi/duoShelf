# DuoShelf — App Store Metadata & Launch Playbook (V1.0)

> Single source of truth for App Store Connect submission across all 5 launch locales (`zh-Hans`, `zh-Hant`, `en-US`, `ja`, `ko`), IAP regional pricing, privacy declarations, Apple Small Business Program & Offer Codes compliance, App Review Notes, and PRD §5 launch cadence.

---

## 1. App Store Connect Core Configuration

| Field | Value | Notes |
| :--- | :--- | :--- |
| **SKU** | `DUOSHELF-IOS-001` | Internal App Store Connect identifier |
| **Bundle ID (Placeholder)** | `app.duoshelf.ios` | Replace prefix if needed before final signing in `project.yml` |
| **App Group** | `group.app.duoshelf.shared` | Local sandbox storage & V1.1 WidgetKit sharing |
| **Primary Language** | English (U.S.) (`en-US`) | Matches `CFBundleDevelopmentRegion` / `sourceLanguage: "en"` |
| **Supported Locales** | `en-US`, `zh-Hans`, `zh-Hant`, `ja`, `ko` | Matches `Info.plist`, `InfoPlist.xcstrings`, `Localizable.xcstrings`, `DuoShelf.storekit` |
| **Minimum OS** | iOS 17.0 | Progressive enhancements via `@available(iOS 18.0, *)` & `@available(iOS 26.0 / 27.0, *)` |
| **Primary Category** | Graphics & Design | Best organic browse & editorial placement for wallpaper studios |
| **Secondary Category** | Lifestyle | Captures desk-setup, couples, pets, and aesthetic customization search |
| **Age Rating** | `4+` | No user-generated social feed, no web browser, no ads, no third-party content |
| **Export Compliance** | `ITSAppUsesNonExemptEncryption = false` | Standard Apple OS/StoreKit HTTPS only; zero custom encryption |
| **Privacy Policy URL** | `https://<your-domain>/privacy.html` | Host `docs/site/` on GitHub Pages or Cloudflare Pages before submission |
| **Support URL** | `https://<your-domain>/support.html` | Multilingual FAQ + setup guide (`docs/site/support.html`) |
| **Marketing URL** | `https://<your-domain>/index.html` | Optional landing page (`docs/site/index.html`) |
| **Copyright** | `© 2026 DuoShelf` | Update with legal entity / developer name |

### Trademark & Naming Safety Audit (Guideline 4.1 & 5.2.5)
- **Zero Apple trademarks in Primary Names, Subtitles, or Keywords**: None of the 5 App Names, Subtitles, or Keyword strings contain `Apple`, `iPhone`, `iPhone Duo`, or `iOS`.
- Inside the long **Description**, compatibility references strictly follow Apple's *"for iPhone"* / *"built for standard and foldable phones"* phrasing without implying Apple endorsement or affiliation.
- Localized Home Screen display names (`InfoPlist.xcstrings` -> `CFBundleDisplayName`): `DuoShelf` (`en`, `ja`, `ko`), `DuoShelf 折柜` (`zh-Hans`), `DuoShelf 摺櫃` (`zh-Hant`).

---

## 2. 5-Language App Store Listing Copy

### 2.1 Simplified Chinese (`zh-Hans`) — 中国大陆区

- **App Name** *(11 / 30 chars)*:
  `DuoShelf 折柜`
- **Subtitle** *(14 / 30 chars)*:
  `双屏桌搭、照片与实况便签壁纸`
- **Keywords** *(81 / 100 chars)*:
  `壁纸,锁屏壁纸,主屏壁纸,隔板壁纸,折叠屏壁纸,拍立得,手账,便利贴,涂鸦,立体贴纸,实况壁纸,3D壁纸,桌面美化,情侣壁纸,宠物壁纸,桌搭,展示柜,收纳格,主题`
- **Promotional Text** *(76 / 170 chars)*:
  `早鸟限时买断 ¥18！把锁屏变成你的实体展示柜门，展开或解锁就是精准对齐 App 图标的立体隔板桌搭——支持折叠双屏与全系直板机型，无订阅、零隐私收集。`
- **Description**:
```text
把锁屏和主屏，变成一座属于你的「表层 + 里层」立体空间。

合上或锁屏，是一扇贴满拍立得照片、手写涂鸦便签、3D 实时翻页日历、虹彩 CD 与立体黏土挂件的个性柜门；展开或解锁，瞬间切换进隔板与 App 图标网格精准对齐的陈列展示柜——无论你使用的是折叠双屏还是经典直板手机，都能拥有一眼惊艳的开合反差感。

【6 套高反差材质皮肤 · 内折结构零雷同】
· 奶油手账（免费）：荔枝纹小牛皮封面 + 6 孔香槟金活页手账 / 竖版金属夹板手账
· 胡桃木柜（免费）：胡桃木格栅门板 + 博物馆风非对称木质陈列柜
· 磨砂黑箱（Pro）：哑光黑竖纹登机箱 + 十字捆扎带行李箱内胆
· 24K 纯金（Pro）：拉丝纯金保险箱 + 模块化深棕丝绒珠宝托盘
· 透明亚克力（Pro）：冰蓝磨砂亚克力门 + 无中柱全景悬浮玻璃展柜
· 赛博渐变（Pro）：紫黑赛博机甲舱门 + 双色全息激光 HUD 舱
※ 所有 Pro 皮肤均可在画布内免费试穿预览，满意再买断。

【轻量好用、怎么摆都高级的 DIY 工坊】
· 照片与相框：导入你的照片，一键套用拍立得、复古胶片、撕边纸或无边框样式，自由缩放旋转。
· 手写与涂鸦便签：内置便利贴、牛皮纸、网格纸、热敏小票 4 种纸张与胶带/磁铁装饰，支持打字与 3 色随手涂鸦及笔画撤销。
· 36 枚去背 3D 黏土贴纸：涵盖情侣纪念、萌宠日常、极简桌搭、复古徽章四大系列，引擎自动叠加统一顶光柔和阴影，拒绝违和拼贴感。
· 英雄级动态摆件：自动同步当日日期的 3D 翻页日历与虹彩 CD 盒。
· 里层双态设计：在「道具货架」里像开柜一样挑贴纸飞入柜门，导出主屏时仅保留干净的「主屏布景」隔板与轻量点缀。

【真机遮挡校准与三档精准像素导出】
· 实时遮挡预览：一键模拟锁屏大时钟、灵动岛与底部快捷钮；主屏实时叠加标准图标 / 大图标（无文字）与 Dock 栏，支持「隔板位置」上下微调与「主屏压暗」柔化。
· 成对智能导出：直板机一键生成 2 张高清壁纸；折叠双屏默认保存外屏锁屏 + 内屏宽幅展开展示柜，并可勾选顺手导出第 3 张「外屏竖版隔板主屏」。
· 三档导出选择：
  1. 普通静图（免费）：无损原分辨率静态壁纸对，零水印。
  2. 3D 空间（免费，需系统支持空间场景）：优化层次与时钟避让，在墙纸页点右下角六边形按钮即可开启陀螺仪 3D 视差。
  3. Live 实况（Pro）：60fps 离屏合成 1.8 秒材质定制流光动效，首末帧严格归零，锁屏亮屏零跳变。

【无订阅 · 零数据收集】
· 免费版即可使用奶油手账与胡桃木柜皮肤、基础贴纸与便签涂鸦，无限次无水印导出高清静图。
· DuoShelf Pro 为一次性永久买断（支持家人共享），解锁全部 6 套皮肤、Pro 贴纸、Live 实况流光壁纸及未来持续上新的全部主题包。
· 纯本地运行，无需注册账号，不收集任何个人数据，相册仅在保存壁纸时申请「仅添加照片」权限。
```
- **What's New (Version 1.0)**:
```text
DuoShelf 折柜 1.0 正式上线！
· 首发「桌搭展示柜」主题，内置 6 套高反差材质皮肤与开箱成品预设。
· 支持双层空间 DIY：照片相框、4 种纸张手写涂鸦便签、36 枚 3D 黏土贴纸、实时翻页日历与虹彩 CD。
· 支持锁屏时钟与主屏标准/大图标隔板实时校准，一键导出普通 / 3D 空间 / 60fps Live 实况壁纸。
· 适配折叠双屏宽幅内屏（支持可选第 3 张外屏主屏）与主流直板机型。
```

---

### 2.2 Traditional Chinese (`zh-Hant`) — 台灣 / 香港 / 澳門

- **App Name** *(11 / 30 chars)*:
  `DuoShelf 摺櫃`
- **Subtitle** *(15 / 30 chars)*:
  `雙螢幕桌搭、照片與實況便籤桌布`
- **Keywords** *(82 / 100 chars)*:
  `桌布,鎖定畫面,主畫面桌布,層板桌布,摺疊機桌布,拍立得,手帳,便利貼,塗鴉,立體貼紙,原況桌布,3D桌布,桌面美化,情侶桌布,寵物桌布,桌搭,展示櫃,收納格,主題`
- **Promotional Text** *(81 / 170 chars)*:
  `早鳥限時買斷 NT$90！把鎖定畫面變成你的實體展示櫃門，展開或解鎖即進入精準對齊 App 圖示的立體層板桌搭——支援摺疊雙螢幕與全系列機型，無訂閱、零資料收集。`
- **Description**:
```text
把鎖定畫面與主畫面，化作一座專屬於你的「表層 + 裡層」立體空間。

閉合或鎖定時，是一扇貼滿拍立得照片、手寫塗鴉便籤、3D 即時翻頁日曆、虹彩 CD 與立體黏土掛件的個性櫃門；展開或解鎖，瞬間切換進層板與 App 圖示格線精準對齊的陳列展示櫃——無論是摺疊雙螢幕或經典直立式機型，都能享受令人驚豔的開合空間反差。

【6 套高反差材質皮膚 · 內摺架構零重複】
· 奶油手帳（免費）：荔枝紋小牛皮封面 + 6 孔香檳金活頁手帳／直式金屬夾板手帳
· 胡桃木櫃（免費）：胡桃木格柵門板 + 博物館風非對稱木質陳列櫃
· 霧面黑箱（Pro）：霧面黑直紋登機箱 + 十字束帶行李箱內膽
· 24K 純金（Pro）：髮絲紋純金保險箱 + 模組化深棕絲絨珠寶托盤
· 透明壓克力（Pro）：冰藍霧面壓克力門 + 無中柱全景懸浮玻璃展櫃
· 賽博漸層（Pro）：紫黑賽博機甲艙門 + 雙色全像雷射 HUD 艙
※ 所有 Pro 皮膚皆可於畫布內免費試穿預覽，喜歡再買斷。

【輕量直覺、隨手擺都好看的 DIY 工坊】
· 照片與相框：匯入喜愛照片，一鍵套用拍立得、復古底片、撕邊紙或無邊框樣式，自由縮放旋轉。
· 手寫與塗鴉便籤：提供便利貼、牛皮紙、格線紙、熱感小票 4 種紙張與紙膠帶／磁鐵固定，支援打字與 3 色隨手塗鴉與復原。
· 36 枚去背 3D 黏土貼紙：涵蓋情侶紀念、萌寵日常、極簡桌搭、復古徽章四大系列，引擎自動套用統一頂光柔影。
· 焦點動態擺件：自動顯示當日日期的 3D 翻頁日曆與虹彩 CD 盒。
· 裡層雙檢視態：於「道具貨架」開櫃挑選貼紙飛入櫃門，匯出主畫面時僅保留乾淨的「主畫面佈景」層板。

【實機遮擋校準與三檔精準像素匯出】
· 即時遮擋預覽：一鍵疊加鎖定畫面大時鐘、動態島與底部捷徑；主畫面即時模擬標準圖示／大圖示（無文字）與 Dock，支援層板上下微調與柔化壓暗。
· 智慧成對匯出：一般機型一次儲存 2 張高畫質桌布；摺疊雙螢幕預設儲存外螢幕鎖定畫面＋內螢幕寬幅展示櫃，並可勾選同時匯出第 3 張「外螢幕直式層板主畫面」。
· 三檔匯出模式：
  1. 普通靜圖（免費）：無損原解析度靜態桌布對，零浮水印。
  2. 3D 空間（免費，需系統支援空間場景）：針對陀螺儀「空間場景」優化層次與時鐘避讓。
  3. Live 實況（Pro）：60fps 離屏合成 1.8 秒材質客製流光原況桌布，首尾幀嚴格歸零、零跳切。

【一次買斷 · 零資料收集】
· 免費版即可暢用奶油手帳與胡桃木櫃、基礎貼紙與便籤塗鴉，無限次免費匯出無浮水印靜圖。
· DuoShelf Pro 為一次性永久買斷（支援家人共享），解鎖全部 6 套皮膚、Pro 貼紙、Live 流光桌布及未來持續更新的全部主題包。
· 100% 裝置本機執行，免帳號登入，不收集任何個人資料。
```
- **What's New (Version 1.0)**:
```text
DuoShelf 摺櫃 1.0 正式推出！
· 首發「桌搭展示櫃」主題，內含 6 套高反差材質皮膚與開箱成品預設。
· 支援雙層空間 DIY：照片相框、4 種紙張手寫塗鴉便籤、36 枚 3D 黏土貼紙、即時翻頁日曆與虹彩 CD。
· 內建鎖定畫面與主畫面標準／大圖示層板即時校準，一鍵匯出普通／3D 空間／60fps Live 原況桌布。
· 完整支援摺疊雙螢幕寬幅內螢幕（含選用第 3 張外螢幕主畫面）與主流直立式機型。
```

---

### 2.3 English (`en-US`) — United States & Global

- **App Name** *(30 / 30 chars)*:
  `DuoShelf: Live Lock Screen DIY`
- **Subtitle** *(28 / 30 chars)*:
  `Dual-Layer Shelf & Photo DIY`
- **Keywords** *(99 / 100 chars)*:
  `wallpaper,shelf,cabinet,polaroid,sticky note,doodle,3d stickers,foldable,aesthetic,homescreen,theme`
- **Promotional Text** *(159 / 170 chars)*:
  `Early-bird lifetime unlock $2.99! Turn your Lock Screen into a tactile cabinet door and open into icon-aligned showcase shelves—zero subscriptions or tracking.`
- **Description**:
```text
Turn your Lock Screen and Home Screen into one cohesive, two-layer physical space.

Closed or locked, DuoShelf transforms your screen into a tactile cabinet door or leather journal cover decorated with your Polaroid photos, handwritten doodle notes, a live 3D flip calendar, a holographic CD case, and 3D clay figurine stickers. Unfold or unlock, and step straight inside an illuminated showcase cabinet whose shelves align right underneath your Home Screen app icons.

SIX CONTRASTING MATERIAL SKINS — ZERO REPEATED INTERIORS
· Cream White (Free): Pebbled cream calfskin cover opening into a wide 6-ring champagne gold binder (foldable) or symmetric leather clipboard (tall screens)
· Walnut (Free): Vertical slatted walnut facade + asymmetric museum wood display cabinet
· Matte Black (Pro): Ribbed matte-black carry-on case + zippered luggage interior with X-compression straps
· 24K Gold (Pro): Brushed 24K gold vault door + modular espresso velvet jewelry tray
· Clear Acrylic (Pro): Frosted ice-blue acrylic door + frameless floating glass showcase
· Cyber Gradient (Pro): Mecha deck facade + dual-tone cyan/magenta holographic HUD bay
Try every Pro skin freely on the canvas before deciding to unlock.

EFFORTLESS TACTILE DIY STUDIO
· Custom Photos & 4 Frames: Import memories from your library into Polaroid, 35mm Film Strip, Torn Paper, or Frameless mounts with free pinch, rotate, and replace.
· Handwriting & Doodle Notes: 4 tactile paper stocks (Sticky Note, Kraft, Dot/Grid, Thermal Receipt), Washi Tape or Magnet Pin fasteners, handwriting text, and lightweight 3-color freehand doodling with undo.
· 36 Cut-Out 3D Clay Stickers: Curated across Couple, Pets, Desk Setup, and Retro collections—automatically unified with soft overhead cabinet lighting so every collage feels cohesive.
· Hero Props: Live-date 3D Flip Desk Calendar and Holographic CD Jewel Case.
· Dual Inside Modes: Pick stickers off the Prop Shelf to fly onto your door, while exporting only the clean Home Screen Backdrop so stray props never clutter your icons.

REAL-DEVICE CALIBRATION & 3-TIER EXACT-PIXEL EXPORT
· Live Occlusion Preview: Toggle Lock Screen clock, Dynamic Island, and bottom buttons, or overlay Standard and Large (label-free) app icon grids plus the Dock—complete with a vertical Shelf Position fine-tuner and Home Screen Dimming slider.
· Smart Paired Export: Saves exact-pixel paired wallpapers in one tap; foldable mode exports Cover + Wide Unfolded Cabinet by default, with an optional toggle for a 3rd vertical Outer Home Screen shelf.
· 3 Export Tiers:
  1. Standard (Free): Lossless full-resolution still wallpaper pairs with zero watermarks.
  2. 3D (Free on supported OS): Depth-tuned still composition engineered for gyroscope Spatial Scene parallax.
  3. Live (Pro): Offscreen-synthesized 1.8s 60fps HEVC Live Photo with per-skin light sweep shaders that return seamlessly to rest with zero jump on Lock Screen wake.

ONE-TIME LIFETIME PRO · ZERO DATA COLLECTED
· Use Cream White & Walnut, core stickers, notes, and lossless still exports completely free forever.
· DuoShelf Pro is a single lifetime unlock (Family Sharing enabled, no recurring subscription) unlocking all 6 skins, Pro stickers, 60fps Live sweeps, and every future theme pack.
· 100% on-device with no account, no ads, no analytics, and write-only Photos export access.
```
- **What's New (Version 1.0)**:
```text
Welcome to DuoShelf 1.0!
· Launch "Showcase Shelf" theme with 6 distinct material skins and ready-to-customize starter presets.
· Dual-layer Cover + Inside canvas with Polaroid & film photos, 4 paper styles with 3-color doodling, 36 3D clay stickers, Live Flip Calendar, and Holographic CD.
· Live Lock Screen clock & Home Screen icon grid calibration (Standard & Large icons) with Standard, Spatial 3D, and 60fps Live Photo export.
· Native calibration for both tall smartphones and wide unfolded dual-screen devices (including optional 3rd Outer Home Screen export).
```

---

### 2.4 Japanese (`ja`) — 日本

- **App Name** *(25 / 30 chars)*:
  `DuoShelf - デュオ＆ロック画面DIY壁紙`
- **Subtitle** *(19 / 30 chars)*:
  `二層シェルフ・写真・手描き付箋スタジオ`
- **Keywords** *(87 / 100 chars)*:
  `壁紙,ホーム画面,棚,シェルフ,折りたたみ,ポラロイド,チェキ,付箋,手描き,メモ,ステッカー,ライブ壁紙,3D壁紙,推し活,カップル,ペット,デスク周り,カスタム,おしゃれ`
- **Promotional Text** *(94 / 170 chars)*:
  `早期リリース買い切り ¥480！ロック画面をキャビネット扉にDIYし、開くとアプリアイコンが棚板にぴったり並ぶ二層壁紙スタジオ。通常モデルも折りたたみ端末も対応、サブスク・データ収集なし。`
- **Description**:
```text
ロック画面とホーム画面を、「表の扉＋中の棚」という一つの立体空間に。

閉じた状態・ロック画面は、お気に入りのポラロイド写真、手描き付箋、リアルタイム日付の3Dめくりカレンダー、ホログラムCD、立体クレイステッカーで彩るキャビネット扉。端末を開く／ロック解除すると、アプリアイコンが棚板の上にきれいに並ぶディスプレイ空間が広がります。折りたたみ2画面モデルにも、通常の縦長モデルにもぴったり最適化されています。

【内部構造まで完全別設計の6種類スキン】
・クリーム手帳（無料）：シボ革カバー＋シャンパンゴールドの6穴バインダー／縦長レザーバインダー
・ウォールナット（無料）：縦格子ウッド扉＋美術館風アシンメトリー木製シェルフ
・マットブラック（Pro）：リブ加工スーツケース扉＋クロスベルト付きトランク内部
・24Kゴールド（Pro）：ヘアライン純金金庫＋ベルベット調ジュエリートレイ
・クリアアクリル（Pro）：フロストアイスブルー扉＋全面ガラスのフローティング展示棚
・サイバーネオン（Pro）：メカハッチ扉＋シアン＆マゼンタのホログラフィックHUD
※ すべてのProスキンは保存前までキャンバス上で無料で試着できます。

【センスよくまとまるDIYパーツ＆統一ライティング】
・写真＆4種フレーム：ポラロイド、35mmフィルム、ちぎり紙、フレームレスを自在に配置・回転・差し替え。
・付箋＆手描きメモ：ふせん・クラフト紙・方眼紙・レシート風の4用紙にマステやマグネットを装着。文字入力＋3色手描き落書き（やり直し対応）。
・36種の切り抜き3Dクレイステッカー：カップル、ペット、デスク周り、レトロの4コレクション。統一トップライトのやわらかな影で浮かずに馴染みます。
・主役プロップ：現在日付と連動する3Dめくりカレンダー＆ホログラムCDケース。
・二面インサイド設計：「アイテム棚」から道具を選んで扉に貼り付け、ホーム画面書き出し時はすっきりした「ホーム背景」のみを出力します。

【実機プレビュー＆3段階ピクセル精細書き出し】
・遮蔽プレビュー：ロック画面の時計・Dynamic Island・下部ボタン、ホーム画面の標準／大アイコン（ラベルなし）とDockを重ねて確認。棚の高さ微調整と暗さ調整スライダー付き。
・スマートペア書き出し：通常端末は2枚セット、折りたたみ端末は外側ロック画面＋内側ワイド展示棚（さらに任意で3枚目の外側縦型ホーム棚）をワンタップ保存。
・3つの書き出し品質：
  1. スタンダード（無料）：透かしなしのフル解像度ペア静止画。
  2. 3D空間（無料・対応OS）：ジャイロ連動の空間シーン（Spatial Scene）向けに立体配置を最適化。
  3. Live ライブ（Pro）：スキン別の光が流れる60fps・1.8秒Live壁紙。始点と終点が完全に一致し、点灯後もカクつきゼロ。

【買い切り制・データ収集ゼロ】
・無料プランのままクリーム手帳＆ウォールナット、基本ステッカー、手描き付箋、静止画書き出しを何度でも利用可能。
・DuoShelf Proは一度の買い切り（ファミリー共有対応・月額課金なし）で全6スキン、Proステッカー、60fps Live壁紙、今後の全テーマパックを永久解放。
・アカウント登録不要、広告・解析なし、完全オンデバイス設計。
```
- **What's New (Version 1.0)**:
```text
DuoShelf 1.0 リリース！
・第1弾「ディスプレイシェルフ」テーマを収録。6種類の高コントラストスキンとプリセットを用意。
・ポラロイド写真、4用紙の手描き付箋、36種の3Dステッカー、リアルタイム日付カレンダー＆CDで二層DIY。
・時計・アイコン位置のリアルタイム補正と、スタンダード／3D空間／60fps Live壁紙書き出しに対応。
・縦長モデルと折りたたみワイド画面（任意3枚目書き出し含む）の双方に最適化。
```

---

### 2.5 Korean (`ko`) — 대한민국

- **App Name** *(28 / 30 chars)*:
  `DuoShelf - 듀오 & 라이브 잠금화면 DIY`
- **Subtitle** *(20 / 30 chars)*:
  `듀얼 레이어 선반·사진·손글씨 메모장`
- **Keywords** *(85 / 100 chars)*:
  `배경화면,홈화면,선반,진열장,폴더블,폴라로이드,포토카드,메모지,손그림,3D스티커,라이브배경,3D배경,폰꾸,다꾸,커플배경,반려동물,데스크테리어,테마,DIY`
- **Promotional Text** *(101 / 170 chars)*:
  `얼리버드 평생 소장 ₩4,400! 잠금 화면을 나만의 캐비닛 문으로 꾸미고, 펼치거나 잠금 해제하면 앱 아이콘이 선반 위에 딱 맞는 입체 진열장이 열립니다. 구독·데이터 수집 제로.`
- **Description**:
```text
잠금 화면과 홈 화면을 하나의 '커버(Cover) + 내부(Inside)' 입체 공간으로 완성해 보세요.

닫거나 잠긴 상태에서는 폴라로이드 사진, 손글씨·낙서 메모지, 실시간 3D 플립 캘린더, 홀로그램 CD, 3D 클레이 스티커로 꾸민 캐비닛 문이 펼쳐집니다. 기기를 펼치거나 잠금을 해제하는 순간, 홈 화면 앱 아이콘 그리드에 정확히 맞춰진 조명 진열장이 등장해 짜릿한 반전 매력을 선사합니다. 폴더블 듀얼 디스플레이와 일반 바형 기기 모두 완벽하게 지원합니다.

[내부 구조까지 모두 다른 6가지 머티리얼 스킨]
· 크림 다이어리 (무료): 페블 가죽 커버 + 샴페인 골드 6공 바인더 / 세로형 가죽 클립보드
· 월넛 우드 (무료): 세로 루버 원목 도어 + 갤러리 스타일 비대칭 우드 진열장
· 매트 블랙 (Pro): 리브 패턴 매트 블랙 캐리어 + X자 스트랩 트렁크 내부
· 24K 골드 (Pro): 브러시드 24K 골드 금고 + 모듈형 에스프레소 벨벳 주얼리 트레이
· 클리어 아크릴 (Pro): 아이스블루 반투명 아크릴 도어 + 프레임리스 글래스 쇼케이스
· 사이버 네온 (Pro): 메카 해치 도어 + 시안/마젠타 듀얼 홀로그램 HUD 베이
※ 모든 Pro 스킨은 저장 전까지 캔버스에서 무료로 마음껏 미리 입혀볼 수 있습니다.

[어떻게 꾸며도 감각적인 폰꾸 DIY 스튜디오]
· 사진 & 4종 액자: 폴라로이드, 35mm 필름, 찢은 종이, 프레임 없음 중 자유롭게 선택하고 회전·교체하세요.
· 손글씨 & 3색 낙서 메모: 포스트잇, 크라프트지, 모눈종이, 영수증 4종 용지와 마스킹 테이프/자석 장식, 타이핑 + 3색 손그림 낙서(실행 취소 지원).
· 36종 3D 클레이 스티커: 커플, 반려동물, 데스크테리어, 레트로 4가지 테마. 통일된 상단 조명의 부드러운 그림자를 자동 적용해 자연스럽게 어우러집니다.
· 히어로 소품: 오늘 날짜가 자동 반영되는 3D 플립 캘린더와 홀로그램 CD 케이스.
· 내부 듀얼 모드: '아이템 선반'에서 소품을 골라 문으로 날려 붙이고, 홈 화면 저장 시에는 깔끔한 '홈 배경' 선반만 렌더링됩니다.

[실기기 가림 미리보기 & 3단계 정밀 픽셀 내보내기]
· 실시간 오버레이: 잠금 화면 시계·다이내믹 아일랜드·하단 버튼과 홈 화면 기본/큰 아이콘(라벨 없음)·Dock을 겹쳐 보며 선반 높이와 배경 어둡기를 미세 조정하세요.
· 스마트 페어 저장: 일반 기기는 2장 세트, 폴더블 기기는 외부 잠금 화면 + 내부 와이드 진열장(선택 시 3번째 외부 세로형 홈 선반 포함)을 한 번에 저장합니다.
· 3가지 내보내기 옵션:
  1. 기본 정지화 (무료): 워터마크 없는 원본 해상도 정지 배경화면 세트.
  2. 3D 공간 (무료, 지원 OS): 자이로스코프 기반 '공간 장면(Spatial Scene)'에 맞춘 입체 구도 최적화.
  3. Live 라이브 (Pro): 스킨 재질별 60fps 1.8초 빛 흐름 Live 배경화면. 시작과 끝 프레임이 정지 상태와 완벽히 일치해 끊김이 없습니다.

[구독 없는 평생 소장 · 개인정보 수집 제로]
· 무료 버전으로도 크림 다이어리·월넛 스킨, 기본 스티커, 손글씨 메모, 고화질 정지 배경화면을 무제한 저장할 수 있습니다.
· DuoShelf Pro는 1회 평생 구매(가족 공유 지원, 정기 구독 없음)로 전체 6종 스킨, Pro 스티커, 60fps Live 배경화면 및 향후 출시될 모든 테마 팩을 영구 잠금 해제합니다.
· 회원가입, 광고, 분석 SDK 없는 100% 온디바이스 앱입니다.
```
- **What's New (Version 1.0)**:
```text
DuoShelf 1.0 정식 출시!
· 첫 번째 '쇼케이스 선반' 테마: 6가지 고대비 스킨과 바로 꾸밀 수 있는 스타터 프리셋 제공.
· 폴라로이드 사진, 4종 용지 손글씨·낙서 메모, 36종 3D 클레이 스티커, 실시간 플립 캘린더 & 홀로그램 CD 지원.
· 잠금 화면 시계 및 홈 화면 기본/큰 아이콘 선반 실시간 보정, 기본·3D 공간·60fps Live 내보내기 지원.
· 일반 기기 및 폴더블 와이드 디스플레이(선택 3번째 외부 홈 화면 포함) 정밀 지원.
```

---

## 3. In-App Purchase & Regional Pricing Matrix

Configured in `DuoShelf/Resources/DuoShelf.storekit` (`version 4.0`) and mirrored in App Store Connect:

| Property | Value |
| :--- | :--- |
| **Product ID** | `app.duoshelf.pro.lifetime` |
| **Reference Name** | `DuoShelf Pro Lifetime` |
| **Type** | Non-Consumable (One-time purchase, zero subscription) |
| **Family Sharing** | Enabled (`true`) |
| **StoreKit Framework** | StoreKit 2 (`Product.products`, `Transaction.updates`, `Transaction.currentEntitlements`, `AppStore.sync()`) |

### 3.1 Regional Pricing Tiers (PRD §4.2)

Set US `$2.99` as base price and configure regional equalizations / manual storefront overrides in App Store Connect to hit psychological price points:

| Storefront | Currency | Early-Bird V1.0 Launch Price | Planned Post-Expansion Price (V1.2+) | Notes |
| :--- | :--- | :--- | :--- | :--- |
| **China Mainland (`CHN`)** | CNY | **¥18** | ¥28 | Manual storefront price override for clean psychological tier |
| **United States (`USA`)** | USD | **$2.99** | $4.99 | Base reference tier (`displayPrice: "2.99"` in `.storekit`) |
| **Taiwan (`TWN`)** | TWD | **NT$90** | NT$150 | Aligned with `$2.99` Apple tier |
| **Japan (`JPN`)** | JPY | **¥480** | ¥780 | Psychological tier per PRD §4.2 |
| **South Korea (`KOR`)** | KRW | **₩4,400** | ₩6,600 | Psychological tier per PRD §4.2 |

### 3.2 App Store Connect IAP Localizations (Display Name <= 30 chars, Description <= 55 chars)

| Locale | Display Name | App Store Connect Description *(<= 55 chars)* |
| :--- | :--- | :--- |
| `en-US` | `DuoShelf Pro (Lifetime)` *(23)* | `All 6 skins, 60fps Live sweeps, Pro stickers & packs.` *(53)* |
| `zh-Hans` | `DuoShelf Pro 永久买断` *(17)* | `解锁全部6套皮肤、实况流光壁纸、Pro贴纸及未来全部主题包。` *(30)* |
| `zh-Hant` | `DuoShelf Pro 永久買斷` *(17)* | `解鎖全部6套皮膚、實況流光桌布、Pro貼紙及未來全部主題包。` *(30)* |
| `ja` | `DuoShelf Pro（買い切り）` *(18)* | `全6スキン・Live流光壁紙・Proステッカー・今後の全パック解放。` *(34)* |
| `ko` | `DuoShelf Pro (평생 소장)` *(20)* | `전체 6종 스킨, Live 배경화면, Pro 스티커 및 향후 모든 팩 해제.` *(42)* |

> Note: `DuoShelf/Resources/DuoShelf.storekit` contains matching localized product names and fuller descriptive copy across `en_US`, `zh_CN`, `zh_TW`, `ja_JP`, and `ko_KR` for Xcode StoreKit Simulator testing.

---

## 4. App Privacy ("Data Not Collected") Checklist

In App Store Connect → **App Privacy**:

1. **Privacy Policy URL**: Paste hosted `https://<your-domain>/privacy.html` (source: `docs/site/privacy.html`).
2. **Data Collection Questionnaire**:
   - *"Do you or your third-party partners collect data from this app?"* → **No, we do not collect data from this app.**
   - Confirm resulting App Store badge displays: **Data Not Collected**.
3. **Permission & Architecture Verification**:
   - [x] Zero third-party runtime packages or SDKs (zero analytics, crash, ad, or attribution frameworks).
   - [x] Zero custom backend servers or user accounts.
   - [x] Photo import uses Apple's out-of-process system `PhotosPicker` (never requests `NSPhotoLibraryUsageDescription` full-library read access).
   - [x] Wallpaper export requests write-only `NSPhotoLibraryAddUsageDescription`, localized across all 5 languages in `DuoShelf/Resources/InfoPlist.xcstrings`.
   - [x] Local files reside strictly in the app sandbox & App Group (`group.app.duoshelf.shared`).
   - [x] `ITSAppUsesNonExemptEncryption = false` set in `Info.plist`.

---

## 5. Commercial & Legal Compliance Checklist

### 5.1 Apple Small Business Program (15% Commission)
- [ ] Verify Apple Developer Account Holder enrollment and ensure prior-year App Store proceeds are under $1M USD.
- [ ] Submit the **App Store Small Business Program** enrollment form at `developer.apple.com/app-store/small-business-program/` **before public launch** (takes ~2–15 days to approve).
- [ ] Verify Paid Applications Agreement, tax forms (W-8BEN / W-9), and banking details are **Active** in App Store Connect → Business.

### 5.2 StoreKit 2 & Apple Offer Codes Compliance (Guidelines 3.1.1 & 2.3.1)
- [x] **100% Apple IAP**: All monetization flows exclusively through Apple StoreKit 2 (`app.duoshelf.pro.lifetime`). Zero external checkout links, zero Stripe/WeChat/Alipay mentions, zero custom license keys.
- [x] **Official Offer Codes Only**: One-time purchase Offer Codes are generated solely in App Store Connect and redeemed via Apple's native SwiftUI `.offerCodeRedemption(isPresented:)` sheet inside the app.
- [x] **Non-Resale Policy**: Offer Codes are strictly used for free promotional distribution (TestFlight Duo beta testers, Xiaohongshu / social giveaways, KOL review units) and are **never sold** on third-party marketplaces (Taobao, Xianyu, Gumroad, etc.).
- [x] **Transparent Paywall & Free Fallback**:
  - Paywall clearly displays localized price (`product.displayPrice`), *"One-time purchase · No subscription"*, **Restore Purchases**, **Redeem Code**, and **"Use free skin and save still images"** fallback.
  - Free features (Cream White, Walnut, base stickers, notes/doodles, Standard & iOS 26+ Spatial 3D still exports) work completely without purchasing.
  - Paywall accurately lists Pro perks (does **not** claim Spatial 3D as a Pro-only perk).

---

## 6. App Review Notes (Copy-Paste Ready for App Store Connect)

```text
Thank you for reviewing DuoShelf!

1. NO SIGN-IN OR ACCOUNT REQUIRED
DuoShelf runs 100% on-device with no login, no backend server, and no data collection.

2. TESTING DUAL-LAYER WORKSPACE & EXPORT
- Launch directly into a ready-made starter cabinet preset.
- Switch between the Cover (Lock Screen door) and Inside (Home Screen shelf) views using the door button or swipe/fold controls.
- Tap the eye icon to preview Lock Screen clock occlusion and Home Screen icon grid alignment (Standard and iOS 18+ Large icons).
- Tap "Save Wallpaper" to test export tiers:
  * Standard (Free): saves lossless paired wallpapers to Photos.
  * 3D (Free, shown on iOS 26+ only; automatically hidden on iOS 17–25): saves depth-tuned stills for iOS Spatial Scene.
  * Live (Pro): synthesizes a 1.8s 60fps HEVC Live Photo with per-skin light sweep shaders and saves directly to Photos.
  * Foldable Device Mode: selecting the foldable profile enables an optional toggle to save a 3rd "Outer Home Screen" vertical wallpaper.

3. TESTING IN-APP PURCHASE (STOREKIT 2) & OFFER CODES
- All 6 material skins (2 Free: Cream White, Walnut; 4 Pro: Matte Black, 24K Gold, Clear Acrylic, Cyber Gradient) can be previewed freely on the canvas.
- Selecting a Pro skin/sticker or the "Live" export tier and tapping "Save to Photos" presents the DuoShelf Pro lifetime unlock sheet (`app.duoshelf.pro.lifetime`, Non-Consumable, Family Sharing enabled).
- Reviewers can test:
  a) Sandbox purchase via "Unlock Pro"
  b) "Restore Purchases" (`AppStore.sync()`)
  c) "Redeem Code" (invokes Apple's native StoreKit `.offerCodeRedemption` sheet for official App Store Connect Offer Codes)
  d) "Use free skin and save still images" (cleanly falls back to free skin and exports without purchasing)

4. PHOTOS PERMISSION
- Importing photos into frames uses Apple's privacy-preserving PhotosPicker (no full-library read permission is requested).
- Exporting finished wallpapers requests write-only permission (`NSPhotoLibraryAddUsageDescription`) strictly to save the generated wallpapers to the user's Photos library.
```

---

## 7. Pre-Launch & Launch Marketing Playbook (PRD §5)

### T-2 Weeks: Build in Public & Beta Recruitment (Xiaohongshu / X)
1. Publish 2–3 native build-in-public devlogs showing:
   - Tactile 3D door-open transitions and 24K Gold / Matte Black / Cream White shader detail.
   - Real-device clock & Home Screen icon shelf alignment calibration.
2. Recruit **20 early foldable (iPhone Duo) owners** for TestFlight beta verification:
   - Verify outer cover (`1398 × 2034`), unfolded wide inside (`2853 × 2007`), and optional 3rd outer home wallpaper on real hardware.
   - Reward verified testers who share feedback/real-device photos with an official free Apple **Offer Code** upon launch.

### Launch Week (Week 1): 3 Core Short-Video & Carousel Formats
Produce cleanly with visual-first pacing on **Xiaohongshu**, then export text-free / English-subtitled edits directly to **TikTok, Instagram Reels, X, and Threads**:
1. **3-Second High-Contrast Unfold / Unlock Hook**:
   - Decorated Lock Screen door → wake screen triggers 60fps Live light sweep → unfold/unlock straight into icons standing cleanly on illuminated shelves.
2. **"Works on Every Standard iPhone Too" Conversion Post**:
   - Directly captures tall-screen viewers commenting on foldable videos, spotlighting the symmetric Cream Leather Clipboard & Walnut Cabinet lock-to-home reveal.
3. **3 Save-Worthy Lifestyle Carousels (9-Grid)**:
   - *Long-Distance Couple Memory Locker* (Polaroids + handwritten notes + couple charms)
   - *Pet Polaroid Showcase* (pet photos + paw/corgi/cat clay stickers)
   - *Minimalist Matte-Black Desk Setup* (dark luggage interior + flip calendar + holographic CD)

### Post-Launch Retention & V1.1 / V1.2 Wave Peaks
- Pin download comment highlighting **Free Download + Free Skins + Zero Watermark Still Export**.
- Run periodic community showcase giveaways rewarding user setups with official Apple **Offer Codes**.
- Time secondary promotional waves around **V1.1** (Pseudo-Transparent Interactive Todo Sticky-Note Widget + iOS 18 ControlWidget + 2nd ThemePack) and **V1.2** (StandBy Horizontal Frame + 9:16 3D Unfold Share Video Export + 3rd ThemePack).
