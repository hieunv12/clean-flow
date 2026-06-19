import SwiftUI
import Observation

@MainActor
@Observable
final class DashboardViewModel {
    private let services: AppServices

    var reclaimable: Int64 = 0
    var healthScore: Int = 0
    var lastScanDate: Date?
    var filesTracked: Int = 0
    var quarantineBytes: Int64 = 0
    var categorySummary: [ScanCategory] = []
    var recentJobs: [CleanJob] = []
    var isLoading: Bool = true

    init(services: AppServices) {
        self.services = services
    }

    func load() async {
        isLoading = true
        let result = await services.storage.lastScanResult()
        let jobs = await services.storage.jobs()
        let quarantine = await services.storage.quarantineTotalBytes()

        reclaimable = result?.reclaimable ?? 0
        categorySummary = (result?.categories ?? []).sorted { $0.reclaimable > $1.reclaimable }
        lastScanDate = result?.scannedAt
        filesTracked = result?.filesScanned ?? 0
        recentJobs = Array(jobs.prefix(4))
        quarantineBytes = quarantine
        healthScore = Self.computeHealth(reclaimable: reclaimable)
        isLoading = false
    }

    /// Simple health heuristic: more reclaimable junk → lower score.
    static func computeHealth(reclaimable: Int64) -> Int {
        let gb = Double(reclaimable) / 1_000_000_000
        let score = 100 - Int((gb * 2.4).rounded())
        return max(42, min(100, score))
    }

    var healthTint: Tint {
        switch healthScore {
        case 80...:  return .green
        case 60..<80: return .yellow
        default:      return .orange
        }
    }

    var healthLabel: String {
        switch healthScore {
        case 80...:   return "Healthy"
        case 60..<80: return "Good"
        default:      return "Needs attention"
        }
    }
}
