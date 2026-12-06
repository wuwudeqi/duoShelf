# DuoShelf（折柜）

<p align="center">
  <strong>面向 iPhone Duo 折叠屏与全系 iPhone 的双层空间 DIY 互动壁纸工作室</strong><br />
  <em>A native iOS 17+ dual-layer DIY interactive wallpaper studio built for iPhone Duo &amp; iPhone</em>
</p>

<p align="center">
  <a href="#中文介绍">中文</a> · <a href="#english">English</a>
</p>

<p align="center">
  <img src="docs/images/cream_showcase.jpg" alt="DuoShelf Cream White Luxury Journal — iPhone 15 Pro Max & iPhone Duo" width="880" />
</p>

---

## 中文介绍

**DuoShelf（折柜）** 是一款纯原生 **iOS 17.0+**（Swift 6 / SwiftUI / Metal / AVFoundation / WidgetKit / AppIntents / StoreKit 2）双层 DIY 互动壁纸工作室，零第三方运行时依赖，完整涵盖 **V1.0 + V1.1 + V1.2** 全量功能。

它将锁屏与主屏统一抽象为 **「表层封面（Cover）+ 里层内折（Inside）」** 的立体物理空间：
- **合上 / 锁屏**：贴满自定义拍立得照片、手写涂鸦与待办清单便签、3D 实时翻页日历、可定制标签虹彩 CD 与 3D 黏土贴纸的个性门板；
- **展开 / 解锁**：与 iOS App 图标网格精准对齐的宽幅展示柜、活页手账或皮质夹板，支持伪透明交互小组件与横屏 StandBy 待机桌摆。

### ✨ 核心亮点

- **双形态真机比例校准 & 智能姿态切换**
  - **iPhone Duo（`A3447`）**：外屏 `1398 × 2034`（竖屏）+ 内屏展开 **`2853 × 2007`（1.42:1 横向宽屏）**，支持开合自动切换、Split View 桌面立架模式，以及一键导出双图或第 3 张外屏主屏壁纸。
  - **全系直板 iPhone**：启动自动识别真机分辨率（默认校准 `iPhone 15 Pro Max` `1290 × 2796`，兼容 `6.1"` / `6.9"`），内置 **10% 像素比例校准网格** 与离线校准图生成工具。
- **3 大清单驱动主题包（ThemePacks）· 30 套精选预设**
  - 全部由 `manifest.json` 驱动，支持 6 套高反差内折结构 0 雷同皮肤（免费：`Cream White` 奶油手账、`Walnut` 胡桃木柜；Pro：`Matte Black`、`24K Gold`、`Clear Acrylic`、`Cyber Gradient`）与 **3 大主题包**（`Shelf` 旗舰折柜、`Retro Fridge` 复古冰箱洞洞板、`Tokyo Desk` 东京唱片手账桌），共 **30 套 5 语种预设**，支持长按空白画布快捷换肤与一键应用。
- **丰富的 DIY 配件与防丑统一光影**
  - **36 枚去背 3D 黏土贴纸**（情侣 / 萌宠 / 桌搭 / 复古 4 大系列），全机型完整展示，支持内折道具架飞入封面与删除飞回反馈。
  - **自定义照片 & 4 种相框**：拍立得（Polaroid）、复古胶片、撕边纸、无边框，支持保留变换一键换图与图层置顶/置底。
  - **便签工坊**：4 种纸张、胶带/磁铁固定件、中日韩手写字体回退、3 色手绘涂鸦，以及与主屏小组件实时同步的 **交互式待办清单（Todo Checklist）**。
  - **英雄级动态摆件**：3 种样式实时翻页日历、3 种样式可自定义标签虹彩 CD 盒。
- **三档精准像素导出 + 3D 展示视频**
  - **普通（免费）**：无损原分辨率静态壁纸。
  - **3D（免费，iOS 26+）**：针对系统空间场景（Spatial Scene）优化景深层次。
  - **Live（Pro）**：**60fps HEVC / HEIC** 离屏合成 1.8s 专属材质零跳变扫光 Live Photo（支持工作台内实时扫光预览）。
  - **3D 开合展示视频（V1.2）**：离屏合成 **9:16 1080×1920 60fps** 3D 铰链展开 / 开门展示短片，支持系统分享表单与保存到相册。
- **V1.1 交互式小组件 & iOS 18 ControlWidget & V1.2 StandBy 桌摆**
  - **伪透明交互便利贴小组件（`DuoShelfWidget`）**：基于 App Group 按槽位精准裁切 `clean_inside_base.jpg`（及 Duo 外屏底图），直接在主屏勾选待办并瞬时回写同步主 App。
  - **iOS 18 控制中心 / 锁屏快捷控件**：通过 `duoshelf://` 深度链接直达新建便签或展开折柜。
  - **StandBy 横向桌摆（V1.2）**：提供 StandBy 小组件与应用内横屏桌摆（含红光夜间模式），联动实时翻页日历、拍立得照片与待办便签。
