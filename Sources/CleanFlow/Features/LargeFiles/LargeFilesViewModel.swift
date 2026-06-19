import SwiftUI
import Observation

@MainActor
@Observable
final class LargeFilesViewModel {
    enum SortOrder: String, CaseIterable, Identifiable {
        case sizeDescending, sizeAscending, recent, name
        var id: String { rawValue }
        var title: String {
            switch self {
            case .sizeDescending: return "Largest first"
            case .sizeAscending:  return "Smallest first"
            case .recent:         return "Recently used"
            case .name:           return "Name"
            }
        }
    }

    private let services: AppServices
    private var files: [FileItem] = []
    var sortOrder: SortOrder = .sizeDescending
    var isLoading = true

    init(services: AppServices) { self.services = services }

    func load() async {
        isLoading = true
        files = await services.index.largeFiles()
        isLoading = false
    }

    var sortedFiles: [FileItem] {
        switch sortOrder {
        case .sizeDescending: return files.sorted { $0.size > $1.size }
        case .sizeAscending:  return files.sorted { $0.size < $1.size }
        case .recent:         return files.sorted { $0.lastAccess > $1.lastAccess }
        case .name:           return files.sorted { $0.name.localizedCompare($1.name) == .orderedAscending }
        }
    }

    var totalBytes: Int64 { files.reduce(0) { $0 + $1.size } }
}
