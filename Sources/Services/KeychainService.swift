// KeychainService.swift
// SituationMonitor — secure API key storage
//
// All user-provided API keys are stored in the iOS/tvOS Keychain.
// Nothing sensitive ever goes to UserDefaults or is embedded in source.

import Foundation
import Security

// MARK: - Keychain Keys

enum KeychainKey: String, CaseIterable {
    case groqAPIKey    = "com.situationmonitor.groq"
    case finnhubAPIKey = "com.situationmonitor.finnhub"
    case fredAPIKey    = "com.situationmonitor.fred"
    case aisStreamKey  = "com.situationmonitor.aisstream"
    case nasaFirmsKey  = "com.situationmonitor.nasafirms"
    case openSkyUser   = "com.situationmonitor.openskyuser"
    case openSkyPass   = "com.situationmonitor.openskypass"

    var displayName: String {
        switch self {
        case .groqAPIKey:    return "Groq API Key"
        case .finnhubAPIKey: return "Finnhub API Key"
        case .fredAPIKey:    return "FRED API Key"
        case .aisStreamKey:  return "AISStream API Key"
        case .nasaFirmsKey:  return "NASA FIRMS API Key"
        case .openSkyUser:   return "OpenSky Username"
        case .openSkyPass:   return "OpenSky Password"
        }
    }

    var description: String {
        switch self {
        case .groqAPIKey:    return "AI summaries — free at console.groq.com"
        case .finnhubAPIKey: return "Stock indices — free at finnhub.io"
        case .fredAPIKey:    return "Economic data — free at fred.stlouisfed.org"
        case .aisStreamKey:  return "Live vessel tracking — free at aisstream.io"
        case .nasaFirmsKey:  return "Satellite fire detection — free at firms.modaps.eosdis.nasa.gov"
        case .openSkyUser:   return "OpenSky Network — free at opensky-network.org"
        case .openSkyPass:   return "OpenSky Network password"
        }
    }

    var isPassword: Bool {
        self == .openSkyPass || self == .groqAPIKey ||
        self == .finnhubAPIKey || self == .fredAPIKey ||
        self == .aisStreamKey || self == .nasaFirmsKey
    }
}

// MARK: - Keychain Service

enum KeychainService {

    @discardableResult
    static func save(key: KeychainKey, value: String) -> Bool {
        let data = Data(value.utf8)
        let query: [CFString: Any] = [
            kSecClass:       kSecClassGenericPassword,
            kSecAttrAccount: key.rawValue,
            kSecValueData:   data,
        ]
        // Delete existing entry first
        SecItemDelete(query as CFDictionary)
        let status = SecItemAdd(query as CFDictionary, nil)
        return status == errSecSuccess
    }

    static func load(key: KeychainKey) -> String? {
        let query: [CFString: Any] = [
            kSecClass:       kSecClassGenericPassword,
            kSecAttrAccount: key.rawValue,
            kSecReturnData:  true,
            kSecMatchLimit:  kSecMatchLimitOne,
        ]
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess,
              let data = result as? Data
        else { return nil }
        return String(data: data, encoding: .utf8)
    }

    @discardableResult
    static func delete(key: KeychainKey) -> Bool {
        let query: [CFString: Any] = [
            kSecClass:       kSecClassGenericPassword,
            kSecAttrAccount: key.rawValue,
        ]
        return SecItemDelete(query as CFDictionary) == errSecSuccess
    }

    /// Save if non-empty; delete if empty (called from Settings save action)
    static func saveOrDelete(key: KeychainKey, value: String) {
        if value.trimmingCharacters(in: .whitespaces).isEmpty {
            delete(key: key)
        } else {
            save(key: key, value: value)
        }
    }
}
