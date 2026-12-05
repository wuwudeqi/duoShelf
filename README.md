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

**DuoShelf（折柜）** 是一款纯原生 **iOS 17.0+**（Swift 6 / SwiftUI / Metal / AVFoundation / StoreKit 2）双层 DIY 互动壁纸 App，零第三方运行时依赖。

它将锁屏与主屏统一抽象为 **「表层封面（Cover）+ 里层内折（Inside）」** 的立体物理空间：
- **合上 / 锁屏**：贴满自定义拍立得照片、手写涂鸦便签、3D 实时翻页日历、虹彩 CD 与 3D 黏土贴纸的个性门板；
- **展开 / 解锁**：与 iOS App 图标网格精准对齐的宽幅展示柜、活页手账或皮质夹板，带来强烈的开合空间反差体验。

### ✨ 核心亮点

- **双形态真机比例校准**
  - **iPhone Duo（`A3447`）**：外屏 `1398 × 2034`（竖屏）+ 内屏展开 **`2853 × 2007`（1.42:1 横向宽屏）**，支持一键导出双图或可选第 3 张外屏主屏壁纸。
  - **普通直板 iPhone**：默认校准 `iPhone 15 Pro Max`（`1290 × 2796`），兼容 `iPhone 6.1"` / `6.9"`，针对竖屏定制专属对称皮质夹板与隔板对齐。
- **6 套高反差皮肤 · 内折结构 0 雷同**
  - `Cream White`（免费）：奶油荔枝纹小牛皮封面 + **Duo 宽屏 6 孔香槟金活页手账** / **直板竖版金属夹板手账**
  - `Walnut`（免费）：胡桃木竖条格栅 + 非对称博物馆胡桃木陈列柜
  - `Matte Black`（Pro）：哑光黑竖纹登机箱 + 十字捆扎带行李箱内胆
  - `24K Gold`（Pro）：拉丝 24K 金保险箱 + 模块化丝绒珠宝托盘
  - `Acrylic`（Pro）：冰蓝半透明亚克力门 + 无中柱全景悬浮玻璃展柜
  - `Cyber Gradient`（Pro）：紫黑赛博机甲舱门 + 双色全息激光 HUD 舱
- **丰富的 DIY 配件与防丑统一光影**
  - **36 枚去背 3D 黏土贴纸**（情侣 / 萌宠 / 桌搭 / 复古 4 大系列）
  - **自定义照片 & 4 种相框**：拍立得（Polaroid）、复古胶片、撕边纸、无边框
  - **便签工坊**：4 种纸张（便利贴 / 牛皮纸 / 网格纸 / 热敏小票）、胶带/磁铁固定件、打字 + 3 色手绘涂鸦
  - **英雄级动态摆件**：3D 实时翻页日历、虹彩 CD 盒
- **三档精准像素导出**
  - **普通（免费）**：无损原分辨率静态壁纸
  - **3D（免费，iOS 26+）**：针对系统空间场景（Spatial Scene）优化景深层次
  - **Live（Pro）**：离屏合成 1.8s 零跳变扫光 Live Photo，直接写入系统相册
- **商业化与多语言**
  - StoreKit 2 永久买断制 Pro + 苹果官方 Offer Codes 兑换表单（零自建后端、零隐私收集）
  - 内置 **5 语种** `Localizable.xcstrings`（简体中文、繁体中文、English、日本語、한국어）

<p align="center">
  <img src="docs/images/skins_overview.jpg" alt="DuoShelf 6 Distinct Unfolded Architectures" width="880" />
</p>

### 🏗️ 工程结构

```text
duoShelf/
├── DuoShelf/               # iOS 主工程源码（SwiftUI / Metal / AVFoundation / StoreKit 2）
├── DuoShelfUITests/        # XCUITest UI 自动化测试
├── Packages/
│   └── ThemeCanvasCore/    # 核心 Local Swift Package（模型、布局、撤销栈、持久化与 .xcassets）
├── design/                 # 精选成品素材备份（backdrops / stickers / textures）
├── docs/                   # PRD.md / TECH_STACK.md / MIDJOURNEY_PROMPTS.md
├── tools/                  # Apple Vision 离线抠图与素材导入脚本
├── project.yml             # XcodeGen 工程定义
└── .swiftlint.yml          # SwiftLint 规范
```

### 🚀 本地构建与运行

