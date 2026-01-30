//
//  Config.swift
//  RizzGPT
//
//  Secure configuration management for API keys and credentials
//

import Foundation
import Combine

enum Config {
    // MARK: - Groq API Configuration

    static var groqAPIKey: String {
        // Priority 1: Check environment variable (for local development)
        if let envKey = ProcessInfo.processInfo.environment["GROQ_API_KEY"], !envKey.isEmpty {
            return envKey
        }

        // Priority 2: Check Info.plist (set via build configuration)
        if let plistKey = Bundle.main.object(forInfoDictionaryKey: "GROQ_API_KEY") as? String, !plistKey.isEmpty {
            return plistKey
        }

        // Priority 3: Fallback to empty (will trigger mock mode)
        return ""
    }

    // MARK: - Supabase Configuration

    static var supabaseURL: String {
        if let envURL = ProcessInfo.processInfo.environment["SUPABASE_URL"], !envURL.isEmpty {
            return envURL
        }

        if let plistURL = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_URL") as? String, !plistURL.isEmpty {
            return plistURL
        }

        // Set SUPABASE_URL via environment or Info.plist; do not commit production URLs here
        return ""
    }

    static var supabaseAnonKey: String {
        if let envKey = ProcessInfo.processInfo.environment["SUPABASE_ANON_KEY"], !envKey.isEmpty {
            return envKey
        }

        if let plistKey = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_ANON_KEY") as? String, !plistKey.isEmpty {
            return plistKey
        }

        // Set SUPABASE_ANON_KEY via environment or Info.plist; do not commit production keys here
        return ""
    }

    // MARK: - RevenueCat Configuration

    static var revenueCatAPIKey: String {
        if let envKey = ProcessInfo.processInfo.environment["REVENUECAT_API_KEY"], !envKey.isEmpty {
            return envKey
        }

        if let plistKey = Bundle.main.object(forInfoDictionaryKey: "REVENUECAT_API_KEY") as? String, !plistKey.isEmpty {
            return plistKey
        }

        // Fallback or placeholder
        return ""
    }

    // MARK: - Feature Flags

    static var isDebugMode: Bool {
        #if DEBUG
        return true
        #else
        return false
        #endif
    }

    static var enableVerboseLogging: Bool {
        #if DEBUG
        return true
        #else
        return false
        #endif
    }
}

// MARK: - Debug Logging Helper

func debugLog(_ message: String, file: String = #file, line: Int = #line) {
    if Config.enableVerboseLogging {
        let fileName = (file as NSString).lastPathComponent
        print("[\(fileName):\(line)] \(message)")
    }
}
