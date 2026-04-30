import Foundation

@MainActor
public final class AppState: ObservableObject {
    @Published public private(set) var balance: Double?
    @Published public private(set) var email: String?
    @Published public private(set) var instances: [VastInstance] = []
    @Published public private(set) var isRefreshing = false
    @Published public private(set) var lastUpdated: Date?
    @Published public private(set) var errorState: DashboardErrorState?
    @Published public private(set) var hasConfiguredAPIKey = false
    @Published public private(set) var apiKeyPreview = ""
    @Published public var refreshInterval: TimeInterval {
        didSet {
            let normalized = max(30, refreshInterval.rounded())
            if normalized != refreshInterval {
                refreshInterval = normalized
                return
            }

            userDefaults.set(normalized, forKey: Self.refreshIntervalDefaultsKey)
            restartAutoRefresh()
        }
    }

    private static let refreshIntervalDefaultsKey = "refreshIntervalSeconds"

    private let keychainStore: APIKeyStoring
    private let session: HTTPClient
    private let userDefaults: UserDefaults
    private let refreshCoordinator: RefreshCoordinator

    private var apiKey: String?
    private var menuOpenRefreshThreshold: TimeInterval = 15
    private var backoffUntil: Date?
    private var lastMenuOpenRefresh: Date?

    public var estimatedHourlySpend: Double? {
        let spend = instances.reduce(0) { partialResult, instance in
            partialResult + (instance.hourlyChargeEstimate ?? 0)
        }

        return spend > 0 ? spend : nil
    }

    public var estimatedCreditRunway: TimeInterval? {
        guard let balance, balance > 0, let estimatedHourlySpend else {
            return nil
        }

        return balance / estimatedHourlySpend * 3_600
    }

    public init(
        keychainStore: APIKeyStoring = KeychainStore(),
        session: HTTPClient = URLSession.shared,
        userDefaults: UserDefaults = .standard
    ) {
        self.keychainStore = keychainStore
        self.session = session
        self.userDefaults = userDefaults

        let configuredInterval = userDefaults.double(forKey: Self.refreshIntervalDefaultsKey)
        self.refreshInterval = configuredInterval >= 30 ? configuredInterval : 120

        self.refreshCoordinator = RefreshCoordinator()

        loadStoredAPIKey()
        restartAutoRefresh()

        if hasConfiguredAPIKey {
            Task {
                await refresh(force: false)
            }
        }
    }

    public func menuPresented() {
        guard hasConfiguredAPIKey else {
            return
        }

        let now = Date()
        if let lastMenuOpenRefresh, now.timeIntervalSince(lastMenuOpenRefresh) < menuOpenRefreshThreshold {
            return
        }

        lastMenuOpenRefresh = now

        Task {
            await refresh(force: false)
        }
    }

    public func refresh(force: Bool) async {
        guard let apiKey else {
            errorState = DashboardErrorState(message: "Add a Vast.ai API key in Settings to load your account.", severity: .info)
            return
        }

        if !force, let backoffUntil, backoffUntil > Date() {
            errorState = DashboardErrorState(
                message: "Rate limited by Vast.ai. Automatic refresh is paused until \(DashboardFormatting.relativeDateTime(backoffUntil)).",
                severity: .warning
            )
            return
        }

        isRefreshing = true
        defer { isRefreshing = false }

        do {
            let client = VastAPIClient(apiKey: apiKey, session: session)
            async let user = client.fetchUser()
            async let fetchedInstances = client.fetchAllInstances()

            let userResult = try await user
            let instanceResult = try await fetchedInstances

            balance = userResult.displayBalance
            email = userResult.email
            instances = instanceResult
            lastUpdated = Date()
            errorState = nil
            backoffUntil = nil
        } catch let error as VastAPIError {
            handle(error: error)
        } catch {
            handle(error: .networkFailure(description: error.localizedDescription))
        }
    }

