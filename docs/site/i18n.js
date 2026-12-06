/* DuoShelf Static Site Localization (en, zh-Hans, zh-Hant, ja, ko)
   Zero dependencies — works on GitHub Pages, Cloudflare Pages, and local file:// preview. */

(function () {
  "use strict";

  const SUPPORTED = ["en", "zh-Hans", "zh-Hant", "ja", "ko"];
  const STORAGE_KEY = "duoshelf_site_lang";

  const TRANSLATIONS = {
    en: {
      "meta.title.home": "DuoShelf — Dual-Layer Tactile Wallpaper Studio",
      "meta.title.privacy": "Privacy Policy — DuoShelf",
      "meta.title.support": "Support & FAQ — DuoShelf",

      "brand.name": "DuoShelf",
      "nav.home": "Overview",
      "nav.privacy": "Privacy",
      "nav.support": "Support",

      "home.eyebrow": "iOS 17+ · Dual-Layer Wallpaper Studio",
      "home.title": "Two tactile layers. One seamless unfold.",
      "home.lead": "Decorate your Lock Screen as a physical cabinet door filled with Polaroid photos, handwritten notes, and 3D clay charms—then open or unlock into an icon-aligned showcase shelf built for iPhone Duo and every iPhone.",
      "home.cta.support": "Setup Guide & FAQ",
      "home.cta.privacy": "Read Privacy Policy",
      "home.door.open": "Open Cabinet Door",
      "home.door.close": "Close Cabinet Door",
      "home.door.note": "Coffee @ 3pm ☕",
      "home.door.caption": "Interactive preview · Cover ↔ Inside",

      "home.skins.title": "Six High-Contrast Material Skins",
      "home.skins.lead": "Every skin pairs a tactile exterior door with a distinct unfolded interior architecture. Try all six freely on the canvas before exporting.",
      "skin.cream": "Cream White",
      "skin.walnut": "Walnut",
      "skin.black": "Matte Black",
      "skin.gold": "24K Gold",
      "skin.acrylic": "Clear Acrylic",
      "skin.cyber": "Cyber Gradient",
      "tier.free": "Free",
      "tier.pro": "Pro",

      "home.pillars.title": "Crafted for Spatial Contrast & Privacy",
      "home.pillar1.title": "Cover + Inside Architecture",
      "home.pillar1.body": "Calibrated for standard iPhones and iPhone Duo's wide unfolded display, with live Lock Screen clock & Home Screen icon grid calibration.",
      "home.pillar2.title": "Standard, 3D & 60fps Live Export",
      "home.pillar2.body": "Export exact-pixel still pairs for free, compose Spatial Scene 3D stills on iOS 26+, or synthesize 60fps zero-jump Live light sweeps with Pro.",
      "home.pillar3.title": "Zero Tracking, 100% On-Device",
      "home.pillar3.body": "No accounts, no analytics, no ad SDKs, and no external servers. Your photos, notes, and projects never leave your iPhone.",

      "home.links.privacy.title": "Privacy Policy",
      "home.links.privacy.body": "Data Not Collected — review our full on-device privacy commitment, write-only Photos access, and StoreKit 2 purchasing model.",
      "home.links.privacy.cta": "View Privacy Policy →",
      "home.links.support.title": "Support & Troubleshooting",
      "home.links.support.body": "Step-by-step wallpaper setup, Live Photo & 3D Spatial Scene tips, iPhone Duo 3rd wallpaper guide, and Offer Code redemption.",
      "home.links.support.cta": "Open Support Center →",

      "privacy.eyebrow": "App Privacy · Data Not Collected",
      "privacy.title": "Privacy Policy",
      "privacy.lead": "DuoShelf is built to run completely on your device. We do not collect, transmit, sell, or share any personal data.",
      "privacy.updated": "Effective Date: December 2026 · Applies to DuoShelf for iOS",
      "privacy.badge1.title": "Zero Data Collected",
      "privacy.badge1.body": "No accounts, telemetry, usage analytics, or crash profiling sent off-device.",
      "privacy.badge2.title": "On-Device Storage",
      "privacy.badge2.body": "All works, photos, and doodles stay strictly inside your iPhone sandbox.",
      "privacy.badge3.title": "Photos Write-Only",
      "privacy.badge3.body": "Only requests add-only permission to save exported wallpapers.",
      "privacy.badge4.title": "Apple StoreKit 2",
      "privacy.badge4.body": "Purchases and Offer Codes are handled directly by Apple.",

      "privacy.s1.title": "1. Zero Data Collection",
      "privacy.s1.p1": "DuoShelf does not require sign-up or login, does not operate any custom backend server, and does not embed any third-party advertising, tracking, or analytics SDKs. In Apple App Store Connect privacy disclosures, DuoShelf declares \"Data Not Collected.\"",
      "privacy.s2.title": "2. Local On-Device Storage & App Group",
      "privacy.s2.p1": "Your saved cabinet layouts, imported photo copies, sticky note text, and doodle strokes are stored locally in your device's private iOS sandbox and shared App Group container (group.app.duoshelf.shared) solely to support local persistence and Home Screen widgets.",
      "privacy.s2.p2": "If iCloud Backup is enabled in your iOS device settings, Apple may include your local app container in your encrypted personal device backup under Apple's privacy policy. DuoShelf itself cannot view or access those backups.",
      "privacy.s3.title": "3. Photos Library Access",
      "privacy.s3.p1": "Selecting photos for Polaroid or film frames uses Apple's privacy-preserving system PhotosPicker, which gives DuoShelf access only to the exact images you explicitly select—never to your full photo library.",
      "privacy.s3.p2": "When exporting finished wallpapers, DuoShelf requests write-only Photos permission (Add Photos Only / NSPhotoLibraryAddUsageDescription) strictly to save your rendered images and Live Photos into your Photos library.",
      "privacy.s4.title": "4. In-App Purchases & Offer Codes",
      "privacy.s4.p1": "DuoShelf Pro is a one-time non-consumable purchase processed exclusively through Apple's StoreKit 2 framework. Official promotional Offer Codes are redeemed directly through Apple's native StoreKit sheet. DuoShelf never receives or stores your Apple ID, payment card details, or billing address.",
      "privacy.s5.title": "5. Third-Party Services & Network Requests",
      "privacy.s5.p1": "DuoShelf contains zero third-party runtime dependencies. The only network traffic initiated while using the app comes from Apple's system StoreKit framework when loading localized pricing, completing a purchase, restoring purchases, or redeeming an Apple Offer Code.",
      "privacy.s6.title": "6. Children's Privacy & Data Deletion",
      "privacy.s6.p1": "Because DuoShelf collects no personal information from anyone, it is safe for users of all ages. You remain in full control of your local creations: deleting a project inside the app removes its local files immediately, and uninstalling DuoShelf permanently deletes all locally stored data from your device.",
      "privacy.s7.title": "7. Policy Updates & Contact",
      "privacy.s7.p1": "If future versions introduce optional cloud features, this Privacy Policy will be updated before any change takes effect. Questions about privacy? Contact us at support@duoshelf.app.",

      "support.eyebrow": "DuoShelf Help Center",
      "support.title": "Support & Setup Guide",
      "support.lead": "Everything you need to align shelves, activate Live light sweeps or 3D Spatial Scenes, configure iPhone Duo, and manage DuoShelf Pro.",
      "support.quick.title": "2-Step Wallpaper Setup",
      "support.quick.lead": "Every export saves numbered wallpapers directly to Photos so your Lock Screen door and Home Screen shelves pair effortlessly.",
      "support.step1.title": "Set Image ① on Lock Screen",
      "support.step1.body": "Open Image ① in Photos → tap Share → Use as Wallpaper. For Live export, make sure the Live icon (bottom-left) is on; for 3D export on iOS 26+, tap the hexagon button (bottom-right).",
      "support.step2.title": "Pair Image ② on Home Screen",
      "support.step2.body": "Tap Add → choose Customize Home Screen → tap Photos (bottom-left) → pick Image ② → turn OFF Blur (bottom-right) and avoid pinching to zoom → tap Done.",
      "support.step3.title": "Optional ③ for iPhone Duo",
      "support.step3.body": "If you enabled \"Also save outer Home Screen (3rd image)\", fold your iPhone Duo and assign Image ③ to your outer Home Screen so both folded and unfolded screens stay aligned.",

      "support.faq.title": "Frequently Asked Questions",

      "faq.q1": "Why does my Home Screen wallpaper look blurry or slightly shifted?",
      "faq.a1.p1": "When customizing the Home Screen in iOS, Apple enables a subtle \"Blur\" toggle by default and may apply a slight zoom.",
      "faq.a1.p2": "In Step 2 (Customize Home Screen → Photos → select Image ②), tap the Blur button in the bottom-right corner to turn it OFF, and confirm you haven't pinched-in on the preview before tapping Done. DuoShelf pre-compensates exact pixel ratios so shelves align cleanly under your icons.",

      "faq.q2": "How do Live Photo light sweeps work on the Lock Screen?",
      "faq.a2.p1": "DuoShelf Pro renders a 1.8-second 60fps HEVC Live Photo tailored to each skin's material shader (refractive glint on 24K Gold & Acrylic, soft warm glide on Matte Black & Walnut, neon pulse on Cyber Gradient, silk sheen on Cream White). Its first and last frames return strictly to rest so there is zero jump when the animation completes.",
      "faq.a2.p2": "When setting Image ① via Photos → Share → Use as Wallpaper, verify that the Live Photo icon in the bottom-left corner is active (not crossed out). Note that iOS automatically pauses Live wallpapers while Low Power Mode is enabled.",

      "faq.q3": "How do I enable the free 3D Spatial Scene tier (iOS 26+)?",
      "faq.a3.p1": "The 3D export tier is completely free on iOS 26 and later (it is automatically hidden on iOS 17–25). It tunes layer separation and keeps key elements clear of the clock region for Apple's gyroscope-driven Spatial Scene.",
      "faq.a3.p2": "After saving Image ①, go to Photos → Share → Use as Wallpaper and tap the hexagon Spatial Scene button in the bottom-right corner. Note: iOS currently does not allow Apple's Depth / Spatial Scene effect to stack simultaneously with Live Photo playback—choose either 3D or Live per wallpaper pair.",

      "faq.q4": "How does the 3rd wallpaper work on iPhone Duo?",
      "faq.a4.p1": "By default, iPhone Duo exports 2 core images: ① Outer Cover Lock Screen (1398 × 2034) and ② Wide Unfolded Inside Cabinet (2853 × 2007).",
      "faq.a4.p2": "Before tapping Save to Photos, switch on \"Also save outer Home Screen (3rd image)\" to render ③ Outer Home—a vertical icon-aligned shelf matching your chosen skin for when you unlock iPhone Duo while folded.",

      "faq.q5": "My app icons don't sit right on the shelves—how do I calibrate?",
      "faq.a5.p1": "Inside DuoShelf's workspace, tap the Preview eye icon while viewing the Inside layer to overlay the live iOS App Grid and Dock.",
      "faq.a5.p2": "Match the icon size toggle to your system setting (Standard Icons vs. iOS 18+ Large Icons without labels), then drag the Shelf Position slider slightly up or down until your icons rest snugly on each shelf. You can also adjust Dim Home Screen if you prefer higher icon legibility.",

      "faq.q6": "How do I restore DuoShelf Pro or redeem an Apple Offer Code?",
      "faq.a6.p1": "DuoShelf Pro is a one-time lifetime unlock with Family Sharing enabled—no subscriptions. To restore it on a new iPhone or after reinstalling, open DuoShelf → Projects/Settings or the Pro sheet and tap \"Restore Purchases\" while signed in to the same Apple Account.",
      "faq.a6.p2": "To redeem an official Apple Offer Code (from TestFlight beta testing or community giveaways), tap \"Redeem Code\" inside the Pro or Settings sheet to open Apple's native StoreKit redemption modal. Official Offer Codes are strictly promotional and never sold outside the App Store.",
      "faq.a6.p3": "Want to try Pro skins without buying? You can test every skin on the canvas for free, and tap \"Use free skin and save still images\" on the paywall anytime to export cleanly with a free skin.",

      "faq.q7": "DuoShelf says it cannot save to Photos—how do I fix permission?",
      "faq.a7.p1": "DuoShelf only asks for \"Add Photos Only\" permission. If it was declined earlier, open iOS Settings → Privacy & Security → Photos → DuoShelf and select \"Add Photos Only\", then return to DuoShelf and tap Save to Photos again.",

      "support.contact.title": "Need More Help?",
      "support.contact.body": "Email us with your iPhone model, iOS version, and DuoShelf version (plus a screenshot if it's a shelf alignment question). We typically reply within 1–2 business days.",
      "support.contact.note": "Placeholder support email — update before public release.",

      "footer.copy": "© 2026 DuoShelf. Crafted natively for iOS.",
      "footer.privacy": "Privacy Policy",
      "footer.support": "Support & FAQ",
      "footer.home": "Overview"
    },

    "zh-Hans": {
      "meta.title.home": "DuoShelf 折柜 — 双层空间 DIY 互动壁纸工作室",
      "meta.title.privacy": "隐私政策 — DuoShelf 折柜",
      "meta.title.support": "技术支持与常见问题 — DuoShelf 折柜",

      "brand.name": "DuoShelf 折柜",
      "nav.home": "产品概览",
      "nav.privacy": "隐私政策",
      "nav.support": "帮助与支持",

      "home.eyebrow": "iOS 17+ 原生 · 双层空间壁纸工作室",
      "home.title": "表层柜门，里层展示架，开合一瞬间。",
      "home.lead": "把锁屏装扮成贴满拍立得照片、手写涂鸦便签与 3D 黏土挂件的实体柜门；展开或解锁，立刻进入隔板精准对齐 App 图标的桌搭陈列柜——同时适配 iPhone Duo 与全系直板 iPhone。",
      "home.cta.support": "壁纸设置指南与 FAQ",
      "home.cta.privacy": "查看隐私政策",
      "home.door.open": "打开柜门预览",
      "home.door.close": "合上柜门预览",
      "home.door.note": "下午三点喝咖啡 ☕",
      "home.door.caption": "互动体验 · 表层封面 ↔ 里层展示柜",

      "home.skins.title": "6 套高反差材质皮肤",
      "home.skins.lead": "每套皮肤外壳与内折架构完全独立定制、零雷同。所有皮肤均可在画布内免费试穿预览。",
      "skin.cream": "奶油手账",
      "skin.walnut": "胡桃木柜",
      "skin.black": "磨砂黑箱",
      "skin.gold": "24K 纯金",
      "skin.acrylic": "透明亚克力",
      "skin.cyber": "赛博渐变",
      "tier.free": "免费",
      "tier.pro": "Pro",

      "home.pillars.title": "为空间反差与零隐私负担而生",
      "home.pillar1.title": "表层 + 里层统一架构",
      "home.pillar1.body": "精准校准主流直板 iPhone 与 iPhone Duo 宽幅展开屏，支持锁屏时钟与主屏图标网格实时遮挡校验。",
      "home.pillar2.title": "普通 / 3D / 60fps Live 三档导出",
      "home.pillar2.body": "免费导出原分辨率高清静图对与 iOS 26+ 3D 空间场景构图；升级 Pro 永久解锁 60fps 零跳变实况流光壁纸。",
      "home.pillar3.title": "零数据收集，100% 本地运行",
      "home.pillar3.body": "无账号、无统计埋点、无第三方广告 SDK、无自建后台。你的照片、便签与作品永远只留在你的 iPhone 本地。",

      "home.links.privacy.title": "隐私政策",
      "home.links.privacy.body": "App Store 隐私标注「不收集用户数据」——了解本地沙盒存储、仅写入相册权限与 StoreKit 2 支付机制。",
      "home.links.privacy.cta": "阅读隐私政策 →",
      "home.links.support.title": "帮助与常见问题",
      "home.links.support.body": "2 步设置壁纸图文指引、Live 实况与 3D 空间场景技巧、iPhone Duo 第 3 张外屏主屏、恢复购买与官方优惠码兑换。",
      "home.links.support.cta": "进入帮助中心 →",

      "privacy.eyebrow": "App 隐私说明 · 不收集用户数据",
      "privacy.title": "隐私政策",
      "privacy.lead": "DuoShelf 折柜完全在你的设备本地运行。我们不收集、不上传、不出售也不向任何第三方共享你的个人数据。",
      "privacy.updated": "生效日期：2026 年 12 月 · 适用于 DuoShelf 折柜 iOS 版",
      "privacy.badge1.title": "零数据收集",
      "privacy.badge1.body": "无需登录账号，不上传行为统计、设备指纹或崩溃分析。",
      "privacy.badge2.title": "纯本地存储",
      "privacy.badge2.body": "所有作品、照片与涂鸦仅存于你的 iPhone 本地沙盒。",
      "privacy.badge3.title": "相册仅写入权限",
      "privacy.badge3.body": "仅在保存壁纸时申请「仅添加照片」权限，不扫描相册。",
      "privacy.badge4.title": "Apple StoreKit 2",
      "privacy.badge4.body": "内购买断与官方优惠码全程由苹果官方系统处理。",

      "privacy.s1.title": "一、零数据收集承诺",
      "privacy.s1.p1": "DuoShelf 折柜无须注册或登录账号，不运营任何自建业务服务器，亦未集成任何第三方广告、追踪或数据分析 SDK。我们在 App Store 隐私信息中如实声明为「不收集数据（Data Not Collected）」。",
      "privacy.s2.title": "二、本地存储与 App Group 共享容器",
      "privacy.s2.p1": "你保存的柜门布局、导入的照片副本、便签文字与涂鸦笔迹全部存储在设备本地的 iOS 应用沙盒及 App Group 共享目录（group.app.duoshelf.shared）中，仅用于本地作品管理及同设备桌面小组件联动。",
      "privacy.s2.p2": "若你在 iOS 系统设置中开启了 iCloud 云备份，苹果系统可能会依据苹果隐私政策将应用本地目录纳入你的加密个人备份中，开发者无法查看或访问该备份。",
      "privacy.s3.title": "三、照片图库权限说明",
      "privacy.s3.p1": "导入拍立得或胶片照片时，DuoShelf 折柜调用苹果原生隐私保护选择器（PhotosPicker），应用仅能读取你主动勾选的单张图片，无法访问或遍历你的整个相册。",
      "privacy.s3.p2": "导出完成后的壁纸时，应用仅请求「仅添加照片」写入权限（NSPhotoLibraryAddUsageDescription），专门用于将渲染好的静态壁纸与 Live Photo 写入系统相册。",
      "privacy.s4.title": "四、应用内购买与苹果官方优惠码",
      "privacy.s4.p1": "DuoShelf Pro 为一次性永久买断的非消耗型内购，全程由苹果 StoreKit 2 框架处理；官方活动或内测赠送的优惠码亦通过苹果系统原生兑换面板完成。我们不会接触或保存你的 Apple 账户、付款方式或账单信息。",
      "privacy.s5.title": "五、第三方服务与网络通信",
      "privacy.s5.p1": "DuoShelf 折柜零第三方运行时依赖。使用过程中的全部网络通信均仅来自苹果系统 StoreKit 框架，用于拉取所在地区价格、完成内购、恢复购买或兑换苹果官方优惠码。",
      "privacy.s6.title": "六、儿童隐私与数据删除",
      "privacy.s6.p1": "鉴于本应用不收集任何年龄段用户的个人数据，各年龄层用户均可安心使用。你对本地作品拥有完全控制权：在应用内删除作品将立即清除对应本地文件；卸载 DuoShelf 折柜将永久清除设备上全部本地数据。",
      "privacy.s7.title": "七、政策更新与联系我们",
      "privacy.s7.p1": "若未来版本新增可选云端同步能力，我们将在功能上线前更新本隐私政策并清晰告知。如有任何隐私疑问，请发送邮件至 support@duoshelf.app。",

      "support.eyebrow": "DuoShelf 折柜帮助中心",
      "support.title": "技术支持与常见问题",
      "support.lead": "涵盖 2 步壁纸设置、Live 流光与 3D 空间场景技巧、iPhone Duo 第 3 张外屏主屏、隔板校准及 Pro 权益恢复。",
      "support.quick.title": "2 步完成双层壁纸设置",
      "support.quick.lead": "每次导出都会按序号将高清壁纸写入系统相册，照着下面两步即可让锁屏柜门与主屏隔板无缝衔接。",
      "support.step1.title": "第一步：将图 ① 设为锁屏",
      "support.step1.body": "在相册打开图 ① → 分享 → 用作墙纸。若为 Live 档，请确认左下角「实况」图标已开启；若为 iOS 26+ 的 3D 档，请点击右下角六边形按钮开启空间场景。",
      "support.step2.title": "第二步：将图 ② 设为自定主屏",
      "support.step2.body": "点击右上角「添加」→ 选择「自定主屏幕」→ 点左下角「照片」选中图 ② → 关闭右下角「模糊」并避免双指缩放 → 点击「完成」。",
      "support.step3.title": "iPhone Duo 可选第 ③ 张",
      "support.step3.body": "若导出时勾选了「同时保存外屏主屏壁纸（第 3 张）」，合上折叠屏后将图 ③ 设为外屏主屏，即可在合盖与展开状态下双双实现图标稳站隔板。",

      "support.faq.title": "常见问题解答",

      "faq.q1": "为什么设置完主屏壁纸后感觉变模糊，或者隔板稍微错位？",
      "faq.a1.p1": "iOS 在「自定主屏幕」时默认会开启壁纸模糊效果，且轻微拖动或缩放预览图会导致系统裁切偏移。",
      "faq.a1.p2": "请在第二步选中图 ② 后，务必点击右下角的「模糊」按钮将其关闭，同时不要手动双指缩放画面，直接点击「完成」。DuoShelf 折柜已按机型物理像素精准补偿比例，保持原图比例即可精准对齐。",

      "faq.q2": "Live 实况流光壁纸在锁屏上怎么触发？有哪些注意事项？",
      "faq.a2.p1": "DuoShelf Pro 会针对不同材质皮肤离屏合成 1.8 秒 60fps HEVC 实况壁纸（24K 纯金与亚克力为锐利折射扫光、磨砂黑与胡桃木为柔和晨光掠过、赛博渐变为霓虹脉冲、奶油白为丝绸斜向柔光），首末帧严格归零至静态态，播放结束零跳变。",
      "faq.a2.p2": "在相册中将图 ① 用作墙纸时，请确认预览界面左下角的「实况」图标处于开启状态（未划斜线）。另外请注意：iOS 开启「低电量模式」时系统会自动暂停锁屏实况播放。",

      "faq.q3": "免费的 3D 空间场景档位怎么开启？能和 Live 同时生效吗？",
      "faq.a3.p1": "3D 档位面向 iOS 26 及以上系统免费开放（iOS 26 以下机型会自动隐藏该选项）。导出时会强化前景层次并避开时钟区域，适配系统自带的陀螺仪「空间场景（Spatial Scene）」3D 视差。",
      "faq.a3.p2": "保存图 ① 后，在相册「用作墙纸」编辑页点击右下角六边形按钮即可开启。提示：目前 iOS 系统景深/空间场景无法与 Live Photo 实况动效同时叠加，建议按壁纸需求在 3D 或 Live 中二选一。",

      "faq.q4": "iPhone Duo 的「第 3 张外屏主屏壁纸」有什么用？",
      "faq.a4.p1": "iPhone Duo 默认一键导出 2 张核心壁纸：图 ① 外屏锁屏柜门（1398 × 2034）与图 ② 内屏展开宽幅展示柜（2853 × 2007）。",
      "faq.a4.p2": "在保存页勾选「同时保存外屏主屏壁纸（第 3 张）」后，还会额外生成一张同款皮肤的竖版外屏隔板主屏（图 ③），让你合盖单手解锁外屏时也能享受清爽的隔板桌搭。",

      "faq.q5": "App 图标和隔板差了一点点怎么微调？支持大图标模式吗？",
      "faq.a5.p1": "在编辑页切换到「里层」视图，点击顶部预览眼睛图标，即可实时叠加当前机型的 App 图标网格与底部 Dock 栏。",
      "faq.a5.p2": "根据你的系统桌面设置切换「标准图标」或 iOS 18+「大图标（无文字）」模式，再用「隔板位置」滑杆上下微调即可精确贴合；也可以拖动「主屏压暗」滑块让图标文字更清晰易读。",

      "faq.q6": "如何恢复已购买的 Pro，或兑换苹果官方优惠码（Offer Code）？",
      "faq.a6.p1": "DuoShelf Pro 为一次买断、永久有效并支持苹果「家人共享」，无任何订阅扣费。更换设备或重装后，只需登录同一 Apple 账户，打开应用内的项目/设置页或买断页点击「恢复购买」即可瞬间恢复。",
      "faq.a6.p2": "如果你通过 TestFlight 内测返图或官方社群抽奖获得了苹果官方 Offer Code，请点击买断页或设置页中的「兑换码」按钮，在弹出的苹果原生 StoreKit 兑换表单中输入代码即可。官方优惠码仅限免费赠送，严禁转售。",
      "faq.a6.p3": "如果暂时只想先体验付费皮肤效果，画布内可免费试穿所有皮肤，保存时点击「切回免费皮肤并导出静图」即可零门槛导出。",

      "faq.q7": "提示无法保存到相册怎么办？",
      "faq.a7.p1": "DuoShelf 折柜仅申请「仅添加照片」权限。若之前误点不允许，请前往 iOS「设置 → 隐私与安全性 → 照片 → DuoShelf 折柜」，勾选「仅添加照片」后返回应用重新保存即可。",

      "support.contact.title": "还需要进一步协助？",
      "support.contact.body": "欢迎发邮件告诉我们你的 iPhone 机型、iOS 系统版本与 DuoShelf 版本（如涉及隔板对齐问题，附上一张主屏截图会非常有帮助），我们通常会在 1–2 个工作日内回复。",
      "support.contact.note": "当前为占位支持邮箱，正式上架前请替换为实际客服地址。",

      "footer.copy": "© 2026 DuoShelf 折柜 · 纯原生打造于 iOS",
      "footer.privacy": "隐私政策",
      "footer.support": "帮助与支持",
      "footer.home": "产品概览"
    },

    "zh-Hant": {
      "meta.title.home": "DuoShelf 摺櫃 — 雙層空間 DIY 互動桌布工作室",
      "meta.title.privacy": "隱私權政策 — DuoShelf 摺櫃",
      "meta.title.support": "技術支援與常見問題 — DuoShelf 摺櫃",

      "brand.name": "DuoShelf 摺櫃",
      "nav.home": "產品概覽",
      "nav.privacy": "隱私權政策",
      "nav.support": "支援與常見問題",

      "home.eyebrow": "iOS 17+ 原生 · 雙層空間桌布工作室",
      "home.title": "表層櫃門，裡層展示架，開合一瞬間。",
      "home.lead": "把鎖定畫面佈置成貼滿拍立得照片、手寫塗鴉便籤與 3D 黏土掛件的實體櫃門；展開或解鎖，立刻進入層板精準對齊 App 圖示的桌搭陳列櫃——同時支援 iPhone Duo 與全系列直立式 iPhone。",
      "home.cta.support": "桌布設定指南與 FAQ",
      "home.cta.privacy": "檢視隱私權政策",
      "home.door.open": "打開櫃門預覽",
      "home.door.close": "關上櫃門預覽",
      "home.door.note": "下午三點喝咖啡 ☕",
      "home.door.caption": "互動預覽 · 表層封面 ↔ 裡層展示櫃",

      "home.skins.title": "6 套高反差材質皮膚",
      "home.skins.lead": "每套皮膚的外殼與內摺結構皆獨立打造、絕不重複。全部皮膚均可於畫布內免費試穿預覽。",
      "skin.cream": "奶油手帳",
      "skin.walnut": "胡桃木櫃",
      "skin.black": "霧面黑箱",
      "skin.gold": "24K 純金",
      "skin.acrylic": "透明壓克力",
      "skin.cyber": "賽博漸層",
      "tier.free": "免費",
      "tier.pro": "Pro",

      "home.pillars.title": "為空間反差與零隱私負擔而生",
      "home.pillar1.title": "表層 + 裡層統一架構",
      "home.pillar1.body": "精準校準主流 iPhone 與 iPhone Duo 寬幅展開螢幕，內建鎖定畫面時鐘與主畫面圖示格線即時遮擋校驗。",
      "home.pillar2.title": "普通 / 3D / 60fps Live 三檔匯出",
      "home.pillar2.body": "免費匯出原解析度高畫質靜圖對與 iOS 26+ 3D 空間場景構圖；升級 Pro 永久解鎖 60fps 零跳切原況流光桌布。",
      "home.pillar3.title": "零資料收集，100% 裝置本機執行",
      "home.pillar3.body": "無帳號、無追蹤分析、無第三方廣告 SDK、無自建伺服器。你的照片、便籤與作品永遠只留在你的 iPhone 裡。",

      "home.links.privacy.title": "隱私權政策",
      "home.links.privacy.body": "App Store 隱私權標示「未收集資料」——檢視本機沙盒儲存、僅新增照片權限與 StoreKit 2 付款機制。",
      "home.links.privacy.cta": "閱讀隱私權政策 →",
      "home.links.support.title": "支援與常見問題",
      "home.links.support.body": "2 步驟設定桌布指南、Live 原況與 3D 空間場景技巧、iPhone Duo 第 3 張外螢幕主畫面、恢復購買與官方優惠碼兌換。",
      "home.links.support.cta": "前往支援中心 →",

      "privacy.eyebrow": "App 隱私權 · 未收集資料",
      "privacy.title": "隱私權政策",
      "privacy.lead": "DuoShelf 摺櫃完全在你的裝置本機運作。我們不收集、不上傳、不出售，也不會向任何第三方分享你的個人資料。",
      "privacy.updated": "生效日期：2026 年 12 月 · 適用於 DuoShelf 摺櫃 iOS 版",
      "privacy.badge1.title": "零資料收集",
      "privacy.badge1.body": "不需登入帳號，不傳送任何使用分析或追蹤遙測。",
      "privacy.badge2.title": "純本機儲存",
      "privacy.badge2.body": "所有作品、照片與塗鴉僅保留於你的 iPhone 沙盒內。",
      "privacy.badge3.title": "相簿僅寫入權限",
      "privacy.badge3.body": "僅於儲存桌布時請求「僅加入照片」權限，不讀取整個相簿。",
      "privacy.badge4.title": "Apple StoreKit 2",
      "privacy.badge4.body": "內購與官方優惠碼全程由 Apple 系統直接處理。",

      "privacy.s1.title": "一、零資料收集承諾",
      "privacy.s1.p1": "DuoShelf 摺櫃無須註冊或登入，不營運任何自建後端伺服器，亦不包含任何第三方廣告、追蹤或數據分析 SDK。我們於 App Store 隱私權標籤中如實聲明為「未收集資料（Data Not Collected）」。",
      "privacy.s2.title": "二、本機儲存與 App Group 共用容器",
      "privacy.s2.p1": "你儲存的櫃門設計、匯入的照片副本、便籤文字與塗鴉筆跡皆儲存在裝置本機的 iOS 應用沙盒與 App Group 共用目錄（group.app.duoshelf.shared），僅供本機作品管理與主畫面小工具使用。",
      "privacy.s2.p2": "若你已於 iOS 系統設定開啟 iCloud 備份，Apple 可能會依其隱私權政策將本機資料夾納入你的加密個人備份中，開發者無法檢視或存取該備份。",
      "privacy.s3.title": "三、照片圖庫權限說明",
      "privacy.s3.p1": "為拍立得或底片相框挑選照片時，DuoShelf 摺櫃使用 Apple 系統內建的隱私保護照片選擇器（PhotosPicker），App 僅會取得你明確點選的單張影像，絕不存取你的完整相簿。",
      "privacy.s3.p2": "匯出完成桌布時，本 App 僅申請「僅加入照片」寫入權限（NSPhotoLibraryAddUsageDescription），專用於將算繪完成的靜態桌布與 Live 原況照片存入相簿。",
      "privacy.s4.title": "四、App 內購買與 Apple 官方優惠碼",
      "privacy.s4.p1": "DuoShelf Pro 為一次性買斷的非消耗型內購，全程由 Apple StoreKit 2 框架處理；官方活動或測試贈送之優惠碼亦透過 Apple 原生 StoreKit 兌換表單完成。DuoShelf 永遠不會接收或儲存你的 Apple 帳號、付款卡號或帳單地址。",
      "privacy.s5.title": "五、第三方服務與網路連線",
      "privacy.s5.p1": "DuoShelf 摺櫃零第三方執行期套件依賴。使用過程中唯一的網路連線來自 Apple 系統 StoreKit 框架，用於讀取當地價格、完成購買、恢復購買或兌換官方優惠碼。",
      "privacy.s6.title": "六、兒童隱私與資料刪除",
      "privacy.s6.p1": "因本 App 不收集任何使用者的個人資料，全年齡層皆可安心使用。你對本機檔案擁有完全掌控權：於 App 內刪除作品將立即移除本機檔案，解除安裝 DuoShelf 摺櫃即會永久清除裝置上所有本機資料。",
      "privacy.s7.title": "七、政策更新與聯絡方式",
      "privacy.s7.p1": "若未來版本加入選用雲端功能，我們將於變更生效前更新本隱私權政策。若對隱私權有任何疑問，請寄信至 support@duoshelf.app。",

      "support.eyebrow": "DuoShelf 摺櫃支援中心",
      "support.title": "技術支援與常見問題",
      "support.lead": "涵蓋 2 步驟桌布設定、Live 原況流光與 3D 空間場景技巧、iPhone Duo 第 3 張外螢幕主畫面、層板對齊及 Pro 權益恢復。",
      "support.quick.title": "2 步驟完成雙層桌布設定",
      "support.quick.lead": "每次匯出都會依序將高畫質桌布存入相簿，只要兩步就能讓鎖定畫面櫃門與主畫面層板完美銜接。",
      "support.step1.title": "第一步：將圖 ① 設為鎖定畫面",
      "support.step1.body": "在相簿打開圖 ① → 分享 → 作為背景圖片。若為 Live 檔，請確認左下角「原況」圖示已開啟；若為 iOS 26+ 之 3D 檔，請點擊右下角六邊形按鈕開啟空間場景。",
      "support.step2.title": "第二步：將圖 ② 設為自訂主畫面",
      "support.step2.body": "點選「新增」→ 選擇「自訂主畫面」→ 點左下角「照片」挑選圖 ② → 關閉右下角「模糊」且避免雙指縮放 → 點擊「完成」。",
      "support.step3.title": "iPhone Duo 選用第 ③ 張",
      "support.step3.body": "若匯出時開啟了「同時儲存外螢幕主畫面桌布（第 3 張）」，摺疊手機後將圖 ③ 套用至外螢幕主畫面，即可於閉合與展開狀態雙雙精準對齊。",

      "support.faq.title": "常見問題解答",

      "faq.q1": "為什麼套用主畫面桌布後看起來模糊，或層板稍微位移？",
      "faq.a1.p1": "iOS 在「自訂主畫面」時預設會開啟背景模糊，且輕微捏合縮放會造成系統裁切偏移。",
      "faq.a1.p2": "在第二步挑選圖 ② 後，請務必點擊右下角「模糊」按鈕將其關閉，並保持原始比例不要縮放，再點擊「完成」。DuoShelf 摺櫃已依機型物理像素精準校準比例。",

      "faq.q2": "Live 原況流光桌布如何在鎖定畫面播放？有什麼注意事項？",
      "faq.a2.p1": "DuoShelf Pro 會依各皮膚材質客製算繪 1.8 秒 60fps HEVC 原況桌布（24K 純金與壓克力為銳利折射掃光、霧面黑與胡桃木為柔和晨光掠過、賽博漸層為霓虹脈動、奶油白為絲綢斜向光澤），首尾幀嚴格歸零，播放完畢零跳切。",
      "faq.a2.p2": "在相簿將圖 ① 設為背景圖片時，請確認左下角「原況」圖示處於開啟狀態（未劃斜線）。提醒：當 iOS 開啟「低耗電模式」時，系統會自動暫停鎖定畫面原況動畫。",

      "faq.q3": "免費的 3D 空間場景（iOS 26+）怎麼開啟？可以和 Live 同時使用嗎？",
      "faq.a3.p1": "3D 檔位在 iOS 26 及以上版本完全免費開放（iOS 26 以下裝置會自動隱藏此選項）。匯出時會強化圖層層次並避開時鐘區域，完美配合系統陀螺儀「空間場景（Spatial Scene）」。",
      "faq.a3.p2": "儲存圖 ① 後，於「作為背景圖片」預覽頁點擊右下角六邊形按鈕即可開啟。注意：目前 iOS 的景深／空間場景尚無法與 Live 原況動態同時疊加，請依需求擇一使用。",

      "faq.q4": "iPhone Duo 的「第 3 張外螢幕主畫面桌布」是什麼？",
      "faq.a4.p1": "iPhone Duo 預設一鍵匯出 2 張核心桌布：圖 ① 外螢幕鎖定畫面櫃門（1398 × 2034）與圖 ② 內螢幕展開寬幅展示櫃（2853 × 2007）。",
      "faq.a4.p2": "勾選「同時儲存外螢幕主畫面桌布（第 3 張）」後，系統會額外輸出同款皮膚的直向層板主畫面（圖 ③），讓你在合蓋單手使用外螢幕時也能享有整齊的層板桌搭。",

      "faq.q5": "App 圖示和層板有一點落差該怎麼微調？支援大圖示模式嗎？",
      "faq.a5.p1": "在編輯器切換至「裡層」檢視，點擊預覽眼睛圖示即可即時疊加 iOS App 圖示格線與底部 Dock。",
      "faq.a5.p2": "依系統桌面設定切換「標準圖示」或 iOS 18+「大圖示（無文字）」模式，再微調「層板位置」滑桿即可讓圖示穩穩站在層板上；也可調整「主畫面柔化壓暗」提升圖示辨識度。",

      "faq.q6": "如何恢復已購買的 Pro，或兌換 Apple 官方優惠碼（Offer Code）？",
      "faq.a6.p1": "DuoShelf Pro 採一次性永久買斷制並支援「家人共享」，無任何訂閱制費用。換機或重裝後，請使用同一 Apple 帳號登入，在 App 內的專案／設定頁或購買頁點選「恢復購買」即可還原。",
      "faq.a6.p2": "若你從 TestFlight 測試回饋或社群抽獎取得 Apple 官方優惠碼，請於購買頁或設定頁點選「兌換碼」，透過 Apple 原生 StoreKit 表單完成兌換。官方優惠碼僅供免費贈送，不得轉售。",
      "faq.a6.p3": "想先試用 Pro 皮膚也沒問題：畫布內可免費試穿所有材質，儲存時點選「切回免費皮膚並匯出靜圖」即可免費匯出。",

      "faq.q7": "提示無法儲存至相簿怎麼辦？",
      "faq.a7.p1": "DuoShelf 摺櫃僅請求「僅加入照片」權限。若先前誤選拒絕，請前往 iOS「設定 → 隱私權與安全性 → 照片 → DuoShelf 摺櫃」，切換為「僅加入照片」後回到 App 重新儲存即可。",

      "support.contact.title": "需要更多協助？",
      "support.contact.body": "請來信告知你的 iPhone 機型、iOS 版本與 DuoShelf 版本（若為層板對齊問題，附上主畫面截圖將更有助於排查），我們通常會於 1–2 個工作天內回覆。",
      "support.contact.note": "此處為預留支援信箱，正式上架前請替換為實際聯絡地址。",

      "footer.copy": "© 2026 DuoShelf 摺櫃 · 原生打造於 iOS",
      "footer.privacy": "隱私權政策",
      "footer.support": "支援與常見問題",
      "footer.home": "產品概覽"
    },

    ja: {
      "meta.title.home": "DuoShelf — デュアルレイヤー壁紙DIYスタジオ",
      "meta.title.privacy": "プライバシーポリシー — DuoShelf",
      "meta.title.support": "サポート＆FAQ — DuoShelf",

      "brand.name": "DuoShelf",
      "nav.home": "概要",
      "nav.privacy": "プライバシー",
      "nav.support": "サポート",

      "home.eyebrow": "iOS 17+ ネイティブ · 二層空間壁紙スタジオ",
      "home.title": "表はキャビネット扉、開けばアイコンが並ぶ棚。",
      "home.lead": "ロック画面をポラロイド写真・手描き付箋・3Dフィギュアで彩るキャビネット扉に。展開・ロック解除すれば、アプリアイコンが棚板にぴったり並ぶディスプレイ空間が広がります。iPhone Duoと全iPhoneに対応。",
      "home.cta.support": "設定ガイド・FAQ",
      "home.cta.privacy": "プライバシーポリシー",
      "home.door.open": "扉を開いてみる",
      "home.door.close": "扉を閉じる",
      "home.door.note": "15時にコーヒー ☕",
      "home.door.caption": "インタラクティブ体験 · 表（Cover）↔ 中（Inside）",

      "home.skins.title": "6種類の高コントラスト素材スキン",
      "home.skins.lead": "すべてのスキンで外観と内部構造を個別に設計。Proスキンも保存前まで無料でキャンバス試着できます。",
      "skin.cream": "クリーム手帳",
      "skin.walnut": "ウォールナット",
      "skin.black": "マットブラック",
      "skin.gold": "24Kゴールド",
      "skin.acrylic": "クリアアクリル",
      "skin.cyber": "サイバーネオン",
      "tier.free": "無料",
      "tier.pro": "Pro",

      "home.pillars.title": "立体コントラストと完全ローカル設計",
      "home.pillar1.title": "Cover + Inside 二層アーキテクチャ",
      "home.pillar1.body": "通常iPhoneとiPhone Duoの横長展開ディスプレイ双方に最適化。時計とアプリアイコンの重なりをリアルタイム確認できます。",
      "home.pillar2.title": "スタンダード・3D・60fps Live書き出し",
      "home.pillar2.body": "高解像度ペア静止画とiOS 26+ 3D空間シーン対応画像は無料。Proなら素材別の光が流れる60fps Live壁紙を書き出せます。",
      "home.pillar3.title": "データ収集ゼロ・100%オンデバイス",
      "home.pillar3.body": "アカウント不要、解析ツールや広告SDKなし、外部サーバーなし。写真もメモもすべてあなたのiPhone内だけに保存されます。",

      "home.links.privacy.title": "プライバシーポリシー",
      "home.links.privacy.body": "App Store「データ未収集」— 完全オンデバイス保存、写真書き込み専用アクセス、StoreKit 2決済の詳細をご確認いただけます。",
      "home.links.privacy.cta": "プライバシーポリシーを見る →",
      "home.links.support.title": "サポート＆よくある質問",
      "home.links.support.body": "2ステップ壁紙設定、Live壁紙と3D空間シーンのコツ、iPhone Duoの3枚目壁紙、購入復元とOffer Code引き換え方法。",
      "home.links.support.cta": "サポートセンターへ →",

      "privacy.eyebrow": "Appプライバシー · データ未収集",
      "privacy.title": "プライバシーポリシー",
      "privacy.lead": "DuoShelfはすべての処理を端末内で完結する設計です。個人データの収集・送信・販売・第三者共有は一切行いません。",
      "privacy.updated": "発効日：2026年12月 · DuoShelf（iOS版）に適用",
      "privacy.badge1.title": "データ収集ゼロ",
      "privacy.badge1.body": "アカウント登録・利用解析・広告トラッキングは一切ありません。",
      "privacy.badge2.title": "完全オンデバイス",
      "privacy.badge2.body": "作品・写真・メモはiPhone内のサンドボックスのみに保存。",
      "privacy.badge3.title": "写真への追加のみ",
      "privacy.badge3.body": "壁紙保存時のみ追加専用権限を使用。ライブラリ全体は閲覧しません。",
      "privacy.badge4.title": "Apple StoreKit 2",
      "privacy.badge4.body": "アプリ内課金とオファーコードはすべてAppleが直接処理します。",

      "privacy.s1.title": "1. 個人データの非収集",
      "privacy.s1.p1": "DuoShelfはログインやアカウント登録を必要とせず、独自サーバーを持たず、第三者の広告・計測・解析SDKを一切組み込んでいません。App Storeのプライバシー表示においても「データは収集されません（Data Not Collected）」と申告しています。",
      "privacy.s2.title": "2. 端末内ストレージとApp Group",
      "privacy.s2.p1": "保存したレイアウト、取り込んだ写真コピー、付箋テキストおよび手描きストロークは、端末のiOSアプリサンドボックスおよびApp Group共有コンテナ（group.app.duoshelf.shared）内にのみ保存され、作品管理とホーム画面ウィジェット連携にのみ使用されます。",
      "privacy.s2.p2": "端末設定でiCloudバックアップを有効にしている場合、Appleのプライバシーポリシーに従って暗号化された個人バックアップにアプリデータが含まれることがありますが、開発者が閲覧・取得することはありません。",
      "privacy.s3.title": "3. 写真ライブラリへのアクセス",
      "privacy.s3.p1": "ポラロイドやフィルム枠に写真を選ぶ際はApple純正のPhotosPickerを使用するため、あなたが明示的に選択した写真のみがDuoShelfに渡され、写真ライブラリ全体へアクセスすることはありません。",
      "privacy.s3.p2": "完成した壁紙を保存する際のみ、追加専用権限（写真を追加のみ／NSPhotoLibraryAddUsageDescription）をリクエストし、書き出した静止画やLive Photoを写真アプリへ保存します。",
      "privacy.s4.title": "4. アプリ内課金とApple公式オファーコード",
      "privacy.s4.p1": "DuoShelf Proは買い切り型の非消耗型課金であり、AppleのStoreKit 2フレームワーク経由でのみ処理されます。公式オファーコードの引き換えもApple純正シートで行われます。開発者がApple Accountや支払い情報・請求先住所を受け取ることはありません。",
      "privacy.s5.title": "5. サードパーティおよびネットワーク通信",
      "privacy.s5.p1": "DuoShelfにサードパーティ製ランタイム依存関係はありません。アプリ使用中に発生する通信は、価格取得・購入・復元・オファーコード引き換えのためにAppleのStoreKitシステムが行う通信のみです。",
      "privacy.s6.title": "6. お子様のプライバシーとデータ削除",
      "privacy.s6.p1": "DuoShelfはすべての年齢の利用者から個人データを一切収集しません。アプリ内で作品を削除すればローカルファイルは即座に削除され、DuoShelfをアンインストールすると端末内の全ローカルデータが完全に消去されます。",
      "privacy.s7.title": "7. ポリシー改定とお問い合わせ",
      "privacy.s7.p1": "将来のアップデートで任意のクラウド機能を追加する場合は、有効化前に本ポリシーを改定してお知らせします。プライバシーに関するお問い合わせは support@duoshelf.app までご連絡ください。",

      "support.eyebrow": "DuoShelf ヘルプセンター",
      "support.title": "サポート＆設定ガイド",
      "support.lead": "2ステップ壁紙設定、Live壁紙や3D空間シーンの活用、iPhone Duoの3枚目壁紙、購入復元とオファーコード引き換えまでご案内します。",
      "support.quick.title": "2ステップで完了する壁紙設定",
      "support.quick.lead": "書き出した壁紙は番号付きで写真アプリに保存されます。次の2ステップでロック画面とホーム画面が美しく連動します。",
      "support.step1.title": "手順1：画像 ① をロック画面に設定",
      "support.step1.body": "写真アプリで画像 ① を開き → 共有 →「壁紙に設定」。Live書き出し時は左下のLiveアイコンがオンであることを確認し、iOS 26+の3D書き出し時は右下の六角形ボタンで空間シーンをオンにします。",
      "support.step2.title": "手順2：画像 ② をホーム画面にペア設定",
      "support.step2.body": "「追加」→「ホーム画面をカスタマイズ」→ 左下「写真」から画像 ② を選択 → 右下の「ぼかし」をオフにし、ピンチ拡大せず「完了」をタップします。",
      "support.step3.title": "iPhone Duo用 任意の第 ③ 枚目",
      "support.step3.body": "「外側ホーム画面も保存（3枚目）」をオンにした場合、本体を閉じた状態で画像 ③ を外側ホーム画面に設定すれば、開閉どちらでも棚とアイコンが揃います。",

      "support.faq.title": "よくある質問（FAQ）",

      "faq.q1": "ホーム画面の壁紙がぼやけたり、棚の位置が少しずれたりします。",
      "faq.a1.p1": "iOSでホーム画面をカスタマイズすると、初期状態で「ぼかし」がオンになり、指で少し拡大するとシステム側でトリミングずれが発生します。",
      "faq.a1.p2": "手順2で画像 ② を選んだら、右下の「ぼかし」を必ずオフにし、拡大縮小を行わずに「完了」をタップしてください。DuoShelfは機種ごとの実ピクセル比率に合わせて設計されています。",

      "faq.q2": "ロック画面のLive壁紙（光のアニメーション）のコツは？",
      "faq.a2.p1": "DuoShelf Proは各スキンの質感に合わせた1.8秒・60fpsのHEVC Live Photoを書き出します（24Kゴールド＆アクリルは鋭い屈折光、マットブラック＆ウォールナットは柔らかな朝の光、サイバーはネオンパルス、クリームはシルク調の光沢）。開始と終了フレームが完全に一致するため、再生終了時にカクつきません。",
      "faq.a2.p2": "画像 ① を壁紙設定する際、左下のLiveアイコンが有効（斜線なし）であることを確認してください。なお、iOSの低電力モード有効時はシステム仕様によりLive再生が一時停止されます。",

      "faq.q3": "無料の3D空間シーン（iOS 26+）はどう設定しますか？Liveと併用できますか？",
      "faq.a3.p1": "3D書き出しはiOS 26以降で無料提供されます（iOS 26未満の端末では非表示）。時計領域を避けて立体レイヤーを強調するため、ジャイロ連動の「空間シーン（Spatial Scene）」が際立ちます。",
      "faq.a3.p2": "画像 ① を壁紙に設定する画面で、右下の六角形ボタンをタップしてオンにします。なお、現在のiOSでは空間シーン／被写界深度効果とLive Photo再生を同時併用できないため、用途に応じて3DまたはLiveをお選びください。",

      "faq.q4": "iPhone Duoの「3枚目の壁紙（外側ホーム画面）」とは？",
      "faq.a4.p1": "iPhone Duoでは標準で2枚のコア壁紙を保存します：① 外側ロック画面（1398 × 2034）と ② 内側ワイド展開キャビネット（2853 × 2007）。",
      "faq.a4.p2": "保存前に「外側ホーム画面も保存（3枚目）」をオンにすると、同じスキンで閉じた状態の外側ディスプレイに最適化された縦型シェルフ（画像 ③）も同時に書き出されます。",

      "faq.q5": "アプリアイコンと棚の高さを微調整したいです。大アイコンにも対応していますか？",
      "faq.a5.p1": "編集画面で「中（Inside）」を開き、プレビュー（目）アイコンをタップすると、実機のアプリアイコングリッドとDockを重ねて確認できます。",
      "faq.a5.p2": "お使いの設定に合わせて「標準アイコン」またはiOS 18+「大アイコン（ラベルなし）」を切り替え、「棚の位置」スライダーで上下微調整してください。「ホーム画面を暗く」スライダーでアイコンの視認性も調整できます。",

      "faq.q6": "DuoShelf Proの購入復元やApple公式オファーコード引き換え方法は？",
      "faq.a6.p1": "DuoShelf Proはサブスクリプションなしの買い切り型で、ファミリー共有に対応しています。機種変更や再インストール時は、同じApple Accountでサインインした状態でアプリ内の購入画面または設定から「購入を復元」をタップしてください。",
      "faq.a6.p2": "TestFlightテスター特典や公式企画で受け取ったApple公式オファーコードは、Pro画面または設定内の「コードを引き換える」からApple純正StoreKitシートで適用できます。公式コードの転売は禁止されています。",
      "faq.a6.p3": "購入前にProスキンを試すことも可能です。キャンバス上で自由に試着し、保存時に「無料スキンに切り替えて静止画を保存」を選べば無料のまま書き出せます。",

      "faq.q7": "写真に保存できないエラーが出た場合は？",
      "faq.a7.p1": "DuoShelfは「写真を追加のみ」権限のみを使用します。以前拒否してしまった場合は、iOSの「設定 → プライバシーとセキュリティ → 写真 → DuoShelf」で「写真を追加のみ」を許可してから再度保存してください。",

      "support.contact.title": "解決しない場合はお問い合わせください",
      "support.contact.body": "お使いのiPhoneモデル、iOSバージョン、DuoShelfのバージョン（棚位置のご相談時はホーム画面のスクリーンショット添付推奨）を添えてメールをお送りください。通常1〜2営業日以内に返信いたします。",
      "support.contact.note": "仮のサポートメールアドレスです。公開前に実際のアドレスへ差し替えてください。",

      "footer.copy": "© 2026 DuoShelf · iOSネイティブ設計",
      "footer.privacy": "プライバシーポリシー",
      "footer.support": "サポート＆FAQ",
      "footer.home": "概要"
    },

    ko: {
      "meta.title.home": "DuoShelf — 듀얼 레이어 입체 배경화면 DIY 스튜디오",
      "meta.title.privacy": "개인정보 처리방침 — DuoShelf",
      "meta.title.support": "고객 지원 및 FAQ — DuoShelf",

      "brand.name": "DuoShelf",
      "nav.home": "소개",
      "nav.privacy": "개인정보",
      "nav.support": "지원",

      "home.eyebrow": "iOS 17+ 네이티브 · 듀얼 레이어 배경화면 스튜디오",
      "home.title": "두 개의 입체 레이어, 열리는 순간의 반전.",
      "home.lead": "잠금 화면을 폴라로이드 사진, 손글씨 메모, 3D 클레이 스티커로 꾸민 캐비닛 문으로 완성하고, 펼치거나 잠금 해제하면 앱 아이콘이 선반 위에 딱 맞게 정렬되는 쇼케이스를 만나보세요. iPhone Duo와 모든 iPhone을 지원합니다.",
      "home.cta.support": "설정 가이드 & FAQ",
      "home.cta.privacy": "개인정보 처리방침",
      "home.door.open": "캐비닛 문 열기",
      "home.door.close": "캐비닛 문 닫기",
      "home.door.note": "오후 3시 커피 ☕",
      "home.door.caption": "인터랙티브 미리보기 · 커버(Cover) ↔ 내부(Inside)",

      "home.skins.title": "6가지 고대비 머티리얼 스킨",
      "home.skins.lead": "모든 스킨이 서로 다른 외관과 내부 구조를 갖추고 있습니다. Pro 스킨도 저장 전까지 캔버스에서 무료로 마음껏 체험할 수 있습니다.",
      "skin.cream": "크림 다이어리",
      "skin.walnut": "월넛 우드",
      "skin.black": "매트 블랙",
      "skin.gold": "24K 골드",
      "skin.acrylic": "클리어 아크릴",
      "skin.cyber": "사이버 네온",
      "tier.free": "무료",
      "tier.pro": "Pro",

      "home.pillars.title": "입체적 공간감과 철저한 개인정보 보호",
      "home.pillar1.title": "Cover + Inside 통합 설계",
      "home.pillar1.body": "일반 iPhone과 iPhone Duo의 와이드 펼침 화면 모두에 정밀 보정되며, 잠금 화면 시계와 홈 화면 앱 그리드 겹침을 실시간 확인합니다.",
      "home.pillar2.title": "기본 · 3D · 60fps Live 내보내기",
      "home.pillar2.body": "원본 해상도 정지화 쌍과 iOS 26+ 3D 공간 장면 최적화 이미지는 무료이며, Pro로 스킨별 60fps 빛 흐름 Live 배경화면을 잠금 해제합니다.",
      "home.pillar3.title": "데이터 수집 제로 · 100% 온디바이스",
      "home.pillar3.body": "회원가입, 분석 툴, 광고 SDK, 외부 서버가 전혀 없습니다. 사진과 메모, 작품은 오직 사용자의 iPhone 안에만 보관됩니다.",

      "home.links.privacy.title": "개인정보 처리방침",
      "home.links.privacy.body": "App Store '데이터 수집 안 함' — 온디바이스 저장, 사진 쓰기 전용 권한, Apple StoreKit 2 결제 정책을 확인하세요.",
      "home.links.privacy.cta": "개인정보 처리방침 보기 →",
      "home.links.support.title": "지원 및 자주 묻는 질문",
      "home.links.support.body": "2단계 배경화면 적용법, Live 및 3D 공간 장면 팁, iPhone Duo 3번째 배경화면, 구매 복원 및 Apple 오퍼 코드 교환 안내.",
      "home.links.support.cta": "지원 센터 열기 →",

      "privacy.eyebrow": "앱 개인정보 보호 · 데이터 수집 안 함",
      "privacy.title": "개인정보 처리방침",
      "privacy.lead": "DuoShelf는 모든 기능이 기기 내에서만 동작하도록 설계되었습니다. 개인정보를 수집, 전송, 판매하거나 제3자와 공유하지 않습니다.",
      "privacy.updated": "시행일: 2026년 12월 · DuoShelf iOS 앱 적용",
      "privacy.badge1.title": "데이터 수집 제로",
      "privacy.badge1.body": "계정, 사용 분석, 광고 추적, 원격 원시 로그를 수집하지 않습니다.",
      "privacy.badge2.title": "온디바이스 저장",
      "privacy.badge2.body": "모든 작품·사진·낙서는 iPhone 로컬 샌드박스에만 보관됩니다.",
      "privacy.badge3.title": "사진 추가 전용",
      "privacy.badge3.body": "배경화면 저장 시에만 추가 전용 권한을 요청합니다.",
      "privacy.badge4.title": "Apple StoreKit 2",
      "privacy.badge4.body": "인앱 결제와 오퍼 코드는 Apple이 직접 처리합니다.",

      "privacy.s1.title": "1. 개인정보 비수집 원칙",
      "privacy.s1.p1": "DuoShelf는 회원가입이나 로그인을 요구하지 않으며, 자체 백엔드 서버를 운영하지 않고, 제3자 광고·추적·분석 SDK를 포함하지 않습니다. App Store 개인정보 보호 레이블에도 '데이터 수집 안 함(Data Not Collected)'으로 명시되어 있습니다.",
      "privacy.s2.title": "2. 기기 내 저장소 및 App Group",
      "privacy.s2.p1": "저장된 캐비닛 레이아웃, 가져온 사진 사본, 메모 텍스트 및 손그림 스트로크는 로컬 작품 보관과 홈 화면 위젯 연동을 위해서만 기기 내부 iOS 샌드박스 및 App Group 컨테이너(group.app.duoshelf.shared)에 저장됩니다.",
      "privacy.s2.p2": "iOS 설정에서 iCloud 백업을 활성화한 경우 Apple의 개인정보 처리방침에 따라 암호화된 개인 기기 백업에 앱 데이터가 포함될 수 있으며, 개발자는 해당 백업에 접근할 수 없습니다.",
      "privacy.s3.title": "3. 사진 보관함 접근 권한",
      "privacy.s3.p1": "폴라로이드나 필름 프레임에 사진을 넣을 때는 Apple의 개인정보 보호 PhotosPicker를 사용하므로, 사용자가 직접 선택한 사진만 DuoShelf에 전달되며 전체 사진 보관함에는 접근하지 않습니다.",
      "privacy.s3.p2": "완성된 배경화면을 내보낼 때만 사진 추가 전용 권한(NSPhotoLibraryAddUsageDescription)을 요청하여 렌더링된 이미지와 Live Photo를 사진 앱에 저장합니다.",
      "privacy.s4.title": "4. 인앱 결제 및 Apple 공식 오퍼 코드",
      "privacy.s4.p1": "DuoShelf Pro는 1회성 평생 소장 비소모성 상품으로, Apple StoreKit 2 프레임워크를 통해서만 처리됩니다. 공식 프로모션 오퍼 코드 역시 Apple 기본 StoreKit 교환 시트를 통해 적용되며, DuoShelf는 Apple 계정이나 결제 수단, 청구 주소를 수집·보관하지 않습니다.",
      "privacy.s5.title": "5. 제3자 서비스 및 네트워크 통신",
      "privacy.s5.p1": "DuoShelf에는 제3자 런타임 종속성이 전혀 없습니다. 앱 사용 중 발생하는 네트워크 요청은 현지 가격 로드, 결제, 구매 복원, 공식 오퍼 코드 교환을 위한 Apple 시스템 StoreKit 통신뿐입니다.",
      "privacy.s6.title": "6. 아동 개인정보 보호 및 데이터 삭제",
      "privacy.s6.p1": "DuoShelf는 어떤 사용자의 개인정보도 수집하지 않으므로 모든 연령대가 안전하게 사용할 수 있습니다. 앱에서 작품을 삭제하면 로컬 파일이 즉시 삭제되며, DuoShelf 앱을 삭제하면 기기에 저장된 모든 로컬 데이터가 영구 삭제됩니다.",
      "privacy.s7.title": "7. 방침 변경 및 문의",
      "privacy.s7.p1": "향후 업데이트에서 선택적 클라우드 기능이 추가되는 경우 변경 사항이 적용되기 전에 본 방침을 사전 업데이트합니다. 개인정보 관련 문의는 support@duoshelf.app 으로 연락해 주세요.",

      "support.eyebrow": "DuoShelf 고객 지원 센터",
      "support.title": "지원 및 설정 가이드",
      "support.lead": "2단계 배경화면 적용, Live 빛 흐름과 3D 공간 장면 팁, iPhone Duo 3번째 배경화면, 선반 정렬 및 Pro 복원 방법을 안내합니다.",
      "support.quick.title": "2단계 배경화면 적용 가이드",
      "support.quick.lead": "저장 시 번호가 붙은 배경화면이 사진 앱에 저장됩니다. 아래 두 단계로 잠금 화면 문과 홈 화면 선반을 깔끔하게 연결하세요.",
      "support.step1.title": "1단계: 이미지 ①을 잠금 화면으로 설정",
      "support.step1.body": "사진 앱에서 이미지 ① 열기 → 공유 → '배경화면으로 사용'. Live 내보내기 시 좌측 하단 Live 아이콘이 켜져 있는지 확인하고, iOS 26+ 3D 내보내기 시 우측 하단 육각형 버튼으로 공간 장면을 켜세요.",
      "support.step2.title": "2단계: 이미지 ②를 홈 화면에 맞춤 설정",
      "support.step2.body": "'추가' 탭 → '홈 화면 사용자화' 선택 → 좌측 하단 '사진'에서 이미지 ② 선택 → 우측 하단 '흐리게 처리'를 끄고 확대하지 않은 상태로 '완료'를 누르세요.",
      "support.step3.title": "iPhone Duo 선택 ③번 배경화면",
      "support.step3.body": "'외부 홈 화면 배경화면도 함께 저장(3번째)'을 켠 경우, 기기를 접은 상태에서 이미지 ③을 외부 홈 화면에 적용하면 접힘·펼침 모두 선반 정렬이 유지됩니다.",

      "support.faq.title": "자주 묻는 질문 (FAQ)",

      "faq.q1": "홈 화면 배경화면이 흐리게 보이거나 선반 위치가 살짝 어긋나요.",
      "faq.a1.p1": "iOS 홈 화면 사용자화 시 기본으로 '흐리게 처리'가 켜져 있으며, 미리보기를 살짝 확대하면 화면 비율이 어긋날 수 있습니다.",
      "faq.a1.p2": "2단계에서 이미지 ②를 선택한 뒤 우측 하단의 '흐리게 처리' 버튼을 반드시 끄고, 핀치 확대 없이 '완료'를 눌러주세요. DuoShelf는 각 기기의 실제 픽셀 비율에 맞춰 선반을 정밀 렌더링합니다.",

      "faq.q2": "잠금 화면 Live 빛 흐름 배경화면은 어떻게 작동하나요?",
      "faq.a2.p1": "DuoShelf Pro는 스킨 재질에 맞춘 1.8초 60fps HEVC Live Photo를 생성합니다(24K 골드·아크릴의 선명한 굴절 스윕, 매트 블랙·월넛의 부드러운 아침 빛, 사이버 네온 펄스, 크림 화이트의 실크 광택). 첫 프레임과 마지막 프레임이 정지 상태와 완벽히 일치해 끊김이 없습니다.",
      "faq.a2.p2": "사진 앱에서 이미지 ①을 배경화면으로 설정할 때 좌측 하단의 Live 아이콘이 켜져 있는지(사선 없음) 확인하세요. 참고로 iOS 저전력 모드에서는 Live 배경화면 재생이 일시 중지됩니다.",

      "faq.q3": "무료 3D 공간 장면(iOS 26+)은 어떻게 켜나요? Live와 함께 쓸 수 있나요?",
      "faq.a3.p1": "3D 내보내기는 iOS 26 이상에서 무료로 제공됩니다(iOS 26 미만 기기에서는 자동 숨김). 시계 영역을 피해 입체 구도를 최적화해 자이로스코프 기반 '공간 장면(Spatial Scene)' 효과를 극대화합니다.",
      "faq.a3.p2": "이미지 ①을 배경화면으로 설정하는 화면에서 우측 하단 육각형 버튼을 탭해 켜세요. 현재 iOS에서는 시스템 깊이/공간 장면 효과와 Live Photo 재생이 동시에 중첩되지 않으므로, 배경화면마다 3D 또는 Live 중 하나를 선택해 주세요.",

      "faq.q4": "iPhone Duo의 3번째 배경화면(외부 홈 화면)은 언제 쓰나요?",
      "faq.a4.p1": "iPhone Duo는 기본적으로 2장의 핵심 배경화면을 저장합니다: ① 외부 잠금 화면 커버(1398 × 2034)와 ② 내부 와이드 펼침 쇼케이스(2853 × 2007).",
      "faq.a4.p2": "저장 전 '외부 홈 화면 배경화면도 함께 저장(3번째)' 옵션을 켜면, 기기를 접은 채 잠금 해제했을 때도 동일한 스킨의 세로형 선반을 즐길 수 있는 이미지 ③이 함께 저장됩니다.",

      "faq.q5": "앱 아이콘과 선반 높이가 살짝 맞지 않아요. 큰 아이콘 모드도 지원하나요?",
      "faq.a5.p1": "작업 화면에서 '내부(Inside)' 레이어를 연 뒤 미리보기 눈 아이콘을 누르면 실제 iOS 앱 아이콘 그리드와 Dock이 오버레이됩니다.",
      "faq.a5.p2": "시스템 홈 화면 설정에 맞춰 '기본 아이콘' 또는 iOS 18+ '큰 아이콘(이름 없음)'을 선택한 후, '선반 위치' 슬라이더를 위아래로 미세 조정해 주세요. 아이콘 가독성을 높이려면 '홈 화면 어둡게' 슬라이더도 활용할 수 있습니다.",

      "faq.q6": "DuoShelf Pro 구매 복원 및 Apple 공식 오퍼 코드 교환은 어떻게 하나요?",
      "faq.a6.p1": "DuoShelf Pro는 구독 없는 1회성 평생 소장 상품이며 가족 공유를 지원합니다. 기기를 변경하거나 앱을 재설치한 경우, 동일한 Apple 계정으로 로그인한 뒤 앱 내 구매 화면 또는 설정에서 '구매 복원'을 눌러 즉시 복원할 수 있습니다.",
      "faq.a6.p2": "TestFlight 베타 테스트나 공식 이벤트를 통해 받은 Apple 공식 오퍼 코드는 Pro 화면 또는 설정의 '코드 교환' 버튼을 눌러 Apple 기본 StoreKit 시트에서 바로 등록할 수 있습니다. 공식 코드는 무료 증정 전용이며 재판매가 금지됩니다.",
      "faq.a6.p3": "결제 전에도 모든 Pro 스킨을 캔버스에서 무료로 입혀볼 수 있으며, 저장 시 '무료 스킨으로 전환해 정지화 저장'을 누르면 언제든 무료로 내보낼 수 있습니다.",

      "faq.q7": "사진에 저장할 수 없다는 안내가 나오면 어떻게 하나요?",
      "faq.a7.p1": "DuoShelf는 '사진 추가만 허용' 권한만 요청합니다. 이전에 권한을 거부했다면 iOS '설정 → 개인정보 보호 및 보안 → 사진 → DuoShelf'에서 '사진 추가만 허용'으로 변경한 뒤 다시 저장해 주세요.",

      "support.contact.title": "추가 도움이 필요하신가요?",
      "support.contact.body": "사용 중인 iPhone 모델, iOS 버전, DuoShelf 버전(선반 정렬 문의 시 홈 화면 스크린샷 포함)과 함께 이메일을 보내주시면 영업일 기준 1~2일 내에 답변해 드립니다.",
      "support.contact.note": "임시 고객 지원 이메일입니다. 정식 출시 전 실제 이메일 주소로 교체해 주세요.",

      "footer.copy": "© 2026 DuoShelf · iOS 네이티브 제작",
      "footer.privacy": "개인정보 처리방침",
      "footer.support": "지원 및 FAQ",
      "footer.home": "소개"
    }
  };

  function resolveInitialLang() {
    try {
      const params = new URLSearchParams(window.location.search);
      const fromQuery = params.get("lang");
      if (fromQuery && SUPPORTED.includes(fromQuery)) {
        return fromQuery;
      }
    } catch (_) {
      // Ignore malformed query string
    }

    try {
      const saved = window.localStorage.getItem(STORAGE_KEY);
      if (saved && SUPPORTED.includes(saved)) {
        return saved;
      }
    } catch (_) {
      // localStorage may be restricted in private file:// sessions
    }

    const nav = (navigator.language || "en").toLowerCase();
    if (nav.startsWith("zh")) {
      if (nav.includes("hant") || nav.includes("tw") || nav.includes("hk") || nav.includes("mo")) {
        return "zh-Hant";
      }
      return "zh-Hans";
    }
    if (nav.startsWith("ja")) return "ja";
    if (nav.startsWith("ko")) return "ko";
    return "en";
  }

  let currentLang = "en";

  function applyLanguage(lang, persist) {
    if (!SUPPORTED.includes(lang)) lang = "en";
    currentLang = lang;
    const dict = TRANSLATIONS[lang] || TRANSLATIONS.en;

    document.documentElement.lang = lang;

    const pageId = document.body.getAttribute("data-page");
    if (pageId && dict["meta.title." + pageId]) {
      document.title = dict["meta.title." + pageId];
    }

    document.querySelectorAll("[data-i18n]").forEach(function (el) {
      const key = el.getAttribute("data-i18n");
      if (dict[key] !== undefined) {
        el.textContent = dict[key];
      }
    });

    document.querySelectorAll("[data-lang-btn]").forEach(function (btn) {
      const active = btn.getAttribute("data-lang-btn") === lang;
      btn.setAttribute("aria-pressed", active ? "true" : "false");
    });

    updateDoorButtonLabel();

    if (persist) {
      try {
        window.localStorage.setItem(STORAGE_KEY, lang);
      } catch (_) {
        // Ignore storage restrictions
      }
    }
  }

  function updateDoorButtonLabel() {
    const viewport = document.getElementById("cabinet-viewport");
    const toggleBtn = document.getElementById("cabinet-toggle");
    if (!viewport || !toggleBtn) return;
    const dict = TRANSLATIONS[currentLang] || TRANSLATIONS.en;
    const isOpen = viewport.classList.contains("is-open");
    toggleBtn.textContent = isOpen ? dict["home.door.close"] : dict["home.door.open"];
    toggleBtn.setAttribute("aria-expanded", isOpen ? "true" : "false");
  }

  document.addEventListener("DOMContentLoaded", function () {
    document.querySelectorAll("[data-lang-btn]").forEach(function (btn) {
      btn.addEventListener("click", function () {
        applyLanguage(btn.getAttribute("data-lang-btn"), true);
      });
    });

    const viewport = document.getElementById("cabinet-viewport");
    const toggleBtn = document.getElementById("cabinet-toggle");
    if (viewport && toggleBtn) {
      const toggle = function () {
        viewport.classList.toggle("is-open");
        updateDoorButtonLabel();
      };
      toggleBtn.addEventListener("click", toggle);
      viewport.addEventListener("click", toggle);
      viewport.addEventListener("keydown", function (event) {
        if (event.key === "Enter" || event.key === " ") {
          event.preventDefault();
          toggle();
        }
      });
    }

    applyLanguage(resolveInitialLang(), false);
  });
})();
