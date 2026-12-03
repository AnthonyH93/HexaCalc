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
        // The iPad set is landscape, apart from its first image (see the calculator tests).
        // Must match each device's and scenario's "orientation" in screenshots.json.
        XCUIDevice.shared.orientation = isPad ? .landscapeLeft : .portrait
    }

    // MARK: - Calculators

    // The first iPad image shows these three side by side on portrait iPads, so they're portrait
    // on every device ("orientation": "portrait" in screenshots.json)

    func testHexadecimal() {
        XCUIDevice.shared.orientation = .portrait
        launch()
        type(mainValue)
        capture("hexadecimal")
    }

    func testBinary() {
        XCUIDevice.shared.orientation = .portrait
        launch()
        type(mainValue)
        show(.binary)
        capture("binary")
    }

    func testDecimal() {
        XCUIDevice.shared.orientation = .portrait
        launch()
        type(mainValue)
        show(.decimal)
        capture("decimal")
    }

    // The second iPad image ("Built to natively support all iPad usage patterns") shows the
    // Hexadecimal calculator on a landscape iPad
    func testHexadecimalLandscape() throws {
        try XCTSkipUnless(isPad, "Only the iPad set has a landscape calculator")
        launch()
        type(mainValue)
        capture("hexadecimal-landscape")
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

    // MARK: - iPad multitasking (iPadOS 26 windowed apps, next to Safari)

    func testMultitaskingSlideOver() throws {
        try XCTSkipUnless(isPad, "Multitasking is iPad only")
        showOverSafari()
        arrangeWindow("Enter Slide Over")
        capture("multitasking-slide-over")
    }

    func testMultitaskingSideBySide() throws {
        try XCTSkipUnless(isPad, "Multitasking is iPad only")
        showOverSafari()
        // "Left and Right" puts the window it's chosen from on the left: tile from HexaCalc first
        // (Safari only gets window controls once it no longer fills the screen), then from Safari,
        // so Safari ends up on the left as in the live set
        arrangeWindow("Left and Right")
        arrangeWindow("Left and Right", of: Self.safariID)
        capture("multitasking-side-by-side")
    }

    private static let hexaCalcID = "com.example.HexaCalc"
    private static let safariID = "com.apple.mobilesafari"
    private let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
    private let safari = XCUIApplication(bundleIdentifier: ScreenshotTests.safariID)

    // Leaves Safari full screen with a page loaded and HexaCalc on top of it as a smaller window.
    // HexaCalc is shrunk before Safari opens: an app launched full screen replaces the full
    // screen window behind it, so shrinking afterwards would show the Home Screen, not Safari.
    private func showOverSafari() {
        // Safari first: opened after HexaCalc, it shows a "◀ HexaCalc" back link in the status
        // bar. A stable page: apple.com changes daily and shows a region banner outside the US.
        // (Typing into Safari's address bar is unreliable: it has several "Address" fields and
        // which one has focus varies.)
        safari.launch()
        XCUIDevice.shared.system.open(URL(string: "https://en.wikipedia.org/wiki/Hexadecimal")!)
        XCTAssertTrue(safari.webViews.firstMatch.waitForExistence(timeout: 15))
        // An earlier run may have left Safari tiled; it should fill the screen behind HexaCalc
        if windowControls(Self.safariID).waitForExistence(timeout: 2) {
            arrangeWindow("Fill", of: Self.safariID)
        }

        launch()
        type("5A9B7")
        // Drag the bottom right resize handle in, so the window no longer fills the screen
        let handle = app.coordinate(withNormalizedOffset: CGVector(dx: 0.995, dy: 0.995))
        handle.press(forDuration: 0.5, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.55, dy: 0.8)))
        XCTAssertTrue(windowControls().waitForExistence(timeout: 5))

        // HexaCalc launching full screen sometimes sends Safari away, leaving the Home Screen
        // behind the smaller window. Bring Safari back (full screen), then HexaCalc on top of it.
        safari.activate()
        XCTAssertTrue(safari.webViews.firstMatch.waitForExistence(timeout: 10))
        Thread.sleep(forTimeInterval: 3)  // let the page finish rendering
        app.activate()
        XCTAssertTrue(windowControls().waitForExistence(timeout: 5))

        // Put HexaCalc back to full screen afterwards: iPadOS remembers window arrangements,
        // and every other scenario expects a full screen window
        addTeardownBlock { [self] in
            app.activate()
            if windowControls().waitForExistence(timeout: 3) {
                arrangeWindow("Fill")
            }
            safari.terminate()
        }
    }

    // A window's controls ("•••") only exist while it doesn't fill the screen
    private func windowControls(_ bundleID: String = ScreenshotTests.hexaCalcID) -> XCUIElement {
        springboard.buttons["window-controls:\(bundleID)"]
    }

    // Opens a window's controls and picks an item from the menu behind the green (Zoom) button
    private func arrangeWindow(_ item: String, of bundleID: String = ScreenshotTests.hexaCalcID) {
        windowControls(bundleID).tap()
        let zoom = springboard.buttons["Zoom-button"]
        XCTAssertTrue(zoom.waitForExistence(timeout: 5))
        zoom.press(forDuration: 1.2)
        let menuItem = springboard.buttons[item]
        XCTAssertTrue(menuItem.waitForExistence(timeout: 5), "No '\(item)' in the window menu")
        menuItem.tap()
        Thread.sleep(forTimeInterval: 1.5)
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
            "-ScreenshotHistoryButton", String(historyButton.rawValue)
        ]
        if let history {
            app.launchArguments += ["-ScreenshotHistory", history]
        }
        // Adds the word size and review prompt overrides (UITestHelper.resetLaunchArguments)
        UITestHelper.launch(app)
        XCTAssertTrue(app.staticTexts["Hexadecimal Output Label"].waitForExistence(timeout: 10))

        // A full screen window has no window controls. If they're showing, an earlier run left
        // the window smaller (iPadOS remembers arrangements), so fill the screen again first.
        if isPad && windowControls().exists {
            arrangeWindow("Fill")
        }
    }

    // Types a value on the Hexadecimal calculator, one button per character, and checks the display
    // shows exactly that. Taps made just after launch are occasionally dropped (one run captured
    // 2,967 instead of 371,607: the "5" and "A" never landed), so a mismatch clears and retypes.
    private func type(_ value: String) {
        let display = app.staticTexts["Hexadecimal Output Label"]
        for _ in 1...3 {
            for character in value {
                app.buttons[String(character)].tap()
            }
            if display.label == value {
                return
            }
            app.buttons["AC"].tap()
        }
        XCTFail("Display shows '\(display.label)' after typing '\(value)' three times")
    }

    private func show(_ tab: Tab) {
        app.tabBars["Tab Bar"].buttons[tab.rawValue].tap()
    }

    private func capture(_ name: String) {
        // Let transitions and animations finish, and give iOS time to fade out the home indicator
        // (it hides itself after a moment without touches; at 1 s it was in some runs and not others)
        Thread.sleep(forTimeInterval: 3.0)
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
