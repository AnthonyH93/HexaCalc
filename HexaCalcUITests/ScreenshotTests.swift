//
//  ScreenshotTests.swift
//  HexaCalcUITests
//
//  Created by Anthony Hopkins on 2026-11-28.
//  Copyright © 2026 Anthony Hopkins. All rights reserved.
//

import XCTest

// App Store screenshot scenarios, one test per screen. Each test launches the app in screenshot
// mode (see HexaCalc/Model/ScreenshotMode.swift), so the starting state comes from launch
// arguments rather than from whatever an earlier run left behind, then makes a few on-screen
// taps and captures the simulator screen as an attachment named after the scenario.
//
// These run from the capture script (screenshots.json), which overrides the status bar,
// reinstalls the app and exports the attachments. They are skipped in normal test runs
// unless SCREENSHOTS=1 is set, so they never slow down the regular UI test suite.
final class ScreenshotTests: XCTestCase {

    private var app: XCUIApplication!

    private var isPad: Bool {
        UIDevice.current.userInterfaceIdiom == .pad
    }

    // Theme colour indexes, matching ColourNumberConverter
    private enum Colour: Int {
        case red = 0, orange, yellow, green, blue, teal, indigo, purple, pink, brown
    }

    private enum HistoryButton: Int {
        case icon = 0, label, hidden
    }

    private enum Tab: String {
        case hexadecimal = "Hexadecimal", binary = "Binary", decimal = "Decimal", settings = "Settings"
    }

    // The iPad set was shot with slightly different values from the iPhone set
    private var mainValue: String { isPad ? "5A9B7" : "5AB97" }

    override func setUpWithError() throws {
        try XCTSkipUnless(ProcessInfo.processInfo.environment["SCREENSHOTS"] == "1",
                          "Screenshot scenarios only run from the capture script")
        continueAfterFailure = false
        app = XCUIApplication()
        // The iPad set is landscape
        XCUIDevice.shared.orientation = isPad ? .landscapeLeft : .portrait
    }

    // MARK: - Calculators

    func testHexadecimal() {
        launch()
        type(mainValue)
        capture("hexadecimal")
    }

    func testBinary() {
        launch()
        type(mainValue)
        show(.binary)
        capture("binary")
    }

    func testDecimal() {
        launch()
        type(mainValue)
        show(.decimal)
        capture("decimal")
    }

    // MARK: - Customization (the "Fully customizable" grid)

    func testCustomOrangeBinary() {
        launch(colour: .orange, textColour: true, historyButton: isPad ? .icon : .label)
        type("5A9B7")
        show(.binary)
        capture("custom-orange-binary")
    }

    func testCustomPurpleDecimal() {
        launch(colour: .purple, textColour: true)
        type("5A9B7")
        show(.decimal)
        capture("custom-purple-decimal")
    }

    func testCustomYellowHexadecimal() {
        launch(colour: .yellow, textColour: true, historyButton: isPad ? .label : .icon)
        type("5A9B7")
        capture("custom-yellow-hexadecimal")
    }

    func testCustomBrown() {
        // Decimal on iPhone, Hexadecimal on iPad
        launch(colour: .brown, textColour: true, historyButton: isPad ? .icon : .label)
        type("5A9B7")
        if !isPad {
            show(.decimal)
        }
        capture("custom-brown")
    }

    func testCustomTeal() {
        // Hexadecimal on iPhone, Decimal on iPad
        launch(colour: .teal, textColour: true, historyButton: isPad ? .label : .icon)
        if isPad {
            type("5A9B7")
            show(.decimal)
        } else {
            type("5AB97")
        }
        capture("custom-teal")
    }

    func testCustomBlueBinary() {
        launch(colour: .blue, textColour: true)
        type(mainValue)
        show(.binary)
        capture("custom-blue-binary")
    }

    // MARK: - History, clipboard, settings

    func testCalculationHistory() {
        launch(history: isPad ? "pad" : "phone")
        // The last result in the chain, so the calculator behind the sheet matches the history
        type(isPad ? "26C7C0" : "2CB6C0")
        app.buttons["History Button"].tap()
        XCTAssertTrue(app.staticTexts["5A9B7 × FED97 = 5A332E85F1"].waitForExistence(timeout: 5))
        capture("calculation-history")
    }

    func testPasteFromClipboard() {
        launch()
        type("5A9B7")
        app.staticTexts["Hexadecimal Output Label"].doubleTap()
        XCTAssertTrue(app.alerts["Paste from Clipboard"].waitForExistence(timeout: 5))
        capture("paste-from-clipboard")
    }

    func testCopiedToClipboard() {
        launch()
        type("5A9B7")
        app.staticTexts["Hexadecimal Output Label"].tap()
        // Screenshot mode keeps this alert up instead of dismissing it after 1.5 seconds
        XCTAssertTrue(app.alerts["Copied to Clipboard"].waitForExistence(timeout: 5))
        capture("copied-to-clipboard")
    }

    func testSettings() {
        launch()
        show(.settings)
        XCTAssertTrue(app.navigationBars["Settings"].waitForExistence(timeout: 5))
        capture("settings")
    }

    // MARK: - Helpers

    private func launch(colour: Colour = .green,
                        textColour: Bool = false,
                        historyButton: HistoryButton = .icon,
                        history: String? = nil) {
        app.launchArguments = [
            "-ScreenshotMode", "YES",
            "-ScreenshotColour", String(colour.rawValue),
            "-ScreenshotTextColour", textColour ? "YES" : "NO",
            "-ScreenshotHistoryButton", String(historyButton.rawValue),
            "-ScreenshotTab", "0",
            // Same overrides as UITestHelper.resetLaunchArguments
            "-WordSizeBits", "64",
            "-ReviewWorthyActionCount", "0"
        ]
        if let history {
            app.launchArguments += ["-ScreenshotHistory", history]
        }
        app.launch()
        XCTAssertTrue(app.staticTexts["Hexadecimal Output Label"].waitForExistence(timeout: 10))
    }

    // Types a value on the current calculator, one button per character
    private func type(_ value: String) {
        for character in value {
            app.buttons[String(character)].tap()
        }
    }

    private func show(_ tab: Tab) {
        app.tabBars["Tab Bar"].buttons[tab.rawValue].tap()
    }

    private func capture(_ name: String) {
        // Let tab transitions, alert presentation and sheet animations finish
        Thread.sleep(forTimeInterval: 1.0)
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
