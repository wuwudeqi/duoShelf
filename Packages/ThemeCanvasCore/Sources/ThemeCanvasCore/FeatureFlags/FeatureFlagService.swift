import Foundation

/// Capabilities that can be toggled locally or remotely in future V2.0 builds.
public enum FeatureFlag: String, Codable, CaseIterable, Hashable, Sendable {
    case spatial3DExport
    case livePhotoExport
    case shareVideoExport
    case interactiveWidgets
    case standByMode
    case themePackStore
    case calibrationGridOverlay
    case cloudSync
    case aiStickerGeneration

    /// Default value shipped in local V1.x builds.
    public var defaultValue: Bool {
        switch self {
        case .spatial3DExport,
             .livePhotoExport,
             .shareVideoExport,
             .interactiveWidgets,
             .standByMode,
             .themePackStore,
             .calibrationGridOverlay:
            true
        case .cloudSync, .aiStickerGeneration:
            false
        }
    }
}

/// Source of truth for feature flags.
///
/// V1.x uses `LocalFeatureFlagService`; V2.0 can supply a remote config service
/// behind the same protocol.
public protocol FeatureFlagService: Sendable {
    func isEnabled(_ flag: FeatureFlag) async -> Bool
    func allFlags() async -> [FeatureFlag: Bool]
}

public extension FeatureFlagService {
    func allFlags() async -> [FeatureFlag: Bool] {
        var result: [FeatureFlag: Bool] = [:]
        for flag in FeatureFlag.allCases {
            result[flag] = await isEnabled(flag)
        }
        return result
    }
}

/// Thread-safe local feature flag store with compile-time defaults and optional
/// runtime overrides (for tests, debug menus, or staged rollouts).
public actor LocalFeatureFlagService: FeatureFlagService {
    private var overrides: [FeatureFlag: Bool]

    public init(overrides: [FeatureFlag: Bool] = [:]) {
        self.overrides = overrides
    }

    public func isEnabled(_ flag: FeatureFlag) -> Bool {
        overrides[flag] ?? flag.defaultValue
    }

    public func setOverride(_ value: Bool?, for flag: FeatureFlag) {
        if let value {
            overrides[flag] = value
        } else {
            overrides.removeValue(forKey: flag)
        }
    }

    public func resetOverrides() {
        overrides.removeAll()
    }

    public func allFlags() -> [FeatureFlag: Bool] {
        var result: [FeatureFlag: Bool] = [:]
        result.reserveCapacity(FeatureFlag.allCases.count)
        for flag in FeatureFlag.allCases {
            result[flag] = overrides[flag] ?? flag.defaultValue
        }
        return result
    }
}
