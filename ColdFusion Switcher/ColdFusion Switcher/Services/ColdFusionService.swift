//
//  ColdFusionService.swift
//  ColdFusion Switcher
//
//  Created by Sean Dyer on 9/18/26.
//

import Foundation

final class ColdFusionService {
    
    func start(_ runtime: ColdFusionRuntime) async throws {
        try await runScript(at: runtime.startScript)
    }
    
    func stop(_ runtime: ColdFusionRuntime) async throws {
        try await runScript(at: runtime.stopScript)
    }
    
    func switchTo(_ runtime: ColdFusionRuntime) async throws -> ColdFusionStatus {
        let currentVersion = detectRunningVersion()
        if currentVersion == runtime.version {
            return await getStatus()
        }
        switch currentVersion {
        case .cf2023:
            try await stop(.cf2023)
        case .cf2025:
            try await stop(.cf2025)
        case .unknown:
            break
        }
        try await start(runtime)
        return await getStatus()
    }

    func detectRunningVersion() -> ColdFusionVersion {
        let process = Process()
        let pipe = Pipe()
        process.executableURL = URL(fileURLWithPath: "/bin/ps")
        process.arguments = ["aux"]
        process.standardOutput = pipe
        process.standardError = pipe
        do {
            try process.run()
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            process.waitUntilExit()
            guard let output = String(data: data, encoding: .utf8) else {
                return .unknown
            }
            if output.contains("-Dcoldfusion.home=/Applications/ColdFusion2023/") {
                return .cf2023
            }
            if output.contains("-Dcoldfusion.home=/Applications/ColdFusion2025/") {
                return .cf2025
            }
            return .unknown
        } catch {
            print("ColdFusion process detection failed: \(error)")
            return .unknown
        }
    }

    //Helper method to check health of ColdFusion
    func checkHealth() async -> (state: ColdFusionState, httpStatusCode: Int?) {
        guard let url = URL(string: "http://localhost:8500/") else {
            return (.error, nil)
        }
        var request = URLRequest(url: url)
        request.httpMethod = "HEAD"
        request.timeoutInterval = 5

        do {
            let (_, response) = try await URLSession.shared.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse else {
                return (.error, nil)
            }
            let statusCode = httpResponse.statusCode
            if (200...299).contains(statusCode) {
                return (.ready, statusCode)
            }
            return (.error, statusCode)
        } catch {
            return (.stopped, nil)
        }
    }
    
    //Helper method to get ColdFusion's status
    func getStatus() async -> ColdFusionStatus {
        let version = detectRunningVersion()
        let health = await checkHealth()

        return ColdFusionStatus(
            version: version,
            state: health.state,
            httpStatusCode: health.httpStatusCode
        )
    }
    
    private func runScript(at path: String) async throws {
        try await Task.detached {
            let process = Process()
            let pipe = Pipe()
            process.executableURL = URL(fileURLWithPath: "/bin/sh")
            process.arguments = [path]
            process.standardOutput = pipe
            process.standardError = pipe
            try process.run()
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            process.waitUntilExit()
            let output = String(data: data, encoding: .utf8) ?? ""
            guard process.terminationStatus == 0 else {
                throw ColdFusionServiceError.scriptFailed(path: path, output: output)
            }
            if !output.isEmpty {
                print(output)
            }
        }.value
    }

}
