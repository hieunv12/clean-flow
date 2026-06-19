import SwiftUI
import Observation

@MainActor
@Observable
final class DuplicateViewModel {
    private let services: AppServices

    /// Rule for which copy to keep when auto-selecting.
    enum KeepRule: String, CaseIterable, Identifiable {
        case newest, oldest, firstFound
        var id: String { rawValue }
        var title: String {
            switch self {
            case .newest:     return "Keep newest"
            case .oldest:     return "Keep oldest"
            case .firstFound: return "Keep first found"
            }
        }
    }

    var groups: [DuplicateGroup] = []
    var keepRule: KeepRule = .newest
    /// Files marked for removal (by id).
    var markedForRemoval: Set<FileItem.ID> = []
    var isLoading = true

    init(services: AppServices) {
        self.services = services
    }

    func load() async {
        isLoading = true
        groups = await services.index.duplicateGroups()
        applyRule()
        isLoading = false
    }

    var reclaimable: Int64 {
        groups
            .flatMap(\.files)
            .filter { markedForRemoval.contains($0.id) }
            .reduce(0) { $0 + $1.size }
    }

    var markedCount: Int { markedForRemoval.count }

    func isMarked(_ file: FileItem) -> Bool { markedForRemoval.contains(file.id) }

    func toggle(_ file: FileItem) {
        if markedForRemoval.contains(file.id) {
            markedForRemoval.remove(file.id)
        } else {
            markedForRemoval.insert(file.id)
        }
    }

    /// Auto-mark all copies except the one to keep, per the current rule.
    func applyRule() {
        markedForRemoval.removeAll()
        for group in groups {
            let keeper: FileItem?
            switch keepRule {
            case .newest:     keeper = group.files.max { $0.dateAdded < $1.dateAdded }
            case .oldest:     keeper = group.files.min { $0.dateAdded < $1.dateAdded }
            case .firstFound: keeper = group.files.first
            }
            for file in group.files where file.id != keeper?.id {
                markedForRemoval.insert(file.id)
            }
        }
    }
}
