//
//  SettingsHexaCalcUITests.swift
//  HexaCalcUITests
//
//  Created by Anthony Hopkins on 2022-12-15.
//  Copyright © 2022 Anthony Hopkins. All rights reserved.
//

import XCTest
import UIKit

class SettingsHexaCalcUITests: XCTestCase {

    override func setUpWithError() throws {
        // Navigate to the settings tab before running each test

        let app = XCUIApplication()
        UITestHelper.launch(app)

        let tabBar = app.tabBars["Tab Bar"]

        // Reset any tab switches left disabled by a previous failed run, then load the
        // Hexadecimal VC so that tab-enable/disable actions work correctly in all tests.
        tabBar.buttons["Settings"].tap()
        for name in ["Hexadecimal", "Binary", "Decimal"] {
            let sw = app.switches[name]
            if sw.exists, (sw.value as? String) == "0" {
                sw.tap()
            }
        }
        tabBar.buttons["Hexadecimal"].tap()
        tabBar.buttons["Settings"].tap()

        // In UI tests it is usually best to stop immediately when a failure occurs.
        continueAfterFailure = false
    }

    override func tearDownWithError() throws {
        // Re-enable any tabs left disabled by a failing test so disk state is clean for the next run.
        let app = XCUIApplication()
        app.tabBars["Tab Bar"].buttons["Settings"].tap()
        for name in ["Hexadecimal", "Binary", "Decimal"] {
            let sw = app.switches[name]
            if sw.exists, (sw.value as? String) == "0" { sw.tap() }
        }
        // Octal's default is off
        let octalSwitch = app.switches["Octal"]
        if octalSwitch.exists, (octalSwitch.value as? String) == "1" { octalSwitch.tap() }
    }

    func testTabDisabling() throws {
        let app = XCUIApplication()
        let tabBar = app.tabBars["Tab Bar"]

        // Reset any switches left off by a previous failed run
        for name in ["Hexadecimal", "Binary", "Decimal"] {
            let sw = app.switches[name]
            if sw.exists, (sw.value as? String) == "0" { sw.tap() }
        }

        // All tabs visible at start
        XCTAssert(tabBar.buttons["Hexadecimal"].exists)
        XCTAssert(tabBar.buttons["Binary"].exists)
        XCTAssert(tabBar.buttons["Decimal"].exists)
        XCTAssert(tabBar.buttons["Settings"].exists)

        app.switches["Hexadecimal"].tap()
        XCTAssertFalse(tabBar.buttons["Hexadecimal"].exists)
        XCTAssert(tabBar.buttons["Binary"].exists)
        XCTAssert(tabBar.buttons["Decimal"].exists)
        XCTAssert(tabBar.buttons["Settings"].exists)

        app.switches["Binary"].tap()
        XCTAssertFalse(tabBar.buttons["Hexadecimal"].exists)
        XCTAssertFalse(tabBar.buttons["Binary"].exists)
        XCTAssert(tabBar.buttons["Decimal"].exists)
        XCTAssert(tabBar.buttons["Settings"].exists)

        app.switches["Decimal"].tap()
        XCTAssertFalse(tabBar.buttons["Hexadecimal"].exists)
        XCTAssertFalse(tabBar.buttons["Binary"].exists)
        XCTAssertFalse(tabBar.buttons["Decimal"].exists)
        XCTAssert(tabBar.buttons["Settings"].exists)

        app.switches["Hexadecimal"].tap()
        XCTAssert(tabBar.buttons["Hexadecimal"].exists)
        XCTAssertFalse(tabBar.buttons["Binary"].exists)
        XCTAssertFalse(tabBar.buttons["Decimal"].exists)
        XCTAssert(tabBar.buttons["Settings"].exists)

        app.switches["Decimal"].tap()
        XCTAssert(tabBar.buttons["Hexadecimal"].exists)
        XCTAssertFalse(tabBar.buttons["Binary"].exists)
        XCTAssert(tabBar.buttons["Decimal"].exists)
        XCTAssert(tabBar.buttons["Settings"].exists)

        app.switches["Binary"].tap()
        XCTAssert(tabBar.buttons["Hexadecimal"].exists)
        XCTAssert(tabBar.buttons["Binary"].exists)
        XCTAssert(tabBar.buttons["Decimal"].exists)
        XCTAssert(tabBar.buttons["Settings"].exists)
    }

    func testOctalTabIsOffByDefaultAndToggles() throws {
        let app = XCUIApplication()
        let tabBar = app.tabBars["Tab Bar"]

        // Off unless turned on (tearDown in OctalHexaCalcUITests turns it back off)
        let octalSwitch = app.switches["Octal"]
        XCTAssert(octalSwitch.waitForExistence(timeout: 3))
        XCTAssertEqual(octalSwitch.value as? String, "0")
        XCTAssertFalse(tabBar.buttons["Octal"].exists)

        octalSwitch.tap()
        XCTAssert(tabBar.buttons["Octal"].waitForExistence(timeout: 2))
        tabBar.buttons["Octal"].tap()
        XCTAssert(app.staticTexts["Octal Output Label"].waitForExistence(timeout: 2))

        tabBar.buttons["Settings"].tap()
        octalSwitch.tap()
        XCTAssertFalse(tabBar.buttons["Octal"].exists)
    }

