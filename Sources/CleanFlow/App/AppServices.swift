import Foundation

/// Composition root for all services. Immutable + Sendable so it can be shared
/// freely across actors and the main-actor view models.
final class AppServices: Sendable {
    let storage: StorageService
    let index: IndexService
    let permission: PermissionService
    let scan: ScanService
    let clean: CleanService

    init() {
        let storage = StorageService()
        self.storage = storage
        self.index = IndexService()
        self.permission = PermissionService()
        self.scan = ScanService()
        self.clean = CleanService(storage: storage)
    }
}
