import AppKit
import SwiftUI

public struct InstanceDetailView: View {
    public let instance: VastInstance
    @Environment(\.dismiss) private var dismiss

    public init(instance: VastInstance) {
        self.instance = instance
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            header

            Divider()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    section("GPU") {
                        metricGrid([
                            Metric(label: "Load", value: DashboardFormatting.percentage(instance.gpuUtil)),
                            Metric(label: "VRAM used", value: gpuMemoryUsage),
                            Metric(label: "VRAM per GPU", value: gpuMemoryPerGPU),
                            Metric(label: "GPU count", value: "\(instance.gpuCount)x"),
                            Metric(label: "Temperature", value: DashboardFormatting.temperatureCelsius(instance.gpuTemp))
                        ])
                    }

                    section("Storage") {
                        metricGrid([
                            Metric(label: "Usage", value: storageUsage),
                            Metric(label: "Disk", value: instance.diskName ?? "Unavailable"),
                            Metric(label: "Storage rate", value: DashboardFormatting.hourlyRate(instance.storageTotalCost)),
                            Metric(label: "Allocated", value: DashboardFormatting.gigabytes(instance.diskSpace))
                        ])
                    }

                    section("System") {
                        metricGrid([
                            Metric(label: "CPU", value: DashboardFormatting.percentage(instance.cpuUtil)),
                            Metric(label: "Memory", value: DashboardFormatting.memoryUsage(usage: instance.memUsage, limit: instance.memLimit)),
                            Metric(label: "Runtime left", value: instance.creditRunwayText ?? "Unavailable"),
                            Metric(label: "Current burn", value: DashboardFormatting.hourlyRate(instance.hourlyChargeEstimate))
                        ])
                    }

                    section("Connection") {
                        metricGrid([
                            Metric(label: "ID", value: String(instance.id), selectable: true),
                            Metric(label: "SSH", value: sshSummary, selectable: true),
                            Metric(label: "IP", value: instance.publicIpaddr ?? "Unavailable", selectable: true),
                            Metric(label: "Image", value: instance.imageUUID ?? "Unavailable", selectable: true)
                        ])
                    }
                }
            }

            HStack(spacing: 8) {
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

                Spacer()

                Button("Done") {
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding(18)
        .frame(width: 460, height: 520)
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 5) {
                Text(instance.displayName)
                    .font(.title3.weight(.semibold))

                Text(instance.gpuName.map { "\($0) • \(instance.gpuCount)x GPU" } ?? "GPU details unavailable")
                    .foregroundStyle(.secondary)

                if let startDate = instance.startDate {
                    Text("Started \(DashboardFormatting.absoluteDateTime(startDate))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            Text(instance.actualStatus.capitalized)
                .font(.system(.caption, design: .rounded).weight(.bold))
                .padding(.horizontal, 8)
                .padding(.vertical, 5)
                .background(statusColor.opacity(0.18), in: Capsule())
                .foregroundStyle(statusColor)
        }
    }

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
            content()
        }
    }

    private func metricGrid(_ metrics: [Metric]) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(0 ..< metrics.count, id: \.self) { index in
                MetricRow(metric: metrics[index])
            }
        }
        .font(.callout)
    }

    private var gpuMemoryUsage: String {
        DashboardFormatting.gpuMemoryUsage(
            usage: instance.vmemUsage,
            total: instance.totalGPUMemoryInMegabytes
        )
    }

    private var gpuMemoryPerGPU: String {
        guard let memory = instance.gpuMemoryPerGPUInMegabytes else {
            return "Unavailable"
        }

        return DashboardFormatting.gigabytes(memory / 1_024)
    }

    private var storageUsage: String {
        DashboardFormatting.storageUsage(
            usage: instance.diskUsage,
            utilization: instance.diskUtil,
            capacity: instance.diskSpace
        )
    }

    private var sshSummary: String {
        if let sshHost = instance.sshHost, let sshPort = instance.sshPort {
            return "\(sshHost):\(sshPort)"
        }

        return "Unavailable"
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

    private struct Metric: Identifiable {
        let id = UUID()
        let label: String
        let value: String
        var selectable = false
    }

    private struct MetricRow: View {
        let metric: Metric

        var body: some View {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(metric.label)
                    .foregroundStyle(.secondary)
                    .frame(width: 105, alignment: .leading)
                Text(metric.value)
                    .lineLimit(2)
                    .truncationMode(.middle)
                    .textSelection(.enabled)
                Spacer(minLength: 0)
            }
        }
    }
}
