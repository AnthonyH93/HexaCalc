//
//  UserPreferences.swift
//  HexaCalc
//
//  Created by Anthony Hopkins on 2020-08-15.
//  Copyright © 2020 Anthony Hopkins. All rights reserved.
//

import UIKit
import os.log

class UserPreferences : NSObject, NSCoding, NSSecureCoding {
    
    // Required to conform to NSSecureCoding
    static var supportsSecureCoding: Bool {
        return true
    }
    
    
    //MARK: Initialization
    
    //Prepares and instance of a class for use
    init(colour: UIColor, colourNum: Int64, hexTabState: Bool, binTabState: Bool, decTabState: Bool, octTabState: Bool, setCalculatorTextColour: Bool, copyActionIndex: Int32, pasteActionIndex: Int32,
         historyButtonViewIndex: Int32, defaultTabIndex: Int32, historyEnabled: Bool, telemetryEnabled: Bool, liquidGlassButtons: Bool) {
        //Initialize stored properties.
        self.colour = colour
        self.colourNum = colourNum
        self.hexTabState = hexTabState
        self.binTabState = binTabState
        self.decTabState = decTabState
        self.octTabState = octTabState
        self.setCalculatorTextColour = setCalculatorTextColour
        self.copyActionIndex = copyActionIndex
        self.pasteActionIndex = pasteActionIndex
        self.historyButtonViewIndex = historyButtonViewIndex
        self.defaultTabIndex = defaultTabIndex
        self.historyEnabled = historyEnabled
        self.telemetryEnabled = telemetryEnabled
        self.liquidGlassButtons = liquidGlassButtons
    }
    
    //MARK: Properties
    
    var colour: UIColor
    var colourNum: Int64
    var hexTabState: Bool
    var binTabState: Bool
    var decTabState: Bool
    var octTabState: Bool
    var setCalculatorTextColour: Bool
    var copyActionIndex: Int32
    var pasteActionIndex: Int32
    var historyButtonViewIndex: Int32
    var defaultTabIndex: Int32
    var historyEnabled: Bool
    var telemetryEnabled: Bool
    var liquidGlassButtons: Bool
    
    //MARK: Archiving Paths
    
    //Marked with static since they belong to the class instead of an instance of the class
    static let DocumentsDirectory = FileManager().urls(for: .documentDirectory, in: .userDomainMask).first!
    static let ArchiveURL = DocumentsDirectory.appendingPathComponent("userPreferences")
    
    //MARK: Types
    
    struct PropertyKey {
        static let colour = "colour"
        static let colourNum = "colourNum"
        static let hexTabState = "hexTabState"
        static let binTabState = "binTabState"
        static let decTabState = "decTabState"
        static let octTabState = "octTabState"
        static let setCalculatorTextColour = "setCalculatorTextColour"
        static let copyActionIndex = "copyActionIndex"
        static let pasteActionIndex = "pasteActionIndex"
        static let historyButtonViewIndex = "historyButtonViewIndex"
        static let defaultTabIndex = "defaultTabIndex"
        static let historyEnabled = "historyEnabled"
        static let telemetryEnabled = "telemetryEnabled"
        static let liquidGlassButtons = "liquidGlassButtons"
    }
    
    //MARK: NSCoding
    
    func encode(with aCoder: NSCoder) {
        aCoder.encode(colour, forKey: PropertyKey.colour)
        aCoder.encode(colourNum, forKey: PropertyKey.colourNum)
        aCoder.encode(hexTabState, forKey: PropertyKey.hexTabState)
        aCoder.encode(binTabState, forKey: PropertyKey.binTabState)
        aCoder.encode(decTabState, forKey: PropertyKey.decTabState)
        aCoder.encode(octTabState, forKey: PropertyKey.octTabState)
        aCoder.encode(setCalculatorTextColour, forKey: PropertyKey.setCalculatorTextColour)
        aCoder.encode(copyActionIndex, forKey: PropertyKey.copyActionIndex)
        aCoder.encode(pasteActionIndex, forKey: PropertyKey.pasteActionIndex)
        aCoder.encode(historyButtonViewIndex, forKey: PropertyKey.historyButtonViewIndex)
        aCoder.encode(defaultTabIndex, forKey: PropertyKey.defaultTabIndex)
        aCoder.encode(historyEnabled, forKey: PropertyKey.historyEnabled)
        aCoder.encode(telemetryEnabled, forKey: PropertyKey.telemetryEnabled)
        aCoder.encode(liquidGlassButtons, forKey: PropertyKey.liquidGlassButtons)
    }
    
