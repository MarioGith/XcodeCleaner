import Foundation

enum XcodeDataCategoryType: String, CaseIterable, Identifiable {
    case derivedData = "DerivedData"
    case archives = "Archives"
    case deviceSupport = "iOS Device Support"
    case watchOSDeviceSupport = "watchOS Device Support"
    case coreSimulator = "Simulators"
    case xcodeCache = "Xcode Caches"
    case previewsCache = "SwiftUI Previews"

    var id: String { rawValue }

    var path: String {
        let home = FileManager.default.homeDirectoryForCurrentUser.path
        switch self {
        case .derivedData:
            return "\(home)/Library/Developer/Xcode/DerivedData"
        case .archives:
            return "\(home)/Library/Developer/Xcode/Archives"
        case .deviceSupport:
            return "\(home)/Library/Developer/Xcode/iOS DeviceSupport"
        case .watchOSDeviceSupport:
            return "\(home)/Library/Developer/Xcode/watchOS DeviceSupport"
        case .coreSimulator:
            return "\(home)/Library/Developer/CoreSimulator/Devices"
        case .xcodeCache:
            return "\(home)/Library/Caches/com.apple.dt.Xcode"
        case .previewsCache:
            return "\(home)/Library/Developer/Xcode/UserData/Previews/Simulator Devices"
        }
    }

    var icon: String {
        switch self {
        case .derivedData: return "hammer.fill"
        case .archives: return "archivebox.fill"
        case .deviceSupport: return "iphone"
        case .watchOSDeviceSupport: return "applewatch"
        case .coreSimulator: return "apps.iphone"
        case .xcodeCache: return "internaldrive.fill"
        case .previewsCache: return "eye.fill"
        }
    }

    var description: String {
        switch self {
        case .derivedData:
            return "Build products and indexes for each project"
        case .archives:
            return "Exported app archives for distribution"
        case .deviceSupport:
            return "Debug symbols for connected iOS devices"
        case .watchOSDeviceSupport:
            return "Debug symbols for connected watchOS devices"
        case .coreSimulator:
            return "⚠️ Simulator data — close Simulator.app before deleting"
        case .xcodeCache:
            return "Xcode internal caches"
        case .previewsCache:
            return "SwiftUI preview simulator data"
        }
    }

    var isDangerous: Bool {
        switch self {
        case .coreSimulator, .archives:
            return true
        default:
            return false
        }
    }
}

struct XcodeDataItem: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let path: String
    let size: Int64
    let category: XcodeDataCategoryType
    let modifiedDate: Date?

    private static let dateFormatter: RelativeDateTimeFormatter = {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter
    }()

    var formattedSize: String {
        ByteCountFormatter.string(fromByteCount: size, countStyle: .file)
    }

    var formattedDate: String {
        guard let date = modifiedDate else { return "Unknown" }
        return Self.dateFormatter.localizedString(for: date, relativeTo: Date())
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    static func == (lhs: XcodeDataItem, rhs: XcodeDataItem) -> Bool {
        lhs.id == rhs.id
    }
}

struct CategoryGroup: Identifiable {
    let id: XcodeDataCategoryType
    let type: XcodeDataCategoryType
    var items: [XcodeDataItem]
    var totalSize: Int64 { items.reduce(0) { $0 + $1.size } }
    var exists: Bool

    var formattedSize: String {
        ByteCountFormatter.string(fromByteCount: totalSize, countStyle: .file)
    }
}