    func testThemeColourChange() throws {
        let app = XCUIApplication()

        // Navigate to Colour selection — tapping a row auto-pops back to Settings
        app.tables.staticTexts["Colour"].tap()

        // The selection list shows ["Red", "Orange", "Yellow", "Green", "Blue", "Teal", "Indigo", "Violet", "Pink", "Brown"]
        // Select "Red" — this saves the selection and automatically navigates back
        app.tables.staticTexts["Red"].tap()

        // Back on Settings — colour cell summary should now show "Red"
        XCTAssert(app.staticTexts["Red"].waitForExistence(timeout: 2))

        // Restore to Green (default) — same auto-pop pattern
        app.tables.staticTexts["Colour"].tap()
        app.tables.staticTexts["Green"].tap()

        XCTAssert(app.staticTexts["Green"].waitForExistence(timeout: 2))
    }

    func testDefaultTabSetting() throws {
        let app = XCUIApplication()

        // Navigate to Default Selected Tab selection — tapping a row auto-pops back
        app.tables.staticTexts["Override Default Selected Tab"].tap()

        // The selection list shows ["Hexadecimal", "Binary", "Decimal", "Octal", "Off"]
        // Select "Decimal" and auto-pop back to Settings
        app.tables.staticTexts["Decimal"].tap()

        // Navigate back into the selection to restore to Off
        app.tables.staticTexts["Override Default Selected Tab"].tap()
        app.tables.staticTexts["Off"].tap()

        // "Off" is unique to the summary — not a tab switch label
        XCTAssert(app.staticTexts["Off"].waitForExistence(timeout: 2))
    }

    func testCalculatorTextColourToggle() throws {
        let app = XCUIApplication()
        let tabBar = app.tabBars["Tab Bar"]
        let sw = app.switches["Set Calculator Text Colour"]

        // Ensure switch starts off
        if (sw.value as? String) == "1" { sw.tap() }
        XCTAssertEqual(sw.value as? String, "0")

        // Toggle on — navigate to each calculator and confirm output labels are still accessible
        sw.tap()
        XCTAssertEqual(sw.value as? String, "1")

        tabBar.buttons["Hexadecimal"].tap()
        XCTAssert(app.staticTexts["Hexadecimal Output Label"].exists)
        XCTAssert(UITestHelper.assertResult(app: app, expected: "0", calculator: 0))

        tabBar.buttons["Binary"].tap()
        XCTAssert(app.buttons["Binary Output Label"].exists)
        XCTAssert(UITestHelper.assertResult(app: app, expected: "0", calculator: 1))

        tabBar.buttons["Decimal"].tap()
        XCTAssert(app.buttons["Decimal Output Label"].exists)
        XCTAssert(UITestHelper.assertResult(app: app, expected: "0", calculator: 2))

        // Toggle off and verify labels are still accessible
        tabBar.buttons["Settings"].tap()
        sw.tap()
        XCTAssertEqual(sw.value as? String, "0")

        tabBar.buttons["Hexadecimal"].tap()
        XCTAssert(UITestHelper.assertResult(app: app, expected: "0", calculator: 0))
    }

    func testClearLocalHistory() throws {
        let app = XCUIApplication()
        let tabBar = app.tabBars["Tab Bar"]

        // Populate history with a calculation first
        tabBar.buttons["Hexadecimal"].tap()
        app.buttons["A"].tap()
        UITestHelper.add(app: app)
        app.buttons["B"].tap()
        UITestHelper.equals(app: app)

        // Confirm history is non-empty
        app.buttons["History Button"].tap()
        XCTAssert(app.staticTexts["Calculation History"].waitForExistence(timeout: 2))
        XCTAssert(app.tables.cells.count > 0)
        app.buttons["close"].tap()

        // Clear history from Settings
        tabBar.buttons["Settings"].tap()
        let clearHistoryRow = app.tables.staticTexts["Clear All History"]
        XCTAssert(clearHistoryRow.waitForExistence(timeout: 3))
        clearHistoryRow.tap()
        // The confirmation alert blocks taps until it dismisses itself
        XCTAssert(app.alerts["All History Cleared"].waitForNonExistence(timeout: 4))

        // Navigate to Hexadecimal and confirm history is now empty
        tabBar.buttons["Hexadecimal"].tap()
        app.buttons["History Button"].tap()
        XCTAssert(app.staticTexts["Calculation History"].waitForExistence(timeout: 2))
        XCTAssertEqual(app.tables.cells.count, 0)
    }

    func testDefaultTabIndexAppliedOnRelaunch() throws {
        let app = XCUIApplication()
        let tabBar = app.tabBars["Tab Bar"]

        // Set default tab to Binary
        app.tables.staticTexts["Override Default Selected Tab"].tap()
        app.tables.staticTexts["Binary"].tap()

        // Relaunch and verify Binary is the selected tab
        app.terminate()
        UITestHelper.launch(app)
        XCTAssert(tabBar.buttons["Binary"].isSelected)
        XCTAssertFalse(tabBar.buttons["Hexadecimal"].isSelected)

        // Set default tab to Decimal
        tabBar.buttons["Settings"].tap()
        app.tables.staticTexts["Override Default Selected Tab"].tap()
        app.tables.staticTexts["Decimal"].tap()

        app.terminate()
        UITestHelper.launch(app)
        XCTAssert(tabBar.buttons["Decimal"].isSelected)
        XCTAssertFalse(tabBar.buttons["Binary"].isSelected)

        // Restore to Off and verify Hexadecimal is selected by default
        tabBar.buttons["Settings"].tap()
        app.tables.staticTexts["Override Default Selected Tab"].tap()
        app.tables.staticTexts["Off"].tap()

        app.terminate()
        UITestHelper.launch(app)
        XCTAssert(tabBar.buttons["Hexadecimal"].isSelected)
    }
}