环境要求：**macOS + Xcode 27.2+（或支持 Swift 6 / iOS 17 SDK 的 Xcode）+ [XcodeGen](https://github.com/yonaskolb/XcodeGen)**

```bash
# 1. 生成 Xcode 工程
xcodegen generate

# 2. 运行核心包单元测试（25 tests）
cd Packages/ThemeCanvasCore && swift test && cd ../..

# 3. 打开工程并运行到模拟器或真机
open DuoShelf.xcodeproj
```

> **提示**：Debug Scheme 已自动绑定本地沙盒配置 `DuoShelf/Resources/DuoShelf.storekit`，可免费完整体验 StoreKit 2 购买、恢复购买与优惠码流程。

---

## English

**DuoShelf** is a native **iOS 17.0+** dual-layer DIY interactive wallpaper studio built with **Swift 6, SwiftUI, Metal, AVFoundation, and StoreKit 2** — with zero third-party runtime dependencies.

It unifies the Lock Screen and Home Screen into a tactile **"Cover + Inside"** spatial model:
- **Cover (Closed / Lock Screen)**: Decorate a physical cabinet door or leather journal cover with custom Polaroid photos, doodle sticky notes, a live 3D flip desk calendar, a holographic CD jewel case, and 3D clay figurine stickers.
- **Inside (Unfolded / Home Screen)**: Open into an icon-aligned showcase cabinet, wide 6-ring binder spread, or symmetric leather clipboard calibrated to your iPhone's exact screen dimensions.

### ✨ Highlights

- **Calibrated for Both iPhone Duo & Standard iPhone**
  - **iPhone Duo (`A3447`)**: Outer folded display `1398 × 2034` + wide landscape unfolded display **`2853 × 2007` (1.42:1)**, with optional 3rd outer Home Screen export.
  - **Standard Slab iPhone**: Default calibrated for `iPhone 15 Pro Max` (`1290 × 2796`), plus `iPhone 6.1"` & `6.9"` profiles, with a dedicated symmetric top-bound leather clipboard layout for tall screens.
- **6 High-Contrast Skins with Zero Repeated Interiors**
  - **Cream White** *(Free)*: Pebbled cream leather cover + wide 6-ring gold binder (Duo) / symmetric leather clipboard (slab iPhone)
  - **Walnut** *(Free)*: Slatted walnut facade + asymmetric museum walnut display cabinet
  - **Matte Black** *(Pro)*: Anodized carry-on luggage cover + zippered interior with X-compression straps
  - **24K Gold** *(Pro)*: Brushed 24K gold vault + modular espresso velvet jewelry tray
  - **Clear Acrylic** *(Pro)*: Frosted ice-blue door + frameless floating glass showcase
  - **Cyber Gradient** *(Pro)*: Mecha deck cover + dual-tone cyan/magenta holographic HUD bay
- **Tactile DIY Props & Unified Lighting**
  - **36 cut-out 3D clay stickers** across 4 collections (*Couple, Pets, Desk, Retro*)
  - **Custom Photos & 4 Frames**: Polaroid, 35mm Film Strip, Torn Paper, and No Frame
  - **Note Studio**: 4 paper stocks (*Sticky, Kraft, Grid, Thermal Receipt*), tape/magnet fasteners, handwriting text + 3-color freehand doodling
  - **Hero Props**: Live-date 3D Flip Calendar & Holographic CD Disc
- **3-Tier Exact-Pixel Export**
  - **Standard *(Free)***: Lossless full-resolution still wallpapers
  - **3D *(Free, iOS 26+)***: Depth-boosted stills tuned for iOS Spatial Scene parallax
  - **Live *(Pro)***: Offscreen-synthesized 1.8s zero-jump light-sweep Live Photo saved directly to Photos
- **Privacy-First Commerce & Localization**
  - **StoreKit 2** one-time lifetime Pro unlock + native Apple **Offer Codes** redemption (zero backend, zero tracking)
  - **5 built-in languages** via `Localizable.xcstrings`: English, Simplified Chinese, Traditional Chinese, Japanese, and Korean

### 🛠️ Architecture & Stack

- **UI & State**: SwiftUI + `@Observable` lightweight MVVM (Swift 6 strict concurrency)
- **Core Package**: `Packages/ThemeCanvasCore` (models, device profiles, shelf alignment math, undo stack, App Group JSON persistence, and bundled `.xcassets`)
- **Rendering**: Midjourney CGI backdrops + Metal shaders (`CabinetMaterial.metal`) + live SwiftUI layers shared identically between editor and offscreen exporter
- **Live Photo Pipeline**: `ImageRenderer` → `CVPixelBuffer` → `AVAssetWriter` + `MakerApple["17"]` / `still-image-time` metadata → `PHPhotoLibrary`
- **Project Tooling**: XcodeGen (`project.yml`), SwiftLint (`.swiftlint.yml`), Swift Testing (25 unit tests), and XCUITest

### 🚀 Quick Start

Requirements: **macOS, Xcode 27.2+ (Swift 6 / iOS 17+ SDK), and [XcodeGen](https://github.com/yonaskolb/XcodeGen)**

```bash
# 1. Generate the Xcode project
xcodegen generate

# 2. Run ThemeCanvasCore unit tests
cd Packages/ThemeCanvasCore && swift test && cd ../..

# 3. Open in Xcode and run on Simulator or Device
open DuoShelf.xcodeproj
```

The Debug scheme comes pre-wired with `DuoShelf/Resources/DuoShelf.storekit` for local StoreKit 2 sandbox testing.

---

### 📚 Documentation

- Product Requirements: [docs/PRD.md](docs/PRD.md)
- Technical Stack Decisions: [docs/TECH_STACK.md](docs/TECH_STACK.md)
- Midjourney Asset Prompts: [docs/MIDJOURNEY_PROMPTS.md](docs/MIDJOURNEY_PROMPTS.md)
