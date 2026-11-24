# DuoShelf 技术栈决议（2026-11-24 锁定）

## 基线

| 项目 | 选型 |
| :--- | :--- |
| 最低系统 | iOS 17.0（`@available` 渐进启用 iOS 18 ControlWidget / 大图标、iOS 27 iPhone Duo 特性） |
| IDE | Xcode 27.2 |
| 语言 | Swift 6 语言模式（严格并发检查） |
| UI | 原生 SwiftUI |
| 第三方运行时依赖 | 无（只使用 Apple 系统框架） |

## 架构与工程

| 项目 | 选型 | 说明 |
| :--- | :--- | :--- |
| 状态管理 | Observation（`@Observable`）+ 轻量 MVVM | 零依赖，主 App 与 Widget 共用模型 |
| 模块划分 | 主 App `DuoShelf` + 本地 Swift Package `ThemeCanvasCore` | 渲染、模型、存储放进 Package，V1.1 Widget 直接复用 |
| 工程管理 | XcodeGen（`project.yml` 生成 `.xcodeproj`） | `.xcodeproj` 不入库，避免 pbxproj 冲突 |
| 持久化 | Codable JSON 文件 + App Group 目录 | 每个作品一个文件夹：`project.json` + 压缩图片 + 涂鸦笔迹；带 `schemaVersion` 字段便于迁移 |
| 标识 | `app.duoshelf.ios` / `group.app.duoshelf.shared`（占位） | 统一在 `project.yml` 变量中，上架前替换 |

## 渲染与媒体

| 项目 | 选型 | 说明 |
| :--- | :--- | :--- |
| 材质 Shader | SwiftUI 内置 Shader（`.colorEffect` / `.layerEffect` / `.distortionEffect`）+ `.metal` 文件 | 编辑画布与导出共用同一视图，所见即所得 |
| 纹理材质 | 胡桃木、纸张使用无缝纹理贴图 + 统一光影 | |
| 静图导出 | `ImageRenderer`，按目标机型物理像素渲染 | |
| 涂鸦 | 自绘 SwiftUI `Canvas` + 自定义笔迹模型 | 笔迹存为归一化点序列（Codable），任意分辨率重绘 |
| Live Photo | `ImageRenderer` 逐帧渲染 → `CVPixelBuffer` → `AVAssetWriter`（HEVC） | 1.8 秒 60fps（108 帧），只变 `sweepProgress`；HEIC 关键帧 + `PHAssetCreationRequest` 写入相册 |
| 触觉反馈 | `sensoryFeedback` / `UIImpactFeedbackGenerator` | |

## 商业化与本地化

| 项目 | 选型 |
| :--- | :--- |
| 内购 | StoreKit 2（非消耗型永久买断）+ 本地 `.storekit` 沙盒配置 |
| 本地化 | String Catalog（`.xcstrings`）：简中、繁中、英、日、韩 |

## 质量与工具

| 项目 | 选型 |
| :--- | :--- |
| 单元测试 | Swift Testing（`ThemeCanvasCore` 模型、布局计算、存储、Live Photo 元数据） |
| UI 测试 | XCUITest（核心编辑与导出冒烟流程） |
| 代码规范 | SwiftLint（仅开发期工具，不进入 App） |
| 构建验证 | `xcodebuild` + iOS Simulator 命令行构建与测试 |
