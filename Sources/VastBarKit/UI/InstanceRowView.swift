import AppKit
import SwiftUI

public struct InstanceRowView: View {
    public let instance: VastInstance
    private let onOpenDetails: (VastInstance) -> Void

    public init(instance: VastInstance, onOpenDetails: @escaping (VastInstance) -> Void = { _ in }) {
        self.instance = instance
        self.onOpenDetails = onOpenDetails
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                statusBadge

                VStack(alignment: .leading, spacing: 4) {
                    Text(instance.displayName)
                        .font(.headline)

                    Text(instance.gpuName.map { gpuName in
                        if let numGpus = instance.numGpus {
                            return "\(gpuName) • \(numGpus)x GPU"
                        }
                        return gpuName
                    } ?? "GPU details unavailable")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                }

                Spacer()

                Text(DashboardFormatting.hourlyRate(instance.dphTotal))
                    .font(.system(.subheadline, design: .rounded).weight(.semibold))
                    .foregroundStyle(.primary)
            }

            Grid(alignment: .leading, horizontalSpacing: 10, verticalSpacing: 4) {
                GridRow {
                    Text("ID")
                        .foregroundStyle(.secondary)
                    Text(String(instance.id))
                }

                GridRow {
                    Text("SSH")
                        .foregroundStyle(.secondary)
                    Text(sshSummary)
                        .textSelection(.enabled)
                }

                if let publicIpaddr = instance.publicIpaddr {
                    GridRow {
                        Text("IP")
                            .foregroundStyle(.secondary)
                        Text(publicIpaddr)
                            .textSelection(.enabled)
                    }
                }

                GridRow {
                    Text("Image")
                        .foregroundStyle(.secondary)
                    Text(instance.imageUUID ?? "Unavailable")
                        .lineLimit(1)
                        .truncationMode(.middle)
                }

                if let startDate = instance.startDate {
                    GridRow {
                        Text("Started")
                            .foregroundStyle(.secondary)
                        Text(DashboardFormatting.absoluteDateTime(startDate))
                    }
                }

                GridRow {
                    Text("GPU memory")
                        .foregroundStyle(.secondary)
                    Text(gpuMemorySummary)
                }
            }
            .font(.caption)

            HStack(spacing: 8) {
                Button("Details") {
                    onOpenDetails(instance)
                }
                .buttonStyle(.borderedProminent)

                if let sshCommand = instance.sshCommand {
                    Button("Copy SSH") {
                        copyToClipboard(sshCommand)
                    }
                    .buttonStyle(.bordered)
                }

                if let host = instance.sshHost {
                    Button("Copy Host") {
                        copyToClipboard(host)
                    }
                    .buttonStyle(.bordered)
                }
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color(NSColor.controlBackgroundColor))
        )
    }

    private var sshSummary: String {
        if let sshHost = instance.sshHost, let sshPort = instance.sshPort {
            return "\(sshHost):\(sshPort)"
        }

        return "Unavailable"
    }

    private var gpuMemorySummary: String {
        DashboardFormatting.gpuMemoryUsage(
            usage: instance.vmemUsage,
            total: instance.totalGPUMemoryInMegabytes
        )
    }

    private var statusBadge: some View {
        Text(instance.actualStatus.capitalized)
            .font(.system(.caption, design: .rounded).weight(.bold))
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .background(statusColor.opacity(0.18), in: Capsule())
            .foregroundStyle(statusColor)
    }

    private var statusColor: Color {
        switch instance.actualStatus.lowercased() {
        case "running":
            return .green
        case "stopped", "inactive":
            return .orange
        case "error", "failed":
            return .red
        default:
            return .blue
        }
    }

    private func copyToClipboard(_ value: String) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(value, forType: .string)
    }
}
