import SwiftUI

public struct SettingsView: View {
    @ObservedObject private var appState: AppState

    @State private var apiKeyDraft = ""
    @State private var isTesting = false
    @State private var testMessage: String?
    @State private var testSucceeded = false

    public init(appState: AppState) {
        self.appState = appState
        _apiKeyDraft = State(initialValue: appState.currentAPIKeyForEditing())
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Vast.ai Settings")
                .font(.title2.bold())

            VStack(alignment: .leading, spacing: 8) {
                Text("API Key")
                    .font(.headline)

                SecureField("vast-…", text: $apiKeyDraft)
                    .textFieldStyle(.roundedBorder)

                if !appState.apiKeyPreview.isEmpty {
                    Text("Saved key: \(appState.apiKeyPreview)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Text("Recommended permissions: a restricted read-only key with `user_read` and `instance_read` access.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Refresh Interval")
                    .font(.headline)

                Picker("Refresh interval", selection: refreshIntervalBinding) {
                    Text("30 seconds").tag(30)
                    Text("60 seconds").tag(60)
                    Text("120 seconds").tag(120)
                    Text("300 seconds").tag(300)
                }
                .pickerStyle(.segmented)
            }

            HStack(spacing: 10) {
                Button("Save") {
                    Task {
                        await appState.saveAPIKey(apiKeyDraft)
                    }
                }
                .buttonStyle(.borderedProminent)

                Button("Test Connection") {
                    Task {
                        await testConnection()
                    }
                }
                .buttonStyle(.bordered)
                .disabled(apiKeyDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isTesting)

                Button("Remove Key") {
                    Task {
                        apiKeyDraft = ""
                        await appState.removeAPIKey()
                    }
                }
                .buttonStyle(.bordered)
            }

            if let testMessage {
                Label(testMessage, systemImage: testSucceeded ? "checkmark.circle.fill" : "xmark.octagon.fill")
                    .foregroundStyle(testSucceeded ? .green : .red)
            }

            Spacer()
        }
    }

    private var refreshIntervalBinding: Binding<Int> {
        Binding(
            get: { Int(appState.refreshInterval) },
            set: { appState.refreshInterval = TimeInterval($0) }
        )
    }

    private func testConnection() async {
        isTesting = true
        defer { isTesting = false }

        do {
            let user = try await appState.testConnection(using: apiKeyDraft)
            testSucceeded = true
            testMessage = "Connected as \(user.email). Balance: \(DashboardFormatting.currency(user.balance))."
        } catch {
            testSucceeded = false
            testMessage = error.localizedDescription
        }
    }
}
