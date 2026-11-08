import SwiftUI

struct ContentView: View {
    
    //MARK: - Just regular ass variables!
    private let coldFusionService = ColdFusionService()
    //MARK: - State Variables...
    @State private var status = ColdFusionStatus(
        version: .unknown,
        state: .stopped,
        httpStatusCode: nil
    )
    @State private var isBusy = false
    @State private var operationMessage = ""
    @State private var errorMessage: String?
    
    var body: some View {
        VStack(spacing: 16) {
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
                if status.version == .conflict {
                    VStack(spacing: 8) {
                        Label(
                            "Multiple ColdFusion runtimes detected",
                            systemImage: "exclamationmark.triangle.fill"
                        )
                        .font(.headline)
                        .foregroundStyle(.orange)
                        Text(
                            "ColdFusion 2023 and 2025 are both running. " +
                            "Stop the conflicting runtimes manually, " +
                            "then refresh the status."
                        )
                        .font(.subheadline)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                    }
                    .padding(.top, 8)
                }
            }
            ZStack {
                if isBusy {
                    ProgressView(operationMessage)
                        .progressViewStyle(.circular)
                }
            }
            .frame(height: 65)
            Button("Refresh Status") {
                refreshStatus()
            }
            if status.version == .unknown {
                Button("Start ColdFusion 2023") {
                    Task { @MainActor in
                        guard !isBusy else { return }
                        operationMessage = "Starting ColdFusion 2023..."
                        isBusy = true
                        defer { isBusy = false }
                        do {
                            try await coldFusionService.start(.cf2023)
                            await loadStatus()
                        } catch {
                            await loadStatus()
                            errorMessage = error.localizedDescription
                        }
                    }
                }
                Button("Start ColdFusion 2025") {
                    Task { @MainActor in
                        guard !isBusy else { return }
                        operationMessage = "Starting ColdFusion 2025..."
                        isBusy = true
                        defer { isBusy = false }
                        do {
                            try await coldFusionService.start(.cf2025)
                            await loadStatus()
                        } catch {
                            await loadStatus()
                            errorMessage = error.localizedDescription
                        }
                    }
                }
            }
            if status.version == .cf2023 || status.version == .cf2025 {
                let targetRuntime: ColdFusionRuntime = status.version == .cf2023 ? .cf2025 : .cf2023
                Button("Switch to \(targetRuntime.version.rawValue)") {
                    Task { @MainActor in
                        guard !isBusy else { return }
                        operationMessage = "Switching to \(targetRuntime.version.rawValue)..."
                        isBusy = true
                        defer { isBusy = false }
                        do {
                            status = try await coldFusionService.switchTo(targetRuntime)
                        } catch {
                            await loadStatus()
                            errorMessage = error.localizedDescription
                        }
                    }
                }
            }
            if status.version == .cf2023 || status.version == .cf2025 {
                Button("Stop \(status.version.rawValue)") {
                    Task { @MainActor in
                        guard !isBusy else { return }
                        operationMessage = "Stopping \(status.version.rawValue)..."
                        isBusy = true
                        defer { isBusy = false }
                        do {
                            let runtime: ColdFusionRuntime = status.version == .cf2023 ? .cf2023 : .cf2025
                            try await coldFusionService.stop(runtime)
                            await loadStatus()
                        } catch {
                            await loadStatus()
                            errorMessage = error.localizedDescription
                        }
                    }
                }
            }
        }
        .disabled(isBusy)
        .padding(40)
        .frame(minWidth: 500, minHeight: 450)
        .task {
            await loadStatus()
        }
        .alert(
            "ColdFusion Operation Failed",
            isPresented: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )
        ) {
            Button("OK", role: .cancel) {
                errorMessage = nil
            }
        } message: {
            Text(errorMessage ?? "An unexpected error occurred.")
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
