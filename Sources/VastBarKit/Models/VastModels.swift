import Foundation

public struct VastUser: Codable, Equatable, Sendable {
    public let id: Int
    public let email: String
    /// Spendable credit balance in USD (the "credit" field from the API).
    /// The separate "balance" field appears to always be 0; "credit" is what
    /// the Vast.ai CLI and web console display as the account balance.
    public let credit: Double?
    public let balance: Double?

    /// The value to show as the account balance in the UI.
    public var displayBalance: Double? { credit ?? balance }
}

public struct VastInstancesPage: Codable, Equatable, Sendable {
    public let success: Bool?
    public let instancesFound: Int
    public let totalInstances: Int?
    public let nextToken: String?
    public let instances: [VastInstance]

    enum CodingKeys: String, CodingKey {
        case success
        case instancesFound = "instances_found"
        case totalInstances = "total_instances"
        case nextToken = "next_token"
        case instances
    }
}

public struct VastInstance: Codable, Equatable, Identifiable, Sendable {
    public let id: Int
    public let label: String?
    public let actualStatus: String
    public let gpuName: String?
    public let numGpus: Int?
    public let dphTotal: Double?
    public let sshHost: String?
    public let sshPort: Int?
    public let publicIpaddr: String?
    public let jupyterToken: String?
    public let startDate: Date?
    public let imageUUID: String?
    public let creditBalance: Double?

    enum CodingKeys: String, CodingKey {
        case id
        case label
        case actualStatus = "actual_status"
        case gpuName = "gpu_name"
        case numGpus = "num_gpus"
        case dphTotal = "dph_total"
        case sshHost = "ssh_host"
        case sshPort = "ssh_port"
        case publicIpaddr = "public_ipaddr"
        case jupyterToken = "jupyter_token"
        case startDate = "start_date"
        case imageUUID = "image_uuid"
        case creditBalance = "credit_balance"
    }

    public init(
        id: Int,
        label: String?,
        actualStatus: String,
        gpuName: String?,
        numGpus: Int?,
        dphTotal: Double?,
        sshHost: String?,
        sshPort: Int?,
        publicIpaddr: String?,
        jupyterToken: String?,
        startDate: Date?,
        imageUUID: String?,
        creditBalance: Double?
    ) {
        self.id = id
        self.label = label
        self.actualStatus = actualStatus
        self.gpuName = gpuName
        self.numGpus = numGpus
        self.dphTotal = dphTotal
        self.sshHost = sshHost
        self.sshPort = sshPort
        self.publicIpaddr = publicIpaddr
        self.jupyterToken = jupyterToken
        self.startDate = startDate
        self.imageUUID = imageUUID
        self.creditBalance = creditBalance
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(Int.self, forKey: .id)
        label = try container.decodeIfPresent(String.self, forKey: .label)
        actualStatus = try container.decode(String.self, forKey: .actualStatus)
        gpuName = try container.decodeIfPresent(String.self, forKey: .gpuName)
        numGpus = try container.decodeIfPresent(Int.self, forKey: .numGpus)
        dphTotal = try container.decodeIfPresent(Double.self, forKey: .dphTotal)
        sshHost = try container.decodeIfPresent(String.self, forKey: .sshHost)
        sshPort = try container.decodeIfPresent(Int.self, forKey: .sshPort)
        publicIpaddr = try container.decodeIfPresent(String.self, forKey: .publicIpaddr)
        jupyterToken = try container.decodeIfPresent(String.self, forKey: .jupyterToken)
        imageUUID = try container.decodeIfPresent(String.self, forKey: .imageUUID)
        creditBalance = try container.decodeIfPresent(Double.self, forKey: .creditBalance)

        if let timestamp = try container.decodeIfPresent(Double.self, forKey: .startDate) {
            startDate = Date(timeIntervalSince1970: timestamp)
        } else {
            startDate = nil
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encodeIfPresent(label, forKey: .label)
        try container.encode(actualStatus, forKey: .actualStatus)
        try container.encodeIfPresent(gpuName, forKey: .gpuName)
        try container.encodeIfPresent(numGpus, forKey: .numGpus)
        try container.encodeIfPresent(dphTotal, forKey: .dphTotal)
        try container.encodeIfPresent(sshHost, forKey: .sshHost)
        try container.encodeIfPresent(sshPort, forKey: .sshPort)
        try container.encodeIfPresent(publicIpaddr, forKey: .publicIpaddr)
        try container.encodeIfPresent(jupyterToken, forKey: .jupyterToken)
        try container.encodeIfPresent(imageUUID, forKey: .imageUUID)
        try container.encodeIfPresent(creditBalance, forKey: .creditBalance)
        try container.encodeIfPresent(startDate?.timeIntervalSince1970, forKey: .startDate)
    }

    public var displayName: String {
        if let label, !label.isEmpty {
            return label
        }

        return "Instance \(id)"
    }

    public var sshCommand: String? {
        guard let sshHost, let sshPort else {
            return nil
        }

        return "ssh -p \(sshPort) root@\(sshHost)"
    }
}

public struct DashboardErrorState: Equatable, Sendable {
    public enum Severity: Equatable, Sendable {
        case info
        case warning
        case critical
    }

    public let message: String
    public let severity: Severity

    public init(message: String, severity: Severity) {
        self.message = message
        self.severity = severity
    }
}
