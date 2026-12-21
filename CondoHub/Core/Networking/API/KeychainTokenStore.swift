//
//  KeychainTokenStore.swift
//  CondoHub
//

import Foundation
import Security

final class KeychainTokenStore: TokenStoreProtocol {
    private let service: String
    private let sessionAccount = "auth.session"
    private let pinAccount = "auth.pin"
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init(service: String = Bundle.main.bundleIdentifier ?? "com.condohub.ios") {
        self.service = service
    }

    func loadSession() -> PersistedAuthSession? {
        guard let data = read(account: sessionAccount) else { return nil }
        return try? decoder.decode(PersistedAuthSession.self, from: data)
    }

    func saveSession(_ session: PersistedAuthSession) {
        guard let data = try? encoder.encode(session) else { return }
        write(data, account: sessionAccount)
    }

    func clearSession() {
        delete(account: sessionAccount)
    }

    func loadPIN() -> String? {
        guard let data = read(account: pinAccount) else { return nil }
        return String(data: data, encoding: .utf8)
    }

    func savePIN(_ pin: String) {
        guard let data = pin.data(using: .utf8) else { return }
        write(data, account: pinAccount)
    }

    func clearPIN() {
        delete(account: pinAccount)
    }

    private func baseQuery(account: String) -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
    }

    private func read(account: String) -> Data? {
        var query = baseQuery(account: account)
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess else { return nil }
        return result as? Data
    }

    private func write(_ data: Data, account: String) {
        let query = baseQuery(account: account)
        let attributes: [String: Any] = [
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        ]

        let status = SecItemUpdate(query as CFDictionary, attributes as CFDictionary)
        if status == errSecItemNotFound {
            var addQuery = query
            addQuery[kSecValueData as String] = data
            addQuery[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
            SecItemAdd(addQuery as CFDictionary, nil)
        }
    }

    private func delete(account: String) {
        let query = baseQuery(account: account)
        SecItemDelete(query as CFDictionary)
    }
}