- **完整发布资产、商业化与 5 语种本地化**
  - StoreKit 2 永久买断制 Pro + 原生 Apple Offer Codes 兑换表单、完整 1024×1024 AppIcon、静态多语言隐私政策与技术支持页（`docs/site/`）及 App Store 元数据文档。
  - **100% 5 语种完整本地化**（`Localizable.xcstrings` + `InfoPlist.xcstrings` + `DuoShelf.storekit`，覆盖简体中文、繁体中文、English、日本語、한국어）。

<p align="center">
  <img src="docs/images/skins_overview.jpg" alt="DuoShelf 6 Distinct Unfolded Architectures" width="880" />
</p>

### 🏗️ 工程结构

```text
duoShelf/
├── DuoShelf/               # iOS 主工程源码（SwiftUI / Metal / AVFoundation / StoreKit 2 / 5 语种目录）
├── DuoShelfWidget/         # WidgetKit 伪透明交互便签、StandBy 桌摆与 iOS 18 ControlWidget 扩展
├── DuoShelfUITests/        # XCUITest 端到端 UI 自动化测试
├── Packages/
│   └── ThemeCanvasCore/    # 核心 Local Swift Package（ThemePacks、V2 协议、模型、布局、校准、持久化与 37 项单元测试）
├── design/                 # 精选成品素材备份（backdrops / stickers / textures）
├── docs/                   # PRD / TECH_STACK / APP_STORE_METADATA / 静态隐私与支持站点（docs/site/）
├── tools/                  # Vision 离线抠图脚本与多机型像素校准网格生成器
├── project.yml             # XcodeGen 工程定义（含 DuoShelf、DuoShelfWidget、DuoShelfUITests）
└── .swiftlint.yml          # SwiftLint 规范
```

### 🚀 本地构建与运行

