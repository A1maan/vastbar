import AppKit
import SwiftUI

public struct MenuBarContentView: View {
    @ObservedObject private var appState: AppState
    @State private var selectedInstance: VastInstance?
    private let onOpenSettings: () -> Void

    public init(appState: AppState, onOpenSettings: @escaping () -> Void) {
        self.appState = appState
        self.onOpenSettings = onOpenSettings
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            header

            if let errorState = appState.errorState {
                errorBanner(errorState)
            }

            Divider()

            content

            Divider()

            footer
        }
        .padding(14)
        .onAppear {
            appState.menuPresented()
        }
        .sheet(item: $selectedInstance) { instance in
            InstanceDetailView(instance: instance)
        }
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Vast.ai")
                    .font(.title3.weight(.semibold))

                Text(DashboardFormatting.currency(appState.balance))
                    .font(.system(size: 24, weight: .bold, design: .rounded))

                Text("\(appState.instances.count) instance\(appState.instances.count == 1 ? "" : "s")")
                    .foregroundStyle(.secondary)

                Grid(alignment: .leading, horizontalSpacing: 8, verticalSpacing: 3) {
                    GridRow {
                        Text("Runway")
                            .foregroundStyle(.secondary)
                        Text(DashboardFormatting.creditRunway(appState.estimatedCreditRunway))
                    }

                    GridRow {
                        Text("Burn")
                            .foregroundStyle(.secondary)
                        Text(DashboardFormatting.hourlyRate(appState.estimatedHourlySpend))
                    }
                }
                .font(.caption)

                Text("Updated \(DashboardFormatting.absoluteDateTime(appState.lastUpdated))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button {
                Task {
                    await appState.refresh(force: true)
                }
            } label: {
                if appState.isRefreshing {
                    ProgressView()
                        .controlSize(.small)
                } else {
                    Label("Refresh", systemImage: "arrow.clockwise")
                }
            }
            .buttonStyle(.borderedProminent)
            .disabled(!appState.hasConfiguredAPIKey)
        }
    }

    @ViewBuilder
    private var content: some View {
        if !appState.hasConfiguredAPIKey {
            missingKeyState
        } else if appState.instances.isEmpty {
            emptyState
        } else {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 10) {
                    ForEach(appState.instances) { instance in
                        InstanceRowView(instance: instance) { selectedInstance in
                            self.selectedInstance = selectedInstance
                        }
                    }
                }
            }
        }
    }

    private var footer: some View {
        HStack {
            Button("Open Vast Console") {
                open(url: URL(string: "https://cloud.vast.ai/instances/"))
            }
            .buttonStyle(.link)

            Spacer()

            Button("Settings") {
                openSettings()
            }
            .buttonStyle(.plain)

            Button("Quit") {
                NSApp.terminate(nil)
            }
            .buttonStyle(.plain)
        }
    }

    private var missingKeyState: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("No API key configured")
                .font(.headline)
            Text("Open Settings, paste a Vast.ai read-only API key, and save it to the macOS Keychain.")
                .foregroundStyle(.secondary)
            Button("Open Settings") {
                openSettings()
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("No active instances")
                .font(.headline)
            Text("Your account is connected, but Vast.ai did not return any instances.")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private func errorBanner(_ errorState: DashboardErrorState) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: iconName(for: errorState.severity))
                .foregroundStyle(color(for: errorState.severity))

            Text(errorState.message)
                .font(.caption)
                .foregroundStyle(.primary)

            Spacer(minLength: 0)
        }
        .padding(10)
        .background(color(for: errorState.severity).opacity(0.12), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private func iconName(for severity: DashboardErrorState.Severity) -> String {
        switch severity {
        case .info:
            return "info.circle.fill"
        case .warning:
            return "exclamationmark.triangle.fill"
        case .critical:
            return "xmark.octagon.fill"
        }
    }

    private func color(for severity: DashboardErrorState.Severity) -> Color {
        switch severity {
        case .info:
            return .blue
        case .warning:
            return .orange
        case .critical:
            return .red
        }
    }

    private func openSettings() {
        onOpenSettings()
    }

    private func open(url: URL?) {
        guard let url else {
            return
        }

        NSWorkspace.shared.open(url)
    }
}
