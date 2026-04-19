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

    public static func relativeDateTime(_ date: Date) -> String {
        dateFormatter.localizedString(for: date, relativeTo: Date())
    }

    public static func absoluteDateTime(_ date: Date?) -> String {
        guard let date else {
            return "Never"
        }

        return shortDateFormatter.string(from: date)
    }
}