    required convenience init?(coder aDecoder: NSCoder) {
        
        let colour = aDecoder.decodeObject(of: UIColor.self, forKey: PropertyKey.colour)!
        
        let colourNum = aDecoder.decodeInt64(forKey: PropertyKey.colourNum)
        
        let hexTabState = aDecoder.decodeBool(forKey: PropertyKey.hexTabState)
        
        let binTabState = aDecoder.decodeBool(forKey: PropertyKey.binTabState)
        
        let decTabState = aDecoder.decodeBool(forKey: PropertyKey.decTabState)

        // The Octal tab is off unless the user turns it on, including for users upgrading
        // from a version before it existed (decodeBool returns false for a missing key)
        let octTabState = aDecoder.decodeBool(forKey: PropertyKey.octTabState)
        
        let setCalculatorTextColour = aDecoder.decodeBool(forKey: PropertyKey.setCalculatorTextColour)
        
        let copyActionIndex = aDecoder.decodeInt32(forKey: PropertyKey.copyActionIndex)
        
        let pasteActionIndex = aDecoder.decodeInt32(forKey: PropertyKey.pasteActionIndex)
        
        let historyButtonViewIndex = aDecoder.decodeInt32(forKey: PropertyKey.historyButtonViewIndex)
        
        let defaultTabIndex = aDecoder.decodeInt32(forKey: PropertyKey.defaultTabIndex)

        // Default true for users upgrading from a version before historyEnabled was added
        let historyEnabled: Bool
        if aDecoder.containsValue(forKey: PropertyKey.historyEnabled) {
            historyEnabled = aDecoder.decodeBool(forKey: PropertyKey.historyEnabled)
        } else {
            historyEnabled = true
        }

        // Default true for users upgrading from a version before telemetryEnabled was added
        let telemetryEnabled: Bool
        if aDecoder.containsValue(forKey: PropertyKey.telemetryEnabled) {
            telemetryEnabled = aDecoder.decodeBool(forKey: PropertyKey.telemetryEnabled)
        } else {
            telemetryEnabled = true
        }

        // Default false for users upgrading from a version before liquidGlassButtons was added
        let liquidGlassButtons: Bool
        if aDecoder.containsValue(forKey: PropertyKey.liquidGlassButtons) {
            liquidGlassButtons = aDecoder.decodeBool(forKey: PropertyKey.liquidGlassButtons)
        } else {
            liquidGlassButtons = false
        }

        //Must call designated initializer
        self.init(
            colour: colour,
            colourNum: colourNum,
            hexTabState: hexTabState,
            binTabState: binTabState,
            decTabState: decTabState,
            octTabState: octTabState,
            setCalculatorTextColour: setCalculatorTextColour,
            copyActionIndex: copyActionIndex,
            pasteActionIndex: pasteActionIndex,
            historyButtonViewIndex: historyButtonViewIndex,
            defaultTabIndex: defaultTabIndex,
            historyEnabled: historyEnabled,
            telemetryEnabled: telemetryEnabled,
            liquidGlassButtons: liquidGlassButtons
        )
    }
    
    static func getDefaultPreferences() -> UserPreferences {
        return UserPreferences(
            colour: .systemGreen,
            colourNum: 3,
            hexTabState: true,
            binTabState: true,
            decTabState: true,
            octTabState: false,
            setCalculatorTextColour: true,
            copyActionIndex: 0,
            pasteActionIndex: 0,
            historyButtonViewIndex: 0,
            defaultTabIndex: 3,
            historyEnabled: true,
            telemetryEnabled: true,
            liquidGlassButtons: false
        )
    }
}

