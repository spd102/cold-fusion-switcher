//
//  ColdFusionService.swift
//  ColdFusion Switcher
//
//  Created by Sean Dyer on 9/18/26.
//

import Foundation

final class ColdFusionService {
    
    //Helper method to start ColdFusion
    func start(_ runtime: ColdFusionRuntime) async throws {
        //Prevent startup when another runtime is already active.
        let currentVersion = detectRunningVersion()
        guard currentVersion == .unknown else {
            throw ColdFusionServiceError.scriptFailed(
                path: "Start \(runtime.version.rawValue)",
                output: """
                ColdFusion startup was blocked.

                Detected runtime: \(currentVersion.rawValue)

                Stop the existing ColdFusion runtime before
                starting another instance.
                """
            )
        }
        switch runtime.version {
        case .cf2023:
            try await runShortcut(named: "Start ColdFusion 2023 Server")
        case .cf2025:
            try await runShortcut(named: "Start ColdFusion 2025 Server")
        case .unknown, .conflict:
            return
        }
        let finalStatus = await waitUntilReady(expectedVersion: runtime.version)
        guard finalStatus.state == .ready,
              finalStatus.version == runtime.version else {
            throw ColdFusionServiceError.scriptFailed(
                path: "Start \(runtime.version.rawValue)",
                output: "ColdFusion did not become ready within 30 seconds."
            )
        }
    }
    
    //Helper method to stop ColdFusion
    func stop(_ runtime: ColdFusionRuntime) async throws {
        switch runtime.version {
        case .cf2023:
            try await runShortcut(named: "Stop ColdFusion 2023 Server")
        case .cf2025:
            try await runShortcut(named: "Stop ColdFusion 2025 Server")
        case .unknown, .conflict:
            return
        }
        guard await waitUntilStopped() else {
            throw ColdFusionServiceError.scriptFailed(
                path: runtime.stopScript,
                output: "Timed out waiting for ColdFusion to stop."
            )
        }
    }
    
    //Helper method to switch ColdFusion versions
    func switchTo(_ runtime: ColdFusionRuntime) async throws -> ColdFusionStatus {
        let currentVersion = detectRunningVersion()
        //Refuse to switch when multiple runtimes are detected.
        guard currentVersion != .conflict else {
            throw ColdFusionServiceError.scriptFailed(
                path: "Switch ColdFusion Runtime",
                output: """
                Multiple ColdFusion runtimes are currently running.

                Stop the conflicting runtimes manually before attempting
                another switch.
                """
            )
        }
        if currentVersion == runtime.version {
            return await getStatus()
        }
        switch currentVersion {
        case .cf2023:
            try await stop(.cf2023)
        case .cf2025:
            try await stop(.cf2025)
        case .unknown, .conflict:
            break
        }
        //Start the requested runtime.
        try await start(runtime)
        return await getStatus()
    }
    
    //Helper method to detect running ColdFusion version...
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
            let processLines = output.split(separator: "\n")
            var found2023 = false
            var found2025 = false
            for line in processLines {
                let command = String(line)
                guard command.contains("java"), command.contains("-Dcoldfusion.home=") else {
                    continue
                }
                if command.contains("-Dcoldfusion.home=/Applications/ColdFusion2023") {
                    found2023 = true
                }
                if command.contains("-Dcoldfusion.home=/Applications/ColdFusion2025") {
                    found2025 = true
                }
            }
            //Both runtimes detected — report a conflict.
            if found2023 && found2025 {
                return .conflict
            }
            if found2023 {
                return .cf2023
            }
            if found2025 {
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
    
    //Helper Method to run macOS shortcuts...
    private func runShortcut(named name: String) async throws {
        try await Task.detached {
            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/usr/bin/shortcuts")
            process.arguments = ["run", name]
            process.standardOutput = FileHandle.standardOutput
            process.standardError = FileHandle.standardError
            try process.run()
            process.waitUntilExit()
            guard process.terminationStatus == 0 else {
                throw ColdFusionServiceError.scriptFailed(
                    path: name,
                    output: "Shortcut exited with status \(process.terminationStatus)"
                )
            }
        }.value
    }
    
    //Helper method to run CLI scripts
    private func runScript(at path: String) async throws {
        try await Task.detached {
            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/bin/sh")
            process.arguments = [path]
            process.standardOutput = FileHandle.standardOutput
            process.standardError = FileHandle.standardError
            try process.run()
            process.waitUntilExit()
            guard process.terminationStatus == 0 else {
                throw ColdFusionServiceError.scriptFailed(
                    path: path,
                    output: "Script exited with status \(process.terminationStatus)"
                )
            }
        }.value
    }
    
    //Wait for the requested ColdFusion runtime to finish bootstrapping...
    private func waitUntilReady(expectedVersion: ColdFusionVersion, timeout: Duration = .seconds(30), pollInterval: Duration = .seconds(1)) async -> ColdFusionStatus {
        let clock = ContinuousClock()
        let deadline = clock.now.advanced(by: timeout)
        while clock.now < deadline {
            let status = await getStatus()
            if status.version == expectedVersion && status.state == .ready {
                return status
            }
            try? await Task.sleep(for: pollInterval)
        }
        return await getStatus()
    }
    
    //Wait for the ColdFusion process to terminate...
    private func waitUntilStopped(
        timeout: Duration = .seconds(30),
        pollInterval: Duration = .seconds(1)
    ) async -> Bool {
        let clock = ContinuousClock()
        let deadline = clock.now.advanced(by: timeout)
        while clock.now < deadline {
            if detectRunningVersion() == .unknown {
                return true
            }
            try? await Task.sleep(for: pollInterval)
        }
        return detectRunningVersion() == .unknown
    }
}
