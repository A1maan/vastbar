import Foundation
import Testing
@testable import VastBarKit

struct KeychainStoreTests {
    @Test
    func savesNewAPIKeyWhenMissing() throws {
        let client = MockKeychainClient(copyMatchingStatus: errSecItemNotFound, addStatus: errSecSuccess)
        let store = KeychainStore(client: client)

        try store.saveAPIKey("vast-123")

        #expect(client.addWasCalled)
        #expect(client.updatedData == Data("vast-123".utf8))
    }

    @Test
    func updatesExistingAPIKey() throws {
        let client = MockKeychainClient(copyMatchingStatus: errSecSuccess, updateStatus: errSecSuccess)
        let store = KeychainStore(client: client)

        try store.saveAPIKey("vast-456")

        #expect(client.updateWasCalled)
        #expect(client.updatedData == Data("vast-456".utf8))
    }

    @Test
    func loadsExistingAPIKey() throws {
        let client = MockKeychainClient(
            copyMatchingStatus: errSecSuccess,
            copyMatchingResult: NSData(data: Data("vast-abc".utf8))
        )
        let store = KeychainStore(client: client)

        let value = try store.loadAPIKey()

        #expect(value == "vast-abc")
    }

    @Test
    func deletesAPIKeyEvenIfMissing() throws {
        let client = MockKeychainClient(deleteStatus: errSecItemNotFound)
        let store = KeychainStore(client: client)

        try store.deleteAPIKey()

        #expect(client.deleteWasCalled)
    }
}

private final class MockKeychainClient: KeychainClient, @unchecked Sendable {
    let copyMatchingStatus: OSStatus
    let addStatus: OSStatus
    let updateStatus: OSStatus
    let deleteStatus: OSStatus
    let copyMatchingResult: CFTypeRef?

    var addWasCalled = false
    var updateWasCalled = false
    var deleteWasCalled = false
    var updatedData: Data?

    init(
        copyMatchingStatus: OSStatus = errSecItemNotFound,
        addStatus: OSStatus = errSecSuccess,
        updateStatus: OSStatus = errSecSuccess,
        deleteStatus: OSStatus = errSecSuccess,
        copyMatchingResult: CFTypeRef? = nil
    ) {
        self.copyMatchingStatus = copyMatchingStatus
        self.addStatus = addStatus
        self.updateStatus = updateStatus
        self.deleteStatus = deleteStatus
        self.copyMatchingResult = copyMatchingResult
    }

    func add(_ attributes: CFDictionary, _ result: UnsafeMutablePointer<CFTypeRef?>?) -> OSStatus {
        addWasCalled = true
        updatedData = (attributes as NSDictionary)[kSecValueData] as? Data
        return addStatus
    }

    func copyMatching(_ query: CFDictionary, _ result: UnsafeMutablePointer<CFTypeRef?>?) -> OSStatus {
        if let result, let copyMatchingResult {
            result.pointee = copyMatchingResult
        }
        return copyMatchingStatus
    }

    func update(_ query: CFDictionary, _ attributesToUpdate: CFDictionary) -> OSStatus {
        updateWasCalled = true
        updatedData = (attributesToUpdate as NSDictionary)[kSecValueData] as? Data
        return updateStatus
    }

    func delete(_ query: CFDictionary) -> OSStatus {
        deleteWasCalled = true
        return deleteStatus
    }
}
