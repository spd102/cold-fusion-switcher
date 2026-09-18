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
            Button("Switch to ColdFusion 2025") {
                Task {
                    do {
                        status = try await coldFusionService.switchTo(.cf2025)
                    } catch {
                        print("Failed to switch to ColdFusion 2025: \(error)")
                    }
                }
            }
            Button("Stop ColdFusion 2025") {
                Task {
                    do {
                        try await coldFusionService.stop(.cf2025)
                        await loadStatus()
                    } catch {
                        print("Failed to stop ColdFusion 2025: \(error)")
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
