import Foundation

@MainActor
public enum DashboardFormatting {
    private static let currencyFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        formatter.maximumFractionDigits = 2
        return formatter
    }()

    private static let decimalFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 2
        return formatter
    }()

    private static let dateFormatter: RelativeDateTimeFormatter = {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        return formatter
    }()

    private static let shortDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }()

    public static func currency(_ value: Double?) -> String {
        guard let value else {
            return "—"
        }

        return currencyFormatter.string(from: NSNumber(value: value)) ?? String(format: "$%.2f", value)
    }

    public static func hourlyRate(_ value: Double?) -> String {
        guard let value else {
            return "—"
        }

        let amount = decimalFormatter.string(from: NSNumber(value: value)) ?? String(format: "%.2f", value)
        return "$\(amount)/hr"
    }

    public static func percentage(_ value: Double?) -> String {
        guard let value, value >= 0 else {
            return "Unavailable"
        }

        let normalized = value <= 1 ? value * 100 : value
        return "\(Int(normalized.rounded()))%"
    }

    public static func temperatureCelsius(_ value: Double?) -> String {
        guard let value, value >= 0 else {
            return "Unavailable"
        }

        return "\(Int(value.rounded()))°C"
    }

    public static func gigabytes(_ value: Double?) -> String {
        guard let value, value >= 0 else {
            return "Unavailable"
        }

        let amount = decimalFormatter.string(from: NSNumber(value: value)) ?? String(format: "%.2f", value)
        return "\(amount) GB"
    }

    public static func storageUsage(usage: Double?, utilization: Double?, capacity: Double?) -> String {
        let usableUsage = usage.flatMap { $0 >= 0 ? $0 : nil }
        let usableUtilization = utilization.flatMap { $0 >= 0 ? $0 : nil }
        let usableCapacity = capacity.flatMap { $0 >= 0 ? $0 : nil }

        if let usableCapacity, let usableUsage {
            if usableUsage <= 1 {
                let used = usableCapacity * usableUsage
                return "\(gigabytes(used)) / \(gigabytes(usableCapacity)) (\(percentage(usableUsage)))"
            }

            return "\(gigabytes(usableUsage)) / \(gigabytes(usableCapacity))"
        }

        if let usableCapacity, let usableUtilization {
            return "\(gigabytes(usableCapacity)) allocated (\(percentage(usableUtilization)) used)"
        }

        if let usableCapacity {
            return "\(gigabytes(usableCapacity)) allocated"
        }

        if let usableUtilization {
            return "\(percentage(usableUtilization)) used"
        }

        return "Unavailable"
    }

    public static func memoryUsage(usage: Double?, limit: Double?) -> String {
        let usableUsage = usage.flatMap { $0 >= 0 ? $0 : nil }
        let usableLimit = limit.flatMap { $0 >= 0 ? $0 : nil }

        if let usableUsage, let usableLimit, usableLimit > 0 {
            return "\(megabytesAsGigabytes(usableUsage)) / \(megabytesAsGigabytes(usableLimit))"
        }

        if let usableLimit {
            return megabytesAsGigabytes(usableLimit)
        }

        if let usableUsage {
            return megabytesAsGigabytes(usableUsage)
        }

        return "Unavailable"
    }

    public static func gpuMemoryUsage(usage: Double?, total: Double?) -> String {
        let usableUsage = usage.flatMap { $0 >= 0 ? $0 : nil }
        let usableTotal = total.flatMap { $0 > 0 ? $0 : nil }

        if let usableUsage, let usableTotal {
            let usageInMegabytes = usableUsage <= 1 ? usableTotal * usableUsage : usableUsage
            let percent = min(max(usageInMegabytes / usableTotal, 0), 1)
            return "\(megabytesAsGigabytes(usageInMegabytes)) / \(megabytesAsGigabytes(usableTotal)) (\(percentage(percent)))"
        }

        if let usableTotal {
            return "\(megabytesAsGigabytes(usableTotal)) total"
        }

        if let usableUsage {
            return "\(megabytesAsGigabytes(usableUsage)) used"
        }

        return "Unavailable"
    }

    public static func creditRunway(_ interval: TimeInterval?) -> String {
        guard let interval, interval.isFinite, interval > 0 else {
            return "Unavailable"
        }

        let minute: TimeInterval = 60
        let hour: TimeInterval = 60 * minute
        let day: TimeInterval = 24 * hour
        let month: TimeInterval = 30 * day

        if interval >= month {
            let months = Int(interval / month)
            let days = Int((interval.truncatingRemainder(dividingBy: month)) / day)
            return days > 0 ? "\(months) mo \(days) d" : "\(months) mo"
        }

        if interval >= day {
            let days = Int(interval / day)
            let hours = Int((interval.truncatingRemainder(dividingBy: day)) / hour)
            return hours > 0 ? "\(days) d \(hours) hr" : "\(days) d"
        }

        if interval >= hour {
            let hours = Int(interval / hour)
            let minutes = Int((interval.truncatingRemainder(dividingBy: hour)) / minute)
            return minutes > 0 ? "\(hours) hr \(minutes) min" : "\(hours) hr"
        }

        return "\(max(1, Int(interval / minute))) min"
    }

    public static func relativeDateTime(_ date: Date) -> String {
        dateFormatter.localizedString(for: date, relativeTo: Date())
    }

    public static func absoluteDateTime(_ date: Date?) -> String {
        guard let date else {
            return "Never"
        }

        return shortDateFormatter.string(from: date)
    }

    private static func megabytesAsGigabytes(_ value: Double) -> String {
        gigabytes(value / 1_024)
    }
}