环境要求：**macOS + Xcode 27.2+（或支持 Swift 6 / iOS 17+ SDK 的 Xcode）+ [XcodeGen](https://github.com/yonaskolb/XcodeGen)**

```bash
# 1. 生成 Xcode 工程（包含 DuoShelfWidget 扩展）
xcodegen generate

# 2. 运行核心包单元测试（37 tests）
cd Packages/ThemeCanvasCore && swift test && cd ../..

# 3. 打开工程并运行到模拟器或真机
open DuoShelf.xcodeproj
```

> **提示**：Debug Scheme 已自动绑定本地沙盒配置 `DuoShelf/Resources/DuoShelf.storekit`（含 5 语种本地化定价），可免费完整体验 StoreKit 2 购买、恢复购买与优惠码流程。

---

## English

**DuoShelf** is a native **iOS 17.0+** dual-layer DIY interactive wallpaper studio built with **Swift 6, SwiftUI, Metal, AVFoundation, WidgetKit, AppIntents, and StoreKit 2** — with zero third-party runtime dependencies, shipping the complete **V1.0 + V1.1 + V1.2** feature set.

It unifies the Lock Screen and Home Screen into a tactile **"Cover + Inside"** spatial model:
- **Cover (Closed / Lock Screen)**: Decorate a physical cabinet door or leather journal cover with custom Polaroid photos, handwriting & checklist sticky notes, a live 3D flip desk calendar, a customizable-label holographic CD jewel case, and 3D clay figurine stickers.
- **Inside (Unfolded / Home Screen)**: Open into an icon-aligned showcase cabinet, wide 6-ring binder spread, or symmetric leather clipboard calibrated to your iPhone's exact screen dimensions — extended onto your Home Screen and nightstand via interactive widgets and StandBy Desk Frame.

### ✨ Highlights

- **Calibrated for Both iPhone Duo & Standard iPhone**
  - **iPhone Duo (`A3447`)**: Outer folded display `1398 × 2034` + wide landscape unfolded display **`2853 × 2007` (1.42:1)**, with fold-posture switching, Split View Desk Stand mode, and optional 3rd outer Home Screen export.
  - **Standard Slab iPhone**: Automatic device profile detection on launch (calibrated for `iPhone 15 Pro Max` `1290 × 2796`, plus `6.1"` & `6.9"`), built-in **10% pixel-percentage calibration grid**, and an offline calibration PNG generator.
- **3 Manifest-Driven ThemePacks · 30 Curated Presets**
  - Powered by bundled `manifest.json` packs across 6 zero-repeat skins (**Free**: *Cream White*, *Walnut*; **Pro**: *Matte Black*, *24K Gold*, *Clear Acrylic*, *Cyber Gradient*) and **3 ThemePacks** (*Shelf*, *Retro Fridge*, *Tokyo Desk*) totaling **30 localized 5-language presets**, with long-press blank-canvas skin switching and full Undo support.
- **Tactile DIY Props & Unified Lighting**
  - **36 cut-out 3D clay stickers** across 4 collections (*Couple, Pets, Desk, Retro*) accessible across all shelf row counts, with fly-in to Cover and fly-back deletion feedback.
  - **Custom Photos & 4 Frames**: Polaroid, 35mm Film Strip, Torn Paper, and No Frame, plus in-place Photo Replace and Bring to Front / Send to Back ordering.
  - **Note Studio**: 4 paper stocks (*Sticky, Kraft, Grid, Thermal Receipt*), tape/magnet fasteners, CJK-aware handwriting typography, 3-color freehand doodling, and **interactive checklist todos** synced with WidgetKit.
  - **Hero Props**: 3-style live-date 3D Flip Calendar & 3-style Holographic CD Disc with editable jewel-case label.
- **3-Tier Exact-Pixel Export + 3D Share Showcase Video**
  - **Standard *(Free)***: Lossless full-resolution still wallpapers.
  - **3D *(Free, iOS 26+)***: Depth-boosted stills tuned for iOS Spatial Scene parallax.
  - **Live *(Pro)***: **60fps HEVC / HEIC** offscreen-synthesized 1.8s zero-jump per-skin light-sweep Live Photo (plus live in-editor sweep preview).
  - **3D Share Showcase Video *(V1.2)***: Offscreen **9:16 1080×1920 60fps** MP4 3D hinge-unfold / door-open showcase reel with native `ShareLink` and Save to Photos.
- **V1.1 Interactive Widgets, iOS 18 ControlWidgets & V1.2 StandBy Desk Frame**
  - **Pseudo-Transparent Interactive Sticky-Note Widget (`DuoShelfWidget`)**: Crops `clean_inside_base.jpg` (or Duo outer base) per Home Screen slot via App Group, letting users toggle checklist todos directly on the Home Screen with instant bidirectional sync.
  - **iOS 18 `ControlWidget`**: Lock Screen / Control Center quick actions routing via `duoshelf://` deep links (`new-note`, `open-inside`, `standby`).
  - **StandBy Horizontal Desk Frame *(V1.2)***: Both a StandBy-ready widget and an in-app landscape Desk Frame (with red-amber Night Mode) pairing the live Flip Calendar, pinned Polaroid, and active sticky-note checklist.
- **Release-Ready Assets, Privacy-First Commerce & 5-Language Localization**
  - **StoreKit 2** one-time lifetime Pro unlock + native Apple **Offer Codes** redemption, opaque 1024×1024 **AppIcon**, multilingual static Privacy & Support site (`docs/site/`), and App Store Connect metadata (`docs/APP_STORE_METADATA.md`).
  - **100% 5-language localization** across `Localizable.xcstrings`, `InfoPlist.xcstrings`, and `DuoShelf.storekit` (English, Simplified Chinese, Traditional Chinese, Japanese, and Korean).

### 🛠️ Architecture & Stack

- **UI & State**: SwiftUI + `@Observable` lightweight MVVM (Swift 6 strict concurrency)
- **Core Package**: `Packages/ThemeCanvasCore` (manifest-driven ThemePacks, V2.0 protocol abstractions, models, device profiles, shelf alignment & calibration math, undo stack, App Group JSON + widget snapshot sync, and bundled `.xcassets`)
- **Widget Extension**: `DuoShelfWidget` (WidgetKit pseudo-transparent Sticky Note, StandBy Desk Frame, AppIntents todo toggling, and iOS 18 ControlWidgets)
- **Rendering & Export**: Midjourney CGI backdrops + per-skin Metal shaders (`CabinetMaterial.metal`) + 60fps HEVC/HEIC Live Photo & 9:16 3D CoreImage perspective Share Video pipelines
- **Project Tooling**: XcodeGen (`project.yml`), SwiftLint (`.swiftlint.yml`), Swift Testing (**37 unit tests** across 9 suites), and XCUITest

### 🚀 Quick Start

Requirements: **macOS, Xcode 27.2+ (Swift 6 / iOS 17+ SDK), and [XcodeGen](https://github.com/yonaskolb/XcodeGen)**

```bash
# 1. Generate the Xcode project (includes DuoShelfWidget extension)
xcodegen generate

# 2. Run ThemeCanvasCore unit tests (37 tests)
cd Packages/ThemeCanvasCore && swift test && cd ../..

# 3. Open in Xcode and run on Simulator or Device
open DuoShelf.xcodeproj
```

The Debug scheme comes pre-wired with `DuoShelf/Resources/DuoShelf.storekit` (localized across all 5 locales) for local StoreKit 2 sandbox testing.

---

### 📚 Documentation

- Product Requirements: [docs/PRD.md](docs/PRD.md)
- Technical Stack Decisions: [docs/TECH_STACK.md](docs/TECH_STACK.md)
- App Store Metadata & Launch Playbook: [docs/APP_STORE_METADATA.md](docs/APP_STORE_METADATA.md)
- Privacy & Support Site: [docs/site/index.html](docs/site/index.html)
- Midjourney Asset Prompts: [docs/MIDJOURNEY_PROMPTS.md](docs/MIDJOURNEY_PROMPTS.md)
