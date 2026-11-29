//
//  HexaCalcTabBarController.swift
//  HexaCalc
//
//  Created by Anthony Hopkins on 2025-02-26.
//  Copyright © 2025 Anthony Hopkins. All rights reserved.
//

import UIKit

class HexaCalcTabBarController: UITabBarController, StateControllerProtocol {

    // All VCs in tab order: Hex=0, Binary=1, Decimal=2, Octal=3, Settings=4. Octal isn't in
    // the storyboard; it's built in code and inserted in viewDidLoad.
    private var allViewControllers: [UIViewController] = []
    private var enabledStates: [Bool] = [true, true, true, true, true]
    static let octalTabIndex = 3

    // Saved defaultTabIndex → tab index. 3 already meant "Off" in saved preferences
    // before Octal existed, so Octal is saved as 4.
    private static let defaultTabToTabIndex: [Int32: Int] = [0: 0, 1: 1, 2: 2, 4: 3]
    var stateController: StateController?

    func setState(state: StateController) {
        stateController = state
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        if #available(iOS 17.0, *) {
            traitOverrides.horizontalSizeClass = .compact
        }

        // Capture the full VC list before any tabs are removed, with Octal inserted
        // before Settings
        var tabs = viewControllers ?? []
        let octal = OctalViewController()
        if let stateController = stateController {
            octal.setState(state: stateController)
        }
        tabs.insert(octal, at: min(Self.octalTabIndex, tabs.count))
        allViewControllers = tabs
        viewControllers = tabs

        stateController?.convValues.wordSize = DataPersistence.loadWordSize()
        stateController?.convValues.persistHistory = DataPersistence.loadPersistHistory()

        guard let savedPreferences = DataPersistence.loadPreferences() else {
            // First launch: Octal starts off, like the saved default
            setTab(Self.octalTabIndex, enabled: false)
            return
        }

        // Populate shared state so all child VCs have it when their viewDidLoad runs
        stateController?.convValues.setCalculatorTextColour = savedPreferences.setCalculatorTextColour
        stateController?.convValues.colour = savedPreferences.colour
        stateController?.convValues.copyActionIndex = savedPreferences.copyActionIndex
        stateController?.convValues.pasteActionIndex = savedPreferences.pasteActionIndex
        stateController?.convValues.historyButtonViewIndex = savedPreferences.historyButtonViewIndex
        stateController?.convValues.historyEnabled = savedPreferences.historyEnabled
        stateController?.convValues.defaultTabIndex = savedPreferences.defaultTabIndex
        stateController?.convValues.liquidGlassButtons = savedPreferences.liquidGlassButtons

        RoundButton.liquidGlassEnabled = savedPreferences.liquidGlassButtons
        TelemetryManager.sharedTelemetryManager.userTelemetryEnabled = savedPreferences.telemetryEnabled

        // Remove disabled tabs before any child VC loads (avoids mutating viewControllers
        // from within a child VC's own viewDidLoad, which crashes on iOS 26+)
        if !savedPreferences.hexTabState { setTab(0, enabled: false) }
        if !savedPreferences.binTabState { setTab(1, enabled: false) }
        if !savedPreferences.decTabState { setTab(2, enabled: false) }
        if !savedPreferences.octTabState { setTab(Self.octalTabIndex, enabled: false) }

        // Honor the user's default tab preference
        if let tabIndex = Self.defaultTabToTabIndex[savedPreferences.defaultTabIndex],
           tabIndex < allViewControllers.count {
            let targetVC = allViewControllers[tabIndex]
            if let newIndex = viewControllers?.firstIndex(of: targetVC) {
                selectedIndex = newIndex
            }
        }
    }

    // Enable or disable a tab by its original storyboard index.
    func setTab(_ index: Int, enabled: Bool) {
        guard index < enabledStates.count else { return }

        // At runtime: if the currently active tab is being disabled, switch away first
        if !enabled,
           let current = selectedViewController,
           index < allViewControllers.count,
           current == allViewControllers[index] {
            let nextVC = allViewControllers.enumerated()
                .first { $0.offset != index && enabledStates[$0.offset] }?.element
            if let nextVC = nextVC {
                selectedViewController = nextVC
            }
        }

        enabledStates[index] = enabled
        viewControllers = allViewControllers.enumerated()
            .filter { enabledStates[$0.offset] }
            .map { $0.element }
    }
}
