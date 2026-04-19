import Foundation
import Security

public protocol APIKeyStoring: Sendable {
    func saveAPIKey(_ apiKey: String) throws
    func loadAPIKey() throws -> String?
    func deleteAPIKey() throws
}

public protocol KeychainClient: Sendable {
    func add(_ attributes: CFDictionary, _ result: UnsafeMutablePointer<CFTypeRef?>?) -> OSStatus
    func copyMatching(_ query: CFDictionary, _ result: UnsafeMutablePointer<CFTypeRef?>?) -> OSStatus
    func update(_ query: CFDictionary, _ attributesToUpdate: CFDictionary) -> OSStatus
    func delete(_ query: CFDictionary) -> OSStatus
}

public struct SecurityKeychainClient: KeychainClient {
    public init() {}

    public func add(_ attributes: CFDictionary, _ result: UnsafeMutablePointer<CFTypeRef?>?) -> OSStatus {
        SecItemAdd(attributes, result)
    }

    public func copyMatching(_ query: CFDictionary, _ result: UnsafeMutablePointer<CFTypeRef?>?) -> OSStatus {
        SecItemCopyMatching(query, result)
    }

    public func update(_ query: CFDictionary, _ attributesToUpdate: CFDictionary) -> OSStatus {
        SecItemUpdate(query, attributesToUpdate)
    }

    public func delete(_ query: CFDictionary) -> OSStatus {
        SecItemDelete(query)
    }
}

public enum KeychainStoreError: Error, Equatable {
    case unexpectedStatus(OSStatus)
    case invalidData
}

public final class KeychainStore: APIKeyStoring {
    private let service: String
    private let account: String
    private let client: KeychainClient

    public init(
        service: String = "ai.codex.VastBar",
        account: String = "vast-api-key",
        client: KeychainClient = SecurityKeychainClient()
    ) {
        self.service = service
        self.account = account
        self.client = client
    }

    public func saveAPIKey(_ apiKey: String) throws {
        let encodedValue = Data(apiKey.utf8)
        let query = baseQuery()
        let attributes = [kSecValueData as String: encodedValue] as CFDictionary

        let existingStatus = client.copyMatching(query, nil)
        switch existingStatus {
        case errSecSuccess:
            let updateStatus = client.update(query, attributes)
            guard updateStatus == errSecSuccess else {
                throw KeychainStoreError.unexpectedStatus(updateStatus)
            }
        case errSecItemNotFound:
            var addQuery = baseQueryDictionary()
            addQuery[kSecValueData as String] = encodedValue
            let addStatus = client.add(addQuery as CFDictionary, nil)
            guard addStatus == errSecSuccess else {
                throw KeychainStoreError.unexpectedStatus(addStatus)
            }
        default:
            throw KeychainStoreError.unexpectedStatus(existingStatus)
        }
    }

    public func loadAPIKey() throws -> String? {
        var query = baseQueryDictionary()
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne

        var result: CFTypeRef?
        let status = client.copyMatching(query as CFDictionary, &result)
        switch status {
        case errSecSuccess:
            guard let data = result as? Data, let apiKey = String(data: data, encoding: .utf8) else {
                throw KeychainStoreError.invalidData
            }

            return apiKey
        case errSecItemNotFound:
            return nil
        default:
            throw KeychainStoreError.unexpectedStatus(status)
        }
    }

    public func deleteAPIKey() throws {
        let status = client.delete(baseQuery())
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw KeychainStoreError.unexpectedStatus(status)
        }
    }

    private func baseQuery() -> CFDictionary {
        baseQueryDictionary() as CFDictionary
    }

    private func baseQueryDictionary() -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
    }
}
