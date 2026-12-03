//
//  HistoryPersistence.swift
//  HexaCalc
//
//  Created by Anthony Hopkins on 2026-11-28.
//  Copyright © 2026 Anthony Hopkins. All rights reserved.
//

import Foundation
import os.log

// Saves each calculator's calculation history as JSON in the Documents directory
// (history_hex.json, history_binary.json, history_decimal.json, history_octal.json). There's no entry cap:
// entries are tiny, and Settings > Clear History is the escape valve.
//
// Writes and deletes run in order on a serial background queue so saving after every
// calculation never blocks the UI; loads wait for any queued writes to finish first.
struct HistoryPersistence {

    static let allIdentifiers = ["hex", "binary", "decimal", "octal"]

    private static let queue = DispatchQueue(label: "HexaCalc.HistoryPersistence", qos: .utility)

    private static func fileURL(identifier: String) -> URL {
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return documents.appendingPathComponent("history_\(identifier).json")
    }

    static func save(_ history: [CalculationData], identifier: String) {
        let url = fileURL(identifier: identifier)
        queue.async {
            do {
                let data = try JSONEncoder().encode(history)
                try data.write(to: url, options: .atomic)
            } catch {
                os_log("Failed to save calculation history: %{public}@", log: OSLog.default, type: .error, error.localizedDescription)
            }
        }
    }

    static func load(identifier: String) -> [CalculationData] {
        let url = fileURL(identifier: identifier)
        return queue.sync {
            guard let data = try? Data(contentsOf: url) else { return [] }
            do {
                return try JSONDecoder().decode([CalculationData].self, from: data)
            } catch {
                os_log("Failed to load calculation history: %{public}@", log: OSLog.default, type: .error, error.localizedDescription)
                return []
            }
        }
    }

    static func clear(identifier: String) {
        let url = fileURL(identifier: identifier)
        queue.async {
            try? FileManager.default.removeItem(at: url)
        }
    }

    static func clearAll() {
        allIdentifiers.forEach(clear(identifier:))
    }
}