    public func saveAPIKey(_ candidate: String) async {
        let trimmed = candidate.trimmingCharacters(in: .whitespacesAndNewlines)

        do {
            if trimmed.isEmpty {
                try keychainStore.deleteAPIKey()
                apiKey = nil
                apiKeyPreview = ""
                hasConfiguredAPIKey = false
                balance = nil
                email = nil
                instances = []
                errorState = DashboardErrorState(message: "API key removed.", severity: .info)
                return
            }

            try keychainStore.saveAPIKey(trimmed)
            apiKey = trimmed
            apiKeyPreview = Self.maskedAPIKey(trimmed)
            hasConfiguredAPIKey = true
            errorState = DashboardErrorState(message: "API key saved. Refreshing…", severity: .info)
            await refresh(force: true)
        } catch {
            errorState = DashboardErrorState(message: "Failed to save API key: \(error.localizedDescription)", severity: .critical)
        }
    }

    public func testConnection(using candidate: String) async throws -> VastUser {
        let trimmed = candidate.trimmingCharacters(in: .whitespacesAndNewlines)
        let client = VastAPIClient(apiKey: trimmed, session: session)
        return try await client.fetchUser()
    }

    public func removeAPIKey() async {
        await saveAPIKey("")
    }

    public func currentAPIKeyForEditing() -> String {
        apiKey ?? ""
    }

    private func restartAutoRefresh() {
        refreshCoordinator.start(every: refreshInterval) { [weak self] in
            guard let self else {
                return
            }

            await self.refresh(force: false)
        }
    }

    private func loadStoredAPIKey() {
        do {
            let stored = try keychainStore.loadAPIKey()
            apiKey = stored
            hasConfiguredAPIKey = (stored?.isEmpty == false)
            apiKeyPreview = stored.map(Self.maskedAPIKey) ?? ""
            if !hasConfiguredAPIKey {
                errorState = DashboardErrorState(message: "Add a Vast.ai API key in Settings to get started.", severity: .info)
            }
        } catch {
            hasConfiguredAPIKey = false
            apiKeyPreview = ""
            errorState = DashboardErrorState(message: "Unable to read the stored API key: \(error.localizedDescription)", severity: .critical)
        }
    }

    private func handle(error: VastAPIError) {
        switch error {
        case .unauthorized:
            errorState = DashboardErrorState(message: "Vast.ai rejected the API key. Update it in Settings.", severity: .critical)
        case let .rateLimited(retryAfter):
            let retryDate = Date().addingTimeInterval(retryAfter ?? refreshInterval)
            backoffUntil = retryDate
            errorState = DashboardErrorState(
                message: "Vast.ai rate limited requests. Showing the last successful snapshot until \(DashboardFormatting.relativeDateTime(retryDate)).",
                severity: .warning
            )
        case .offline:
            errorState = DashboardErrorState(message: "Offline. Showing the last successful snapshot.", severity: .warning)
        case .decodingFailure:
            errorState = DashboardErrorState(message: "Vast.ai returned data in an unexpected format. Showing the last successful snapshot.", severity: .warning)
        case let .serverError(statusCode):
            errorState = DashboardErrorState(message: "Vast.ai returned an HTTP \(statusCode) error. Showing the last successful snapshot.", severity: .warning)
        case let .networkFailure(description):
            errorState = DashboardErrorState(message: "Network error: \(description). Showing the last successful snapshot.", severity: .warning)
        case .missingAPIKey:
            errorState = DashboardErrorState(message: "Add a Vast.ai API key in Settings to load your account.", severity: .info)
        case .invalidResponse:
            errorState = DashboardErrorState(message: "Vast.ai returned an invalid response. Showing the last successful snapshot.", severity: .warning)
        }
    }

    private static func maskedAPIKey(_ apiKey: String) -> String {
        guard apiKey.count > 8 else {
            return String(repeating: "•", count: apiKey.count)
        }

        let prefix = apiKey.prefix(4)
        let suffix = apiKey.suffix(4)
        return "\(prefix)••••••\(suffix)"
    }
}
