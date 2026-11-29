//
//  CalculationData.swift
//  HexaCalc
//
//  Created by Filippo Zazzeroni on 30/09/22.
//  Copyright © 2022 Anthony Hopkins. All rights reserved.
//

import Foundation

struct CalculationData: Codable {
    let leftValue: String
    let rightValue: String
    let operation: Operation
    let result: String
    let isUnaryOperation: Bool
    // When the calculation was completed; groups the history view by day. Defaulted so
    // call sites don't have to pass it.
    var timestamp: Date = Date()
    
    func generateEquation() -> String {
        // Base case
        if operation == .NULL {
            return "\(leftValue == "" ? "0" : leftValue) = \(result)"
        }
        // Unary operation
        else if isUnaryOperation {
            return "\(operation.rawValue) \(leftValue == "" ? "0" : leftValue) = \(result)"
        }
        // Binary operation
        else {
            return "\(leftValue == "" ? "0" : leftValue) \(operation.rawValue) \(rightValue == "" ? "0" : rightValue) = \(result)"
        }
    }
}
