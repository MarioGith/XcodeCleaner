import Foundation

actor XcodeScanner {
    private let fileManager = FileManager.default

    func scan() -> [CategoryGroup] {
        XcodeDataCategoryType.allCases.map { category in
            let path = category.path
            let exists = fileManager.fileExists(atPath: path)
            let items = exists ? scanDirectory(path: path, category: category) : []
            return CategoryGroup(id: category, type: category, items: items, exists: exists)
        }
    }

    private func scanDirectory(path: String, category: XcodeDataCategoryType) -> [XcodeDataItem] {
        guard let contents = try? fileManager.contentsOfDirectory(atPath: path) else {
            return []
        }

        return contents.compactMap { name in
            guard !name.hasPrefix(".") else { return nil }
            let fullPath = URL(fileURLWithPath: path).appendingPathComponent(name).path
            let size = directorySize(path: fullPath)
            let modDate = modifiedDate(path: fullPath)

            let displayName: String
            if category == .derivedData {
                // DerivedData folders are named "ProjectName-hash"
                displayName = name.components(separatedBy: "-").dropLast().joined(separator: "-")
            } else {
                displayName = name
            }

            return XcodeDataItem(
                name: displayName.isEmpty ? name : displayName,
                path: fullPath,
                size: size,
                category: category,
                modifiedDate: modDate
            )
        }
        .sorted { $0.size > $1.size }
    }

    private func directorySize(path: String) -> Int64 {
        guard let enumerator = fileManager.enumerator(
            at: URL(fileURLWithPath: path),
            includingPropertiesForKeys: [.fileSizeKey, .isDirectoryKey, .isSymbolicLinkKey],
            options: [.skipsHiddenFiles],
            errorHandler: nil
        ) else {
            return fileSize(path: path)
        }

        var totalSize: Int64 = 0
        for case let url as URL in enumerator {
            guard let values = try? url.resourceValues(
                    forKeys: [.fileSizeKey, .isDirectoryKey, .isSymbolicLinkKey]),
                  values.isSymbolicLink != true,
                  values.isDirectory == false,
                  let size = values.fileSize else {
                continue
            }
            totalSize += Int64(size)
        }
        return totalSize
    }

    private func fileSize(path: String) -> Int64 {
        guard let attrs = try? fileManager.attributesOfItem(atPath: path),
              let size = attrs[.size] as? Int64 else {
            return 0
        }
        return size
    }

    private func modifiedDate(path: String) -> Date? {
        guard let attrs = try? fileManager.attributesOfItem(atPath: path) else {
            return nil
        }
        return attrs[.modificationDate] as? Date
    }

    func deleteItems(_ items: [XcodeDataItem]) -> (deleted: Int, freed: Int64, errors: [String]) {
        var deleted = 0
        var freed: Int64 = 0
        var errors: [String] = []

        for item in items {
            // Security: validate path is within the expected category directory
            let allowedBase = item.category.path
            let itemURL = URL(fileURLWithPath: item.path).standardized
            let baseURL = URL(fileURLWithPath: allowedBase).standardized
            guard itemURL.path.hasPrefix(baseURL.path + "/") else {
                errors.append("\(item.name): path outside expected directory, skipping")
                continue
            }

            do {
                try fileManager.removeItem(at: itemURL)
                deleted += 1
                freed += item.size
            } catch {
                errors.append("\(item.name): \(error.localizedDescription)")
            }
        }

        return (deleted, freed, errors)
    }
}
