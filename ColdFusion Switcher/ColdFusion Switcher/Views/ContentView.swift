import SwiftUI

struct ContentView: View {
    
    private let coldFusionService = ColdFusionService()
    
    @State private var status = ColdFusionStatus(
        version: .unknown,
        state: .stopped,
        httpStatusCode: nil
    )
    
    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "server.rack")
                .font(.system(size: 48))
            Text("ColdFusion Switcher")
                .font(.largeTitle)
                .fontWeight(.semibold)
            VStack(spacing: 8) {
                Text("Detected Runtime")
                    .font(.headline)
                Text(status.version.rawValue)
                    .font(.title2)
                Text("Status: \(status.state.rawValue)")
                if let httpStatusCode = status.httpStatusCode {
                    Text("HTTP \(httpStatusCode)")
                }
            }
            Button("Refresh Status") {
                refreshStatus()
            }
            if status.version == .unknown {
                Button("Start ColdFusion 2023") {
                    Task {
                        do {
                            try await coldFusionService.start(.cf2023)
                            await loadStatus()
                        } catch {
                            print("Failed to start ColdFusion 2023: \(error)")
                        }
                    }
                }
                Button("Start ColdFusion 2025") {
                    Task {
                        do {
                            try await coldFusionService.start(.cf2025)
                            await loadStatus()
                        } catch {
                            print("Failed to start ColdFusion 2025: \(error)")
                        }
                    }
                }
            }
            if status.version == .cf2023 || status.version == .cf2025 {
                let targetRuntime: ColdFusionRuntime = status.version == .cf2023 ? .cf2025 : .cf2023
                Button("Switch to \(targetRuntime.version.rawValue)") {
                    Task {
                        do {
                            status = try await coldFusionService.switchTo(targetRuntime)
                        } catch {
                            print("Failed to switch to \(targetRuntime.version.rawValue): \(error)")
                        }
                    }
                }
            }
            if status.version == .cf2023 || status.version == .cf2025 {
                Button("Stop \(status.version.rawValue)") {
                    Task {
                        do {
                            let runtime: ColdFusionRuntime = status.version == .cf2023 ? .cf2023 : .cf2025
                            try await coldFusionService.stop(runtime)
                            await loadStatus()
                        } catch {
                            print("Failed to stop \(status.version.rawValue): \(error)")
                        }
                    }
                }
            }
        }
        .padding(40)
        .frame(minWidth: 500, minHeight: 350)
        .task {
            await loadStatus()
        }
    }
    
    private func refreshStatus() {
        Task {
            await loadStatus()
        }
    }
    
    @MainActor
    private func loadStatus() async {
        status = await coldFusionService.getStatus()
    }
}

#Preview {
    ContentView()
}
