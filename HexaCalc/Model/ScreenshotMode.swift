//
//  ScreenshotMode.swift
//  HexaCalc
//
//  Created by Anthony Hopkins on 2026-11-28.
//  Copyright © 2026 Anthony Hopkins. All rights reserved.
//

#if DEBUG

import UIKit

// Debug only support for the App Store screenshot UI tests (HexaCalcUITests/ScreenshotTests).
// Passing -ScreenshotMode YES makes the app start from a known state, set entirely by launch
// arguments, so every capture comes out the same on every run and every device:
//
//   -ScreenshotColour <0-9>        theme colour index (see ColourNumberConverter), default 3 (green)
//   -ScreenshotTextColour YES|NO   colour the calculator output text, default NO
//   -ScreenshotHistoryButton <0-2> 0 = icon, 1 = text label, 2 = hidden, default 0
//   -ScreenshotTab <0-3>           default tab setting: 0 = hex, 1 = binary, 2 = decimal, 3 = off (default)
//   -ScreenshotHistory <name>      seed the Hexadecimal history with a fixed list (see seededHistory)
//
// A "-Key value" launch argument lands in UserDefaults' argument domain, which is why the
// values below are read through UserDefaults. The whole file is compiled out of release builds.
enum ScreenshotMode {

    static var isActive: Bool {
        UserDefaults.standard.bool(forKey: "ScreenshotMode")
    }

    // Transient alerts (Copied to Clipboard) normally dismiss themselves after 1.5 seconds,
    // which races the screenshot. In screenshot mode they stay up until the app is relaunched.
    static var keepsTransientAlerts: Bool {
        isActive
    }

    // Call first thing in application(_:didFinishLaunchingWithOptions:), before anything reads
    // the saved preferences
    static func prepareLaunch() {
        guard isActive else { return }
        let defaults = UserDefaults.standard

        let colourIndex = integer("ScreenshotColour", default: 3)
        let colour = ColourNumberConverter.getColourFromIndex(index: colourIndex)
        let historyButtonIndex = integer("ScreenshotHistoryButton", default: 0)
        // 3 = "Off" (open on the first tab), the app's own default
        let tabIndex = integer("ScreenshotTab", default: 3)

        let preferences = UserPreferences(
            colour: colour,
            colourNum: Int64(colourIndex),
            hexTabState: true,
            binTabState: true,
            decTabState: true,
            // Octal is off by default, as in a fresh install
            octTabState: false,
            setCalculatorTextColour: defaults.bool(forKey: "ScreenshotTextColour"),
            copyActionIndex: 0,
            pasteActionIndex: 1,
            historyButtonViewIndex: Int32(historyButtonIndex),
            defaultTabIndex: Int32(tabIndex),
            historyEnabled: true,
            telemetryEnabled: false,
            liquidGlassButtons: false
        )
        DataPersistence.savePreferences(userPreferences: preferences)

        // Skip the one-off upgrade migrations in AppDelegate, which would otherwise reset the
        // colour and history button on the first launch after the preferences file appears
        let appVersion = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
        defaults.set(appVersion, forKey: "CurrentVersionNumber")
        defaults.set(true, forKey: "UpdatedIconSetupComplete")
    }

    // Seeded calculation history, newest first. Every entry is real arithmetic: each result
    // is the left operand of the entry above it, as if the chain had been typed in.
    static func seededHistory(for tab: TelemetryTab) -> [CalculationData]? {
        guard isActive, tab == .Hexadecimal,
              let name = UserDefaults.standard.string(forKey: "ScreenshotHistory") else { return nil }

        let sharedTail: [CalculationData] = [
            entry("B77D", .AND, "FE65", "B665"),
            entry("B56D", .OR, "123D", "B77D"),
            entry("697B", .XOR, "DC16", "B56D"),
            entry("6A35", .Subtract, "BA", "697B"),
            entry("5A332E85F1", .Divide, "D96A0C", "6A35"),
            entry("5A9B7", .Multiply, "FED97", "5A332E85F1")
        ]

        switch name {
        case "phone":
            return [
                entry("34C0", .Multiply, "D9", "2CB6C0"),
                entry("D3", .LeftShift, "6", "34C0"),
                entry("B665", .Modulus, "FE", "D3")
            ] + sharedTail
        case "pad":
            return [
                entry("2DC0", .Multiply, "D9", "26C7C0"),
                entry("B7", .LeftShift, "6", "2DC0"),
                entry("B665", .Divide, "FE", "B7")
            ] + sharedTail
        default:
            return nil
        }
    }

    // Launch argument values arrive as strings ("-ScreenshotColour 1" stores "1"), so
    // `object(forKey:) as? Int` is always nil; integer(forKey:) parses them
    private static func integer(_ key: String, default defaultValue: Int) -> Int {
        guard UserDefaults.standard.object(forKey: key) != nil else { return defaultValue }
        return UserDefaults.standard.integer(forKey: key)
    }

    private static func entry(_ left: String, _ operation: Operation, _ right: String, _ result: String) -> CalculationData {
        CalculationData(leftValue: left, rightValue: right, operation: operation, result: result, isUnaryOperation: false)
    }
}

#endif
