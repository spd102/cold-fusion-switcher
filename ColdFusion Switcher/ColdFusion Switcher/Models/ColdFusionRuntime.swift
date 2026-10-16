//
//  ColdFusionRuntime.swift
//  ColdFusion Switcher
//
//  Created by Sean Dyer on 9/18/26.
//

import Foundation

enum ColdFusionVersion: String, Equatable {
    case cf2023 = "ColdFusion 2023"
    case cf2025 = "ColdFusion 2025"
    case conflict = "Multiple ColdFusion Runtimes"
    case unknown = "Unknown"
}

enum ColdFusionState: String {
    case stopped = "Stopped"
    case starting = "Starting"
    case ready = "Ready"
    case error = "Error"
}

struct ColdFusionStatus {
    let version: ColdFusionVersion
    let state: ColdFusionState
    let httpStatusCode: Int?
}

enum ColdFusionServiceError: LocalizedError {
    case scriptFailed(path: String, output: String)
    var errorDescription: String? {
        switch self {
        case .scriptFailed(let path, let output):
            return """
            ColdFusion could not complete the requested operation.

            Operation: \(path)

            Details: \(output)
            """
        }
    }
}

struct ColdFusionRuntime {
    let version: ColdFusionVersion
    let installPath: String
    let startScript: String
    let stopScript: String

    static let cf2023 = ColdFusionRuntime(
        version: .cf2023,
        installPath: "/Applications/ColdFusion2023",
        startScript: "/Applications/ColdFusion2023/cfusion/bin/cfstart.sh",
        stopScript: "/Applications/ColdFusion2023/cfusion/bin/cfstop.sh"
    )

    static let cf2025 = ColdFusionRuntime(
        version: .cf2025,
        installPath: "/Applications/ColdFusion2025",
        startScript: "/Applications/ColdFusion2025/cfusion/bin/cfstart.sh",
        stopScript: "/Applications/ColdFusion2025/cfusion/bin/cfstop.sh"
    )
}
