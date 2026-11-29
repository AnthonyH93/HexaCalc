//
//  CalculationHistoryUITests.swift
//  HexaCalcUITests
//
//  Created by Anthony Hopkins on 2026-04-30.
//  Copyright © 2026 Anthony Hopkins. All rights reserved.
//

import XCTest
import UIKit

class CalculationHistoryUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    override func tearDownWithError() throws {
        let app = XCUIApplication()
        guard app.tabBars["Tab Bar"].waitForExistence(timeout: 2) else { return }

        app.tabBars["Tab Bar"].buttons["Settings"].tap()

        // Re-enable history if a test left it disabled
        let historySw = app.switches["Calculation History"]
        if historySw.exists, (historySw.value as? String) == "0" {
            historySw.tap()
        }

        // Restore History Button View to Icon Image if a test changed it
        let historyButtonViewCell = app.tables.staticTexts["History Button View"]
        if historyButtonViewCell.waitForExistence(timeout: 2) {
            historyButtonViewCell.tap()
            app.tables.staticTexts["Icon Image"].tap()
            // If already on Icon Image the selection screen won't auto-pop — go back manually
            if app.navigationBars["History Button View"].waitForExistence(timeout: 1) {
                app.navigationBars["History Button View"].buttons["Settings"].tap()
            }
        }
    }

    func testCalculationHistoryButton() throws {
        let app = XCUIApplication()
        UITestHelper.launch(app)

        // App may start on a non-Hex tab due to persisted UserDefaults from prior runs
        app.tabBars["Tab Bar"].buttons["Hexadecimal"].tap()

        // History button should be visible by default (icon mode)
        let historyButton = app.buttons["History Button"]
        XCTAssert(historyButton.exists)
        XCTAssert(historyButton.isHittable)

        historyButton.tap()

        // Calculation History view should appear
        XCTAssert(app.staticTexts["Calculation History"].waitForExistence(timeout: 2))
    }

    func testCalculationHistoryPopulatedAfterOperations() throws {
        let app = XCUIApplication()
        UITestHelper.launch(app)

        // App may start on a non-Hex tab due to persisted UserDefaults from prior runs
        app.tabBars["Tab Bar"].buttons["Hexadecimal"].tap()

        // Perform a calculation so history is non-empty
        app.buttons["A"].tap()
        UITestHelper.add(app: app)
        app.buttons["B"].tap()
        UITestHelper.equals(app: app)

        XCTAssert(UITestHelper.assertResult(app: app, expected: "15", calculator: 0))

        // Perform a second calculation
        UITestHelper.multiply(app: app)
        app.buttons["2"].tap()
        UITestHelper.equals(app: app)

        XCTAssert(UITestHelper.assertResult(app: app, expected: "2A", calculator: 0))

        // Open history view
        app.buttons["History Button"].tap()

        XCTAssert(app.staticTexts["Calculation History"].waitForExistence(timeout: 2))

        // At least one history cell should be present
        let cells = app.tables.cells
        XCTAssert(cells.count > 0)
    }

    func testCalculationHistoryCopyToClipboard() throws {
        let app = XCUIApplication()
        UITestHelper.launch(app)

        let tabBar = app.tabBars["Tab Bar"]

        // Ensure history is enabled — UserDefaults may persist disabled state from prior runs
        tabBar.buttons["Settings"].tap()
        let historySw = app.switches["Calculation History"]
        if (historySw.value as? String) == "0" { historySw.tap() }

        tabBar.buttons["Hexadecimal"].tap()

        // Perform a calculation to ensure history is non-empty
        app.buttons["A"].tap()
        UITestHelper.add(app: app)
        app.buttons["B"].tap()
        UITestHelper.equals(app: app)

        app.buttons["History Button"].tap()
        XCTAssert(app.staticTexts["Calculation History"].waitForExistence(timeout: 2))

        // Tapping a cell copies the result and shows a confirmation alert
        // Scope to the first (frontmost) table — the presented history sheet
        let historyTable = app.tables.firstMatch
        XCTAssert(historyTable.waitForExistence(timeout: 3))
        let firstCell = historyTable.cells.firstMatch
        XCTAssert(firstCell.waitForExistence(timeout: 3))
        firstCell.tap()

        XCTAssert(app.alerts["Copied to clipboard"].waitForExistence(timeout: 4))
        // Alert auto-dismisses after 1.5 seconds — no button to tap
    }

    func testHistoryEnabledToggleHidesButton() throws {
        let app = XCUIApplication()
        UITestHelper.launch(app)
        let tabBar = app.tabBars["Tab Bar"]

        // Ensure history starts enabled
        tabBar.buttons["Settings"].tap()
        let historySw = app.switches["Calculation History"]
        if (historySw.value as? String) == "0" { historySw.tap() }

        // History button is visible on the Hexadecimal tab
        tabBar.buttons["Hexadecimal"].tap()
        let historyButton = app.buttons["History Button"]
        XCTAssert(historyButton.waitForExistence(timeout: 2))
        XCTAssert(historyButton.isHittable)

        // Disable history — button should disappear
        tabBar.buttons["Settings"].tap()
        app.switches["Calculation History"].tap()
        XCTAssertEqual(app.switches["Calculation History"].value as? String, "0")

        tabBar.buttons["Hexadecimal"].tap()
        XCTAssertFalse(app.buttons["History Button"].exists)

        // Re-enable history — button should reappear
        tabBar.buttons["Settings"].tap()
        app.switches["Calculation History"].tap()
        XCTAssertEqual(app.switches["Calculation History"].value as? String, "1")

        tabBar.buttons["Hexadecimal"].tap()
        XCTAssert(app.buttons["History Button"].waitForExistence(timeout: 2))
        XCTAssert(app.buttons["History Button"].isHittable)
    }

    func testDisablingHistoryClearsAndStopsRecording() throws {
        let app = XCUIApplication()
        UITestHelper.launch(app)
        let tabBar = app.tabBars["Tab Bar"]

        // Ensure history starts enabled
        tabBar.buttons["Settings"].tap()
        let historySw = app.switches["Calculation History"]
        if (historySw.value as? String) == "0" { historySw.tap() }

        // Perform a calculation to populate history
        tabBar.buttons["Hexadecimal"].tap()
        app.buttons["A"].tap()
        UITestHelper.add(app: app)
        app.buttons["B"].tap()
        UITestHelper.equals(app: app)

        app.buttons["History Button"].tap()
        XCTAssert(app.staticTexts["Calculation History"].waitForExistence(timeout: 2))
        XCTAssert(app.tables.cells.count > 0)
        app.buttons["close"].tap()

        // Disable history — clears existing history
        tabBar.buttons["Settings"].tap()
        app.switches["Calculation History"].tap()
        XCTAssertEqual(app.switches["Calculation History"].value as? String, "0")

        // Perform more calculations while history is off
        tabBar.buttons["Hexadecimal"].tap()
        app.buttons["1"].tap()
        UITestHelper.add(app: app)
        app.buttons["2"].tap()
        UITestHelper.equals(app: app)

        // Re-enable history
        tabBar.buttons["Settings"].tap()
        app.switches["Calculation History"].tap()
        XCTAssertEqual(app.switches["Calculation History"].value as? String, "1")

        // History should be empty — cleared on disable, nothing recorded while off
        tabBar.buttons["Hexadecimal"].tap()
        app.buttons["History Button"].tap()
        XCTAssert(app.staticTexts["Calculation History"].waitForExistence(timeout: 2))
        XCTAssertEqual(app.tables.cells.count, 0)
    }

    func testHistoryButtonViewOnlyShowsTwoOptions() throws {
        let app = XCUIApplication()
        UITestHelper.launch(app)

        app.tabBars["Tab Bar"].buttons["Settings"].tap()

        // Ensure history is enabled so the row is interactive
        let historySw = app.switches["Calculation History"]
        if (historySw.value as? String) == "0" { historySw.tap() }

        app.tables.staticTexts["History Button View"].tap()

        // Only Icon Image and Text Label should be present — Off was removed
        XCTAssert(app.tables.staticTexts["Icon Image"].waitForExistence(timeout: 2))
        XCTAssert(app.tables.staticTexts["Text Label"].exists)
        XCTAssertFalse(app.tables.staticTexts["Off"].exists)

        // Navigate back without making a change
        app.navigationBars.buttons["Settings"].tap()
    }

    func testHistoryButtonViewTextLabel() throws {
        let app = XCUIApplication()
        UITestHelper.launch(app)
        let tabBar = app.tabBars["Tab Bar"]

        // Ensure history is enabled
        tabBar.buttons["Settings"].tap()
        let historySw = app.switches["Calculation History"]
        if (historySw.value as? String) == "0" { historySw.tap() }

        // Switch button view to Text Label
        app.tables.staticTexts["History Button View"].tap()
        app.tables.staticTexts["Text Label"].tap()

        // Confirm summary updated on Settings screen
        XCTAssert(app.staticTexts["Text Label"].waitForExistence(timeout: 2))

        // History button should still be visible and tappable on the Hexadecimal tab
        tabBar.buttons["Hexadecimal"].tap()
        let historyButton = app.buttons["History Button"]
        XCTAssert(historyButton.waitForExistence(timeout: 2))
        XCTAssert(historyButton.isHittable)

        historyButton.tap()
        XCTAssert(app.staticTexts["Calculation History"].waitForExistence(timeout: 2))
        app.buttons["close"].tap()
    }

    // MARK: Equation content

    private func enableHistoryAndOpenTab(_ app: XCUIApplication, tab: String) {
        let tabBar = app.tabBars["Tab Bar"]
        tabBar.buttons["Settings"].tap()
        let historySw = app.switches["Calculation History"]
        if (historySw.value as? String) == "0" { historySw.tap() }
        tabBar.buttons[tab].tap()
        UITestHelper.clear(app: app)
    }

    private func openHistory(_ app: XCUIApplication) {
        app.buttons["History Button"].tap()
        // A tap that lands while a tab switch is still animating can be dropped, so try
        // once more before failing
        if !app.staticTexts["Calculation History"].waitForExistence(timeout: 2) {
            app.buttons["History Button"].tap()
            XCTAssert(app.staticTexts["Calculation History"].waitForExistence(timeout: 3))
        }
    }

    private func assertHistoryContains(_ app: XCUIApplication, _ equation: String) {
        XCTAssert(app.tables.staticTexts[equation].waitForExistence(timeout: 2),
                  "Expected calculation history to contain \"\(equation)\"")
    }

    func testHexadecimalHistoryUsesPreviousResultAsLeftOperand() throws {
        let app = XCUIApplication()
        UITestHelper.launch(app)
        enableHistoryAndOpenTab(app, tab: "Hexadecimal")

        // A × B = 6E
        app.buttons["A"].tap()
        UITestHelper.multiply(app: app)
        app.buttons["B"].tap()
        UITestHelper.equals(app: app)
        XCTAssert(UITestHelper.assertResult(app: app, expected: "6E", calculator: 0))

        // Continue from that result: 6E - B = 63
        UITestHelper.subtract(app: app)
        app.buttons["B"].tap()
        UITestHelper.equals(app: app)
        XCTAssert(UITestHelper.assertResult(app: app, expected: "63", calculator: 0))

        openHistory(app)
        assertHistoryContains(app, "A × B = 6E")
        assertHistoryContains(app, "6E - B = 63")
        app.buttons["close"].tap()
    }

    func testHexadecimalHistoryRecordsEachStackedOperation() throws {
        let app = XCUIApplication()
        UITestHelper.launch(app)
        enableHistoryAndOpenTab(app, tab: "Hexadecimal")

        // A + B × C = 8E, evaluated as A + (B × C)
        app.buttons["A"].tap()
        UITestHelper.add(app: app)
        app.buttons["B"].tap()
        UITestHelper.multiply(app: app)
        app.buttons["C"].tap()
        UITestHelper.equals(app: app)
        XCTAssert(UITestHelper.assertResult(app: app, expected: "8E", calculator: 0))

        openHistory(app)
        assertHistoryContains(app, "B × C = 84")
        assertHistoryContains(app, "A + 84 = 8E")
        app.buttons["close"].tap()
    }

    func testBinaryHistoryOperandOrderAndChaining() throws {
        let app = XCUIApplication()
        UITestHelper.launch(app)
        enableHistoryAndOpenTab(app, tab: "Binary")

        // 1010 - 11 = 111
        app.buttons["1"].tap()
        app.buttons["0"].tap()
        app.buttons["1"].tap()
        app.buttons["0"].tap()
        UITestHelper.subtract(app: app)
        app.buttons["1"].tap()
        app.buttons["1"].tap()
        UITestHelper.equals(app: app)
        XCTAssert(UITestHelper.assertResult(app: app, expected: "111", calculator: 1))

        // Continue from that result: 111 × 10 = 1110
        UITestHelper.multiply(app: app)
        app.buttons["1"].tap()
        app.buttons["0"].tap()
        UITestHelper.equals(app: app)
        XCTAssert(UITestHelper.assertResult(app: app, expected: "1110", calculator: 1))

        openHistory(app)
        assertHistoryContains(app, "1010 - 11 = 111")
        assertHistoryContains(app, "111 × 10 = 1110")
        app.buttons["close"].tap()
    }

    func testDecimalHistoryChainedFromPreviousResult() throws {
        let app = XCUIApplication()
        UITestHelper.launch(app)
        enableHistoryAndOpenTab(app, tab: "Decimal")

        // 10 + 5 = 15
        app.buttons["1"].tap()
        app.buttons["0"].tap()
        UITestHelper.add(app: app)
        app.buttons["5"].tap()
        UITestHelper.equals(app: app)
        XCTAssert(UITestHelper.assertResult(app: app, expected: "15", calculator: 2))

        // Continue from that result: 15 × 2 = 30
        UITestHelper.multiply(app: app)
        app.buttons["2"].tap()
        UITestHelper.equals(app: app)
        XCTAssert(UITestHelper.assertResult(app: app, expected: "30", calculator: 2))

        openHistory(app)
        assertHistoryContains(app, "10 + 5 = 15")
        assertHistoryContains(app, "15 × 2 = 30")
        app.buttons["close"].tap()
    }

    func testBinaryNotHistoryUsesDisplayedValueAsOperand() throws {
        let app = XCUIApplication()
        UITestHelper.launch(app)
        enableHistoryAndOpenTab(app, tab: "Binary")

        // 110 - 11 = 11, leaving the result on screen with nothing typed
        app.buttons["1"].tap()
        app.buttons["1"].tap()
        app.buttons["0"].tap()
        UITestHelper.subtract(app: app)
        app.buttons["1"].tap()
        app.buttons["1"].tap()
        UITestHelper.equals(app: app)
        XCTAssert(UITestHelper.assertResult(app: app, expected: "11", calculator: 1))

        // NOT applies to the displayed result, so the entry must name it, not 0
        app.buttons[UITestHelper.ones].tap()

        openHistory(app)
        let complimentOfThree = String(repeating: "1", count: 62) + "00"
        assertHistoryContains(app, "! 11 = \(complimentOfThree)")
        app.buttons["close"].tap()
    }

    func testDecimalSquareRootHistoryUsesItsOwnOperand() throws {
        let app = XCUIApplication()
        UITestHelper.launch(app)
        enableHistoryAndOpenTab(app, tab: "Decimal")

        // Square root of a freshly typed number, with no pending left operand
        app.buttons["9"].tap()
        UITestHelper.second(app: app)
        app.buttons[UITestHelper.sqrt].tap()
        XCTAssert(UITestHelper.assertResult(app: app, expected: "3", calculator: 2))

        openHistory(app)
        assertHistoryContains(app, "√ 9 = 3")
        app.buttons["close"].tap()
    }

    // MARK: Saved history

    // Launches with history saving on (UITestHelper pins it off for every other test)
    // and clears anything saved by an earlier run
    private func launchWithSavedHistory(_ app: XCUIApplication) {
        app.launchArguments += ["-PersistCalculationHistory", "YES"]
        UITestHelper.launch(app)
        app.tabBars["Tab Bar"].buttons["Settings"].tap()
        let historySw = app.switches["Calculation History"]
        if (historySw.value as? String) == "0" { historySw.tap() }
        clearAllHistory(app)
    }

    private func clearAllHistory(_ app: XCUIApplication) {
        app.tabBars["Tab Bar"].buttons["Settings"].tap()
        let clearHistoryRow = app.tables.staticTexts["Clear All History"]
        XCTAssert(clearHistoryRow.waitForExistence(timeout: 3))
        clearHistoryRow.tap()
        // Wait for the confirmation alert to dismiss itself
        XCTAssert(app.alerts["All History Cleared"].waitForNonExistence(timeout: 4))
    }

    func testHistoryIsKeptAfterRelaunch() throws {
        let app = XCUIApplication()
        launchWithSavedHistory(app)
        app.tabBars["Tab Bar"].buttons["Hexadecimal"].tap()
        UITestHelper.clear(app: app)

        app.buttons["A"].tap()
        UITestHelper.add(app: app)
        app.buttons["B"].tap()
        UITestHelper.equals(app: app)
        XCTAssert(UITestHelper.assertResult(app: app, expected: "15", calculator: 0))

        app.terminate()
        UITestHelper.launch(app)
        app.tabBars["Tab Bar"].buttons["Hexadecimal"].tap()

        openHistory(app)
        assertHistoryContains(app, "A + B = 15")
        XCTAssert(app.tables.staticTexts["Today"].exists, "Expected entries grouped under a \"Today\" header")
        app.buttons["close"].tap()

        // Clear All History deletes the saved copy too
        clearAllHistory(app)
        app.terminate()
        UITestHelper.launch(app)
        app.tabBars["Tab Bar"].buttons["Hexadecimal"].tap()
        openHistory(app)
        XCTAssertEqual(app.tables.cells.count, 0)
    }

    func testClearSessionHistoryKeepsEarlierLaunches() throws {
        let app = XCUIApplication()
        launchWithSavedHistory(app)
        let tabBar = app.tabBars["Tab Bar"]

        // Previous launch: A + B = 15
        tabBar.buttons["Hexadecimal"].tap()
        UITestHelper.clear(app: app)
        app.buttons["A"].tap()
        UITestHelper.add(app: app)
        app.buttons["B"].tap()
        UITestHelper.equals(app: app)
        XCTAssert(UITestHelper.assertResult(app: app, expected: "15", calculator: 0))

        // This launch: 1 + 1 = 2
        app.terminate()
        UITestHelper.launch(app)
        tabBar.buttons["Hexadecimal"].tap()
        UITestHelper.clear(app: app)
        app.buttons["1"].tap()
        UITestHelper.add(app: app)
        app.buttons["1"].tap()
        UITestHelper.equals(app: app)
        XCTAssert(UITestHelper.assertResult(app: app, expected: "2", calculator: 0))

        tabBar.buttons["Settings"].tap()
        let clearSessionRow = app.tables.staticTexts["Clear Session History"]
        XCTAssert(clearSessionRow.waitForExistence(timeout: 3))
        clearSessionRow.tap()
        XCTAssert(app.alerts["Session History Cleared"].waitForNonExistence(timeout: 4))

        tabBar.buttons["Hexadecimal"].tap()
        openHistory(app)
        assertHistoryContains(app, "A + B = 15")
        XCTAssertFalse(app.tables.staticTexts["1 + 1 = 2"].exists)
        app.buttons["close"].tap()

        // The removal was saved, so a relaunch still only has the earlier entry
        app.terminate()
        UITestHelper.launch(app)
        tabBar.buttons["Hexadecimal"].tap()
        openHistory(app)
        assertHistoryContains(app, "A + B = 15")
        XCTAssertFalse(app.tables.staticTexts["1 + 1 = 2"].exists)
        app.buttons["close"].tap()
        clearAllHistory(app)
    }

    func testTurningOffSavedHistoryDeletesSavedEntries() throws {
        let app = XCUIApplication()
        launchWithSavedHistory(app)
        app.tabBars["Tab Bar"].buttons["Decimal"].tap()
        UITestHelper.clear(app: app)

        app.buttons["2"].tap()
        UITestHelper.add(app: app)
        app.buttons["3"].tap()
        UITestHelper.equals(app: app)
        XCTAssert(UITestHelper.assertResult(app: app, expected: "5", calculator: 2))

        // Turning saving off deletes what's on disk but keeps this launch's history
        app.tabBars["Tab Bar"].buttons["Settings"].tap()
        let persistSw = app.switches["Save History Between Launches"]
        XCTAssert(persistSw.waitForExistence(timeout: 2))
        XCTAssertEqual(persistSw.value as? String, "1")
        persistSw.tap()
        XCTAssertEqual(persistSw.value as? String, "0")

        app.tabBars["Tab Bar"].buttons["Decimal"].tap()
        openHistory(app)
        assertHistoryContains(app, "2 + 3 = 5")
        app.buttons["close"].tap()

        // The launch argument turns saving back on for the relaunch, but nothing was kept
        app.terminate()
        UITestHelper.launch(app)
        app.tabBars["Tab Bar"].buttons["Decimal"].tap()
        openHistory(app)
        XCTAssertEqual(app.tables.cells.count, 0)
    }
}
