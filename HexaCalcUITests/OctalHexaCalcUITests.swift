//
//  OctalHexaCalcUITests.swift
//  HexaCalcUITests
//
//  Created by Anthony Hopkins on 2026-11-28.
//  Copyright © 2026 Anthony Hopkins. All rights reserved.
//

import XCTest
import UIKit

class OctalHexaCalcUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false

        // The Octal tab is off by default, so turn it on for each test
        let app = XCUIApplication()
        UITestHelper.launch(app)
        setOctalTab(app, enabled: true)
        app.tabBars["Tab Bar"].buttons["Octal"].tap()
    }

    override func tearDownWithError() throws {
        // Put the Octal tab back to its default (off) so other test classes see four tabs
        let app = XCUIApplication()
        guard app.tabBars["Tab Bar"].waitForExistence(timeout: 2) else { return }
        // Leave any open sheet or alert first
        if app.buttons["close"].exists { app.buttons["close"].tap() }
        setOctalTab(app, enabled: false)
    }

    // MARK: Helpers

    private func setOctalTab(_ app: XCUIApplication, enabled: Bool) {
        app.tabBars["Tab Bar"].buttons["Settings"].tap()
        let octalSwitch = app.switches["Octal"]
        XCTAssert(octalSwitch.waitForExistence(timeout: 3))
        if (octalSwitch.value as? String) != (enabled ? "1" : "0") {
            octalSwitch.tap()
        }
    }

    private func octalLabel(_ app: XCUIApplication) -> String {
        app.staticTexts["Octal Output Label"].label
    }

    private func type(_ app: XCUIApplication, _ digits: String) {
        for digit in digits {
            app.buttons[String(digit)].tap()
        }
    }

    private func selectWordSize(_ app: XCUIApplication, _ title: String) {
        let wordSizeButton = app.buttons["Word Size Button"]
        XCTAssert(wordSizeButton.waitForExistence(timeout: 5))
        wordSizeButton.tap()
        // A tap that lands while a tab switch is still animating can fail to open the menu
        let menuItem = app.buttons[title]
        if !menuItem.waitForExistence(timeout: 3) {
            wordSizeButton.tap()
            XCTAssert(menuItem.waitForExistence(timeout: 3), "Word size menu did not open")
        }
        menuItem.tap()
    }

    // MARK: Tests

    func testDigitEntryHasNoEightOrNine() throws {
        let app = XCUIApplication()
        type(app, "1234567")
        XCTAssertEqual(octalLabel(app), "1234567")
        XCTAssertFalse(app.buttons["8"].exists)
        XCTAssertFalse(app.buttons["9"].exists)

        app.buttons[UITestHelper.delete].tap()
        XCTAssertEqual(octalLabel(app), "123456")
    }

    func testArithmetic() throws {
        let app = XCUIApplication()

        type(app, "17")
        UITestHelper.add(app: app)
        type(app, "1")
        UITestHelper.equals(app: app)
        XCTAssertEqual(octalLabel(app), "20")

        UITestHelper.clear(app: app)
        type(app, "7")
        UITestHelper.multiply(app: app)
        type(app, "7")
        UITestHelper.equals(app: app)
        XCTAssertEqual(octalLabel(app), "61")

        // Precedence: 1 + 2 × 3 = 7
        UITestHelper.clear(app: app)
        type(app, "1")
        UITestHelper.add(app: app)
        type(app, "2")
        UITestHelper.multiply(app: app)
        type(app, "3")
        UITestHelper.equals(app: app)
        XCTAssertEqual(octalLabel(app), "7")
    }

    func testBitwiseAndSecondFunctionKeys() throws {
        let app = XCUIApplication()

        type(app, "777")
        app.buttons[UITestHelper.and].tap()
        type(app, "70")
        UITestHelper.equals(app: app)
        XCTAssertEqual(octalLabel(app), "70")

        // 2nd swaps ÷ × − + for 2's, MOD, <<X, >>X (like Hex)
        UITestHelper.clear(app: app)
        app.buttons[UITestHelper.second].tap()
        XCTAssertFalse(app.buttons["÷"].exists)

        // 26₈ = 22, 22 mod 7 = 1
        type(app, "26")
        app.buttons[UITestHelper.mod].tap()
        type(app, "7")
        UITestHelper.equals(app: app)
        XCTAssertEqual(octalLabel(app), "1")

        UITestHelper.clear(app: app)
        type(app, "1")
        app.buttons[UITestHelper.leftShiftX].tap()
        type(app, "3")
        UITestHelper.equals(app: app)
        XCTAssertEqual(octalLabel(app), "10")

        UITestHelper.clear(app: app)
        type(app, "100")
        app.buttons[UITestHelper.rightShiftX].tap()
        type(app, "3")
        UITestHelper.equals(app: app)
        XCTAssertEqual(octalLabel(app), "10")

        // 2's complement of 1 at 64 bits is all ones
        UITestHelper.clear(app: app)
        type(app, "1")
        app.buttons[UITestHelper.twos].tap()
        XCTAssertEqual(octalLabel(app), "1777777777777777777777")

        app.buttons[UITestHelper.second].tap()
        XCTAssert(app.buttons["÷"].exists)
    }

    func testValueIsSharedWithOtherTabs() throws {
        let app = XCUIApplication()
        let tabBar = app.tabBars["Tab Bar"]

        type(app, "777")
        tabBar.buttons["Hexadecimal"].tap()
        XCTAssert(UITestHelper.assertResult(app: app, expected: "1FF", calculator: 0))
        tabBar.buttons["Decimal"].tap()
        XCTAssert(UITestHelper.assertResult(app: app, expected: "511", calculator: 2))

        tabBar.buttons["Hexadecimal"].tap()
        UITestHelper.clear(app: app)
        app.buttons["F"].tap()
        app.buttons["F"].tap()
        tabBar.buttons["Octal"].tap()
        XCTAssertEqual(octalLabel(app), "377")
    }

    func testWordSizeLimitsAndIsShared() throws {
        let app = XCUIApplication()
        selectWordSize(app, "8-bit")

        // 377 is the largest 8-bit value; a 4th digit is ignored
        type(app, "3777")
        XCTAssertEqual(octalLabel(app), "377")

        // 400 would need 9 bits, so the last 0 is ignored
        UITestHelper.clear(app: app)
        type(app, "400")
        XCTAssertEqual(octalLabel(app), "40")

        UITestHelper.clear(app: app)
        app.buttons[UITestHelper.not].tap()
        XCTAssertEqual(octalLabel(app), "377")

        app.tabBars["Tab Bar"].buttons["Hexadecimal"].tap()
        XCTAssert(app.buttons["Word Size Button"].label.contains("8-bit"))
        XCTAssert(UITestHelper.assertResult(app: app, expected: "FF", calculator: 0))
    }

    func testHistoryShowsOctalValues() throws {
        let app = XCUIApplication()
        // History may have been turned off by a failed run of another class
        app.tabBars["Tab Bar"].buttons["Settings"].tap()
        let historySwitch = app.switches["Calculation History"]
        if (historySwitch.value as? String) == "0" { historySwitch.tap() }
        app.tabBars["Tab Bar"].buttons["Octal"].tap()
        UITestHelper.clear(app: app)

        type(app, "17")
        UITestHelper.add(app: app)
        type(app, "1")
        UITestHelper.equals(app: app)

        app.buttons["History Button"].tap()
        XCTAssert(app.staticTexts["Calculation History"].waitForExistence(timeout: 2))
        XCTAssert(app.tables.staticTexts["17 + 1 = 20"].waitForExistence(timeout: 2))
        app.buttons["close"].tap()
    }

    func testOctalHistoryIsSavedBetweenLaunches() throws {
        let app = XCUIApplication()
        let tabBar = app.tabBars["Tab Bar"]

        // setUp launched with saving pinned off; relaunch with it on
        app.terminate()
        if let i = app.launchArguments.firstIndex(of: "-PersistCalculationHistory") {
            app.launchArguments.removeSubrange(i...i + 1)
        }
        app.launchArguments += ["-PersistCalculationHistory", "YES"]
        UITestHelper.launch(app)

        tabBar.buttons["Settings"].tap()
        let historySwitch = app.switches["Calculation History"]
        if (historySwitch.value as? String) == "0" { historySwitch.tap() }
        let clearAll = app.tables.staticTexts["Clear All History"]
        XCTAssert(clearAll.waitForExistence(timeout: 3))
        clearAll.tap()
        XCTAssert(app.alerts["All History Cleared"].waitForNonExistence(timeout: 4))

        tabBar.buttons["Octal"].tap()
        UITestHelper.clear(app: app)
        type(app, "7")
        UITestHelper.add(app: app)
        type(app, "1")
        UITestHelper.equals(app: app)
        XCTAssertEqual(octalLabel(app), "10")

        app.terminate()
        UITestHelper.launch(app)
        tabBar.buttons["Octal"].tap()
        app.buttons["History Button"].tap()
        if !app.staticTexts["Calculation History"].waitForExistence(timeout: 2) {
            app.buttons["History Button"].tap()
        }
        XCTAssert(app.tables.staticTexts["7 + 1 = 10"].waitForExistence(timeout: 3))
        app.buttons["close"].tap()

        // Leave nothing saved for later runs
        tabBar.buttons["Settings"].tap()
        clearAll.tap()
        XCTAssert(app.alerts["All History Cleared"].waitForNonExistence(timeout: 4))
    }

    func testOctalAsDefaultTab() throws {
        let app = XCUIApplication()
        let tabBar = app.tabBars["Tab Bar"]

        tabBar.buttons["Settings"].tap()
        app.tables.staticTexts["Override Default Selected Tab"].tap()
        app.tables.staticTexts["Octal"].tap()
        XCTAssert(app.tables.staticTexts["Override Default Selected Tab"].waitForExistence(timeout: 2))

        app.terminate()
        UITestHelper.launch(app)
        XCTAssert(tabBar.buttons["Octal"].waitForExistence(timeout: 3))
        XCTAssert(tabBar.buttons["Octal"].isSelected)

        // Restore the default (Off is saved as 3, Octal as 4)
        tabBar.buttons["Settings"].tap()
        XCTAssert(app.tables.staticTexts["Octal"].firstMatch.waitForExistence(timeout: 2))
        app.tables.staticTexts["Override Default Selected Tab"].tap()
        app.tables.staticTexts["Off"].tap()
        XCTAssert(app.staticTexts["Off"].waitForExistence(timeout: 2))
    }
}
