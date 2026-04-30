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
    public let cpuUtil: Double?
    public let memLimit: Double?
    public let memUsage: Double?
    public let vmemUsage: Double?
    public let gpuTotalRAM: Double?
    public let gpuRAM: Double?
    public let gpuUtil: Double?
    public let gpuTemp: Double?
    public let diskName: String?
    public let diskSpace: Double?
    public let diskUtil: Double?
    public let diskUsage: Double?
    public let storageCost: Double?
    public let storageTotalCost: Double?
    public let currentBilling: VastInstanceBilling?
    public let timeRemaining: String?
    public let timeRemainingIsBid: String?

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
        case cpuUtil = "cpu_util"
        case memLimit = "mem_limit"
        case memUsage = "mem_usage"
        case vmemUsage = "vmem_usage"
        case gpuTotalRAM = "gpu_totalram"
        case gpuRAM = "gpu_ram"
        case gpuUtil = "gpu_util"
        case gpuTemp = "gpu_temp"
        case diskName = "disk_name"
        case diskSpace = "disk_space"
        case diskUtil = "disk_util"
        case diskUsage = "disk_usage"
        case storageCost = "storage_cost"
        case storageTotalCost = "storage_total_cost"
        case currentBilling = "instance"
        case timeRemaining = "time_remaining"
        case timeRemainingIsBid = "time_remaining_isbid"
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
        creditBalance: Double?,
        cpuUtil: Double? = nil,
        memLimit: Double? = nil,
        memUsage: Double? = nil,
        vmemUsage: Double? = nil,
        gpuTotalRAM: Double? = nil,
        gpuRAM: Double? = nil,
        gpuUtil: Double? = nil,
        gpuTemp: Double? = nil,
        diskName: String? = nil,
        diskSpace: Double? = nil,
        diskUtil: Double? = nil,
        diskUsage: Double? = nil,
        storageCost: Double? = nil,
        storageTotalCost: Double? = nil,
        currentBilling: VastInstanceBilling? = nil,
        timeRemaining: String? = nil,
        timeRemainingIsBid: String? = nil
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
        self.cpuUtil = cpuUtil
        self.memLimit = memLimit
        self.memUsage = memUsage
        self.vmemUsage = vmemUsage
        self.gpuTotalRAM = gpuTotalRAM
        self.gpuRAM = gpuRAM
        self.gpuUtil = gpuUtil
        self.gpuTemp = gpuTemp
        self.diskName = diskName
        self.diskSpace = diskSpace
        self.diskUtil = diskUtil
        self.diskUsage = diskUsage
        self.storageCost = storageCost
        self.storageTotalCost = storageTotalCost
        self.currentBilling = currentBilling
        self.timeRemaining = timeRemaining
        self.timeRemainingIsBid = timeRemainingIsBid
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
        cpuUtil = try container.decodeIfPresent(Double.self, forKey: .cpuUtil)
        memLimit = try container.decodeIfPresent(Double.self, forKey: .memLimit)
        memUsage = try container.decodeIfPresent(Double.self, forKey: .memUsage)
        vmemUsage = try container.decodeIfPresent(Double.self, forKey: .vmemUsage)
        gpuTotalRAM = try container.decodeIfPresent(Double.self, forKey: .gpuTotalRAM)
        gpuRAM = try container.decodeIfPresent(Double.self, forKey: .gpuRAM)
        gpuUtil = try container.decodeIfPresent(Double.self, forKey: .gpuUtil)
        gpuTemp = try container.decodeIfPresent(Double.self, forKey: .gpuTemp)
        diskName = try container.decodeIfPresent(String.self, forKey: .diskName)
        diskSpace = try container.decodeIfPresent(Double.self, forKey: .diskSpace)
        diskUtil = try container.decodeIfPresent(Double.self, forKey: .diskUtil)
        diskUsage = try container.decodeIfPresent(Double.self, forKey: .diskUsage)
        storageCost = try container.decodeIfPresent(Double.self, forKey: .storageCost)
        storageTotalCost = try container.decodeIfPresent(Double.self, forKey: .storageTotalCost)
        currentBilling = try container.decodeIfPresent(VastInstanceBilling.self, forKey: .currentBilling)
        timeRemaining = try container.decodeIfPresent(String.self, forKey: .timeRemaining)
        timeRemainingIsBid = try container.decodeIfPresent(String.self, forKey: .timeRemainingIsBid)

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
        try container.encodeIfPresent(cpuUtil, forKey: .cpuUtil)
        try container.encodeIfPresent(memLimit, forKey: .memLimit)
        try container.encodeIfPresent(memUsage, forKey: .memUsage)
        try container.encodeIfPresent(vmemUsage, forKey: .vmemUsage)
        try container.encodeIfPresent(gpuTotalRAM, forKey: .gpuTotalRAM)
        try container.encodeIfPresent(gpuRAM, forKey: .gpuRAM)
        try container.encodeIfPresent(gpuUtil, forKey: .gpuUtil)
        try container.encodeIfPresent(gpuTemp, forKey: .gpuTemp)
        try container.encodeIfPresent(diskName, forKey: .diskName)
        try container.encodeIfPresent(diskSpace, forKey: .diskSpace)
        try container.encodeIfPresent(diskUtil, forKey: .diskUtil)
        try container.encodeIfPresent(diskUsage, forKey: .diskUsage)
        try container.encodeIfPresent(storageCost, forKey: .storageCost)
        try container.encodeIfPresent(storageTotalCost, forKey: .storageTotalCost)
        try container.encodeIfPresent(currentBilling, forKey: .currentBilling)
        try container.encodeIfPresent(timeRemaining, forKey: .timeRemaining)
        try container.encodeIfPresent(timeRemainingIsBid, forKey: .timeRemainingIsBid)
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

    public var creditRunwayText: String? {
        normalizedNonEmpty(timeRemaining) ?? normalizedNonEmpty(timeRemainingIsBid)
    }

    public var hourlyChargeEstimate: Double? {
        if let discountedTotalPerHour = currentBilling?.discountedTotalPerHour, discountedTotalPerHour >= 0 {
            return discountedTotalPerHour
        }

        if let totalHour = currentBilling?.totalHour, totalHour >= 0 {
            return totalHour
        }

        if actualStatus.lowercased() == "running", let dphTotal, dphTotal >= 0 {
            return dphTotal
        }

        if let storageTotalCost, storageTotalCost >= 0 {
            return storageTotalCost
        }

        return nil
    }

    public var gpuCount: Int {
        max(numGpus ?? 1, 1)
    }

    public var gpuMemoryPerGPUInMegabytes: Double? {
        guard let memory = gpuRAM ?? gpuTotalRAM, memory >= 0 else {
            return nil
        }

        return memory
    }

    public var totalGPUMemoryInMegabytes: Double? {
        guard let memory = gpuMemoryPerGPUInMegabytes else {
            return nil
        }

        return memory * Double(gpuCount)
    }

    private func normalizedNonEmpty(_ value: String?) -> String? {
        guard let value = value?.trimmingCharacters(in: .whitespacesAndNewlines), !value.isEmpty else {
            return nil
        }

        return value
    }
}

public struct VastInstanceBilling: Codable, Equatable, Sendable {
    public let gpuCostPerHour: Double?
    public let diskHour: Double?
    public let totalHour: Double?
    public let discountTotalHour: Double?
    public let discountedTotalPerHour: Double?

    enum CodingKeys: String, CodingKey {
        case gpuCostPerHour
        case diskHour
        case totalHour
        case discountTotalHour
        case discountedTotalPerHour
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
