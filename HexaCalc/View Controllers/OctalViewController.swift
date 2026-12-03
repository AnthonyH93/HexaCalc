//
//  OctalViewController.swift
//  HexaCalc
//
//  Created by Anthony Hopkins on 2026-11-28.
//  Copyright © 2026 Anthony Hopkins. All rights reserved.
//

import UIKit

// Octal (base 8) calculator. Works like the Hexadecimal tab: integer arithmetic in the
// shared word size (8/16/32/64-bit, two's complement), bitwise operators, and the same
// cross-tab value (it reads hexVal and writes all three shared strings).
//
// The scene is a copy of Decimal's in Main.storyboard (same 5×4 grid and label), so the
// keys and label line up with the other tabs. Like Hex, 2nd swaps the operator column for
// 2's / MOD / <<X / >>X:
//
//   | AC  | 2nd | DEL | ÷ (2's) |
//   |  6  |  7  | XOR | × (MOD) |
//   |  4  |  5  | OR  | − (<<X) |
//   |  2  |  3  | AND | + (>>X) |
//   |  0  |  1  | NOT | =       |
class OctalViewController: CalculatorViewController {

    // MARK: Properties

    @IBOutlet weak var vStack: UIStackView!
    @IBOutlet weak var SecondFunctionBtn: RoundButton!
    @IBOutlet weak var DELBtn: RoundButton!
    @IBOutlet weak var DIVBtn: RoundButton!
    @IBOutlet weak var MULTBtn: RoundButton!
    @IBOutlet weak var SUBBtn: RoundButton!
    @IBOutlet weak var PLUSBtn: RoundButton!
    @IBOutlet weak var EQUALSBtn: RoundButton!

    // ÷ × − + in order; 2nd retitles them 2's, MOD, <<X, >>X
    private var operatorButtons: [RoundButton] { [DIVBtn, MULTBtn, SUBBtn, PLUSBtn] }
    var secondFunctionMode = false

    // MARK: Variables

    // Operands of the calculation currently being built, in octal, used for history entries
    var historyLeftValue = ""
    var historyRightValue = ""

    // MARK: Abstract overrides

    override var telemetryTab: TelemetryTab { .Octal }
    override var historyFlagReadMask: Int32 { 8 }
    override var historyFlagShift: Int32 { 3 }
    override var historyFlagClearMask: Int32 { 7 }
    override var historyFileIdentifier: String { "octal" }

    override func deleteLastDigit() {
        deletePressed(DELBtn)
    }

    override func pasteFromClipboard() {
        pasteFromClipboardToOctalCalculator()
    }

    override func copyTextFromLabel() -> String {
        if runningNumber == "" {
            return outputLabel.text ?? "0"
        }
        return runningNumber
    }

    override var supportsWordSize: Bool { true }

    override var outputLabelAccessibilityIdentifier: String { "Octal Output Label" }
    override var defaultLabelValue: String { "0" }

    override func updateThemeColour(_ colour: UIColor) {
        (operatorButtons + [EQUALSBtn]).forEach { $0.backgroundColor = colour }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        outputLabel.accessibilityIdentifier = outputLabelAccessibilityIdentifier
        setupCommonViewDidLoad()
    }

    override func buildLayoutConstraints(width: CGFloat, height: CGFloat) -> [NSLayoutConstraint] {
        let safeInsets = view.safeAreaInsets
        let safeHeight = height - safeInsets.top - safeInsets.bottom
        let iPad = UIDevice.current.userInterfaceIdiom == .pad
        // Decimal's layout: same grid, so the keys and label match the other tabs exactly
        let layout = UIHelper.calculateLayout(width: width, height: safeHeight,
                                              rows: 5, cols: 4, labelType: .large,
                                              isIPad: iPad)
        let (topOffset, bottomOffset) = UIHelper.verticalOffsets(safeHeight: safeHeight, layout: layout, isIPad: iPad)
        var c = [NSLayoutConstraint]()

        c += [
            vStack.widthAnchor.constraint(equalToConstant: layout.stackWidth),
            vStack.heightAnchor.constraint(equalToConstant: layout.vStackHeight),
            vStack.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -bottomOffset)
        ]

        let hStacks = vStack.arrangedSubviews.compactMap { $0 as? UIStackView }
        for hStack in hStacks {
            c += [
                hStack.widthAnchor.constraint(equalToConstant: layout.stackWidth),
                hStack.heightAnchor.constraint(equalToConstant: layout.hStackHeight)
            ]
        }

        c += [
            outputLabel.widthAnchor.constraint(equalToConstant: layout.outputLabelWidth),
            outputLabel.heightAnchor.constraint(equalToConstant: layout.labelHeight),
            outputLabel.bottomAnchor.constraint(equalTo: vStack.topAnchor, constant: -layout.labelToStackGap),
            outputLabel.topAnchor.constraint(greaterThanOrEqualTo: view.safeAreaLayoutGuide.topAnchor, constant: topOffset)
        ]
        outputLabel.font = UIFont(name: "Avenir Next", size: layout.labelFontSize)

        for btn in hStacks.flatMap({ $0.arrangedSubviews }).compactMap({ $0 as? RoundButton }) {
            c += [
                btn.widthAnchor.constraint(equalToConstant: layout.singleButtonWidth),
                btn.heightAnchor.constraint(equalToConstant: layout.hStackHeight)
            ]
            btn.layer.cornerRadius = layout.cornerRadius
            btn.titleLabel?.font = UIFont.systemFont(ofSize: layout.buttonFontSize, weight: .semibold)
        }

        return c
    }

    // Load the current converted value from any of the other calculator screens
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        if ((stateController?.convValues.largerThan64Bits)!) {
            updateOutputLabel(value: "Error! Integer Overflow!")
            telemetryManager.sendCalculatorSignal(tab: telemetryTab, action: TelemetryCalculatorAction.Overflow)
        }
        else {
            // hexVal is the shared source of truth; wrap it to the current word size
            let sharedValue = loadSharedValue(stateController?.convValues.hexVal ?? "0", radix: 16)

            if (sharedValue == 0) {
                updateOutputLabel(value: "0")
                runningNumber = ""
                leftValue = ""
                rightValue = ""
                historyLeftValue = ""
                historyRightValue = ""
                currentOperation = .NULL
                operationStack.removeAll()
            }
            else {
                let newLabelValue = wordSize.octalString(sharedValue)
                runningNumber = newLabelValue
                currentOperation = .NULL
                operationStack.removeAll()
                updateOutputLabel(value: newLabelValue)
            }
        }

        setupCommonViewWillAppear()
    }

    // MARK: Button Actions

    @IBAction func ACPressed(_ sender: RoundButton) {
        runningNumber = ""
        leftValue = ""
        rightValue = ""
        result = ""
        historyLeftValue = ""
        historyRightValue = ""
        currentOperation = .NULL
        operationStack.removeAll()
        updateOutputLabel(value: "0")

        stateController?.convValues.largerThan64Bits = false
        stateController?.convValues.decimalVal = "0"
        stateController?.convValues.hexVal = "0"
        stateController?.convValues.binVal = "0"
    }

    @IBAction func deletePressed(_ sender: RoundButton) {
        if (stateController?.convValues.largerThan64Bits == true) { return }

        if (runningNumber != "0") {
            if (runningNumber != "") {
                runningNumber.removeLast()
                if (runningNumber == "") {
                    stateController?.convValues.largerThan64Bits = false
                    stateController?.convValues.decimalVal = "0"
                    stateController?.convValues.hexVal = "0"
                    stateController?.convValues.binVal = "0"
                    updateOutputLabel(value: "0")
                }
                else {
                    updateOutputLabel(value: runningNumber)
                    quickUpdateStateController()
                }
            }
        }
    }

    @IBAction func digitPressed(_ sender: RoundButton) {

        if (stateController?.convValues.largerThan64Bits == true) {
            runningNumber = ""
        }

        let digit = "\(sender.tag)"
        if ((digit == "0") && (outputLabel.text == "0")) {
            //if 0 is pressed and calculator is showing 0 then do nothing
            return
        }
        let candidate = runningNumber == "0" ? digit : runningNumber + digit
        // A digit count alone isn't enough: 8-bit allows 3 digits but only up to 377
        guard wordSize.fits(octalPattern: candidate) else { return }

        runningNumber = candidate
        updateOutputLabel(value: runningNumber)
        quickUpdateStateController()
    }

    @IBAction func XORPressed(_ sender: RoundButton) {
        operation(operation: .XOR)
    }

    @IBAction func ORPressed(_ sender: RoundButton) {
        operation(operation: .OR)
    }

    @IBAction func ANDPressed(_ sender: RoundButton) {
        operation(operation: .AND)
    }

    @IBAction func NOTPressed(_ sender: RoundButton) {

        if (stateController?.convValues.largerThan64Bits == true) { return }

        var currentValue = runningNumber
        if (runningNumber == "") {
            currentValue = outputLabel.text ?? "0"
        }

        // The label can be showing an error message (e.g. after dividing by zero)
        guard let value = signedValue(ofOctal: currentValue) else { return }
        let onesComplimentValue = wordSize.truncate(~value)

        runningNumber = wordSize.octalString(onesComplimentValue)
        updateOutputLabel(value: runningNumber)

        let unaryCalculationResult = runningNumber == "" ? "0" : runningNumber
        let calculationData = CalculationData(leftValue: currentValue, rightValue: "", operation: .Not, result: unaryCalculationResult, isUnaryOperation: true)
        appendToHistory(calculationData)

        quickUpdateStateController()
    }

    @IBAction func twosComplementPressed(_ sender: RoundButton) {
        if (stateController?.convValues.largerThan64Bits == true || runningNumber == "") { return }

        guard let value = signedValue(ofOctal: runningNumber) else { return }
        let twosComplimentValue = wordSize.truncate(0 &- value)

        runningNumber = wordSize.octalString(twosComplimentValue)
        updateOutputLabel(value: runningNumber)
        quickUpdateStateController()
    }

    @IBAction func secondFunctionPressed(_ sender: RoundButton) {
        secondFunctionMode.toggle()
        let titles = secondFunctionMode ? ["2's", "MOD", "<<X", ">>X"] : ["÷", "×", "-", "+"]
        for (button, title) in zip(operatorButtons, titles) {
            button.setTitle(title, for: .normal)
        }
        SecondFunctionBtn.backgroundColor = secondFunctionMode ? .white : .lightGray

        telemetryManager.sendCalculatorSignal(tab: telemetryTab, action: TelemetryCalculatorAction.Second)
    }

    @IBAction func dividePressed(_ sender: RoundButton) {
        if secondFunctionMode { twosComplementPressed(sender) } else { operation(operation: .Divide) }
    }

    @IBAction func multiplyPressed(_ sender: RoundButton) {
        operation(operation: secondFunctionMode ? .Modulus : .Multiply)
    }

    @IBAction func minusPressed(_ sender: RoundButton) {
        operation(operation: secondFunctionMode ? .LeftShift : .Subtract)
    }

    @IBAction func plusPressed(_ sender: RoundButton) {
        operation(operation: secondFunctionMode ? .RightShift : .Add)
    }

    @IBAction func equalsPressed(_ sender: RoundButton) {
        operation(operation: currentOperation, isEquals: true)

        telemetryManager.sendCalculatorSignal(tab: telemetryTab, action: TelemetryCalculatorAction.Equals)
        ReviewManager.incrementReviewWorthyCount()
        ReviewManager.completedCalculation()
        requestReviewAfterCalculation()
    }

    // MARK: Private Functions

    // Same precedence-aware evaluation as the Hexadecimal tab, with octal display values
    private func operation(operation: Operation, isEquals: Bool = false) {

        if currentOperation != .NULL {

            if runningNumber != "" {
                historyRightValue = runningNumber
            }

            if let rightOperand = signedValue(ofOctal: runningNumber) {

                // Defer evaluation when the incoming operator has strictly higher precedence
                if !isEquals && precedence(of: operation) > precedence(of: currentOperation) {
                    operationStack.append((leftValue: leftValue, operation: currentOperation))
                    leftValue = String(rightOperand)
                    historyLeftValue = runningNumber
                    runningNumber = ""
                    currentOperation = operation
                    return
                }

                rightValue = String(rightOperand)
                runningNumber = ""

                result = evaluateIntegerOperation(currentOperation, Int64(leftValue)!, rightOperand)

                if result.contains("Error") {
                    handleError(nextOperation: operation, isEquals: isEquals)
                    return
                }

                leftValue = result

                let firstResultOctal = octHistoryValue(fromDecimal: result)
                appendToHistory(CalculationData(leftValue: historyLeftValue, rightValue: historyRightValue,
                                                operation: currentOperation, result: firstResultOctal, isUnaryOperation: false))
                historyLeftValue = firstResultOctal

                // Drain lower-or-equal-precedence stacked operations
                let shouldDrain: (Operation) -> Bool = isEquals
                    ? { _ in true }
                    : { topOp in self.precedence(of: operation) <= self.precedence(of: topOp) }

                while !operationStack.isEmpty && !result.contains("Error") {
                    let top = operationStack.last!
                    guard shouldDrain(top.operation) else { break }
                    operationStack.removeLast()
                    rightValue = result
                    leftValue = top.leftValue

                    result = evaluateIntegerOperation(top.operation, Int64(leftValue)!, Int64(rightValue)!)

                    if !result.contains("Error") {
                        let stackedResultOctal = octHistoryValue(fromDecimal: result)
                        appendToHistory(CalculationData(leftValue: octHistoryValue(fromDecimal: leftValue),
                                                        rightValue: octHistoryValue(fromDecimal: rightValue),
                                                        operation: top.operation, result: stackedResultOctal, isUnaryOperation: false))
                        historyLeftValue = stackedResultOctal
                        leftValue = result
                    }
                }

                if result.contains("Error") {
                    handleError(nextOperation: operation, isEquals: isEquals)
                    return
                }

                leftValue = result
                setupStateControllerValues()

                let newLabelValue = octHistoryValue(fromDecimal: result)
                updateOutputLabel(value: newLabelValue)

                historyLeftValue = newLabelValue
            }
            currentOperation = isEquals ? .NULL : operation
            if isEquals { operationStack.removeAll() }
        }
        else {
            if (runningNumber == "") {
                // Continuing from a previous result: keep it as the left operand
                if (leftValue == "") {
                    leftValue = "0"
                    historyLeftValue = "0"
                }
            }
            else if let leftOperand = signedValue(ofOctal: runningNumber) {
                historyLeftValue = runningNumber
                leftValue = String(leftOperand)
            }
            runningNumber = ""
            currentOperation = operation
        }
    }

    private func handleError(nextOperation: Operation, isEquals: Bool) {
        operationStack.removeAll()
        updateOutputLabel(value: result)
        currentOperation = isEquals ? .NULL : nextOperation
        if result.contains("Overflow") {
            stateController?.convValues.largerThan64Bits = true
            stateController?.convValues.decimalVal = "0"
        }
    }

    override func wordSizeDidChange(from oldSize: WordSize) {
        resizePendingOperands(from: oldSize)
        historyRightValue = ""
        if leftValue != "" {
            historyLeftValue = octHistoryValue(fromDecimal: leftValue)
        }

        if runningNumber != "", let typed = oldSize.value(fromPattern: runningNumber, radix: 8) {
            runningNumber = wordSize.octalString(wordSize.resized(typed, from: oldSize))
        }

        // Error messages have nothing to wrap
        guard stateController?.convValues.largerThan64Bits != true,
              let shown = oldSize.value(fromPattern: outputLabel.text ?? "0", radix: 8) else { return }
        let wrapped = wordSize.resized(shown, from: oldSize)
        updateOutputLabel(value: wordSize.octalString(wrapped))
        if wrapped != shown {
            storeSharedValue(wrapped)
        }
    }

    private func setupStateControllerValues() {
        guard let value = Int64(result) else { return }
        storeSharedValue(value)
    }

    private func quickUpdateStateController() {
        stateController?.convValues.largerThan64Bits = false
        guard let value = signedValue(ofOctal: runningNumber) else { return }
        storeSharedValue(value)
    }

    // The typed/displayed octal digits, interpreted as a signed value of the current word size
    private func signedValue(ofOctal octal: String) -> Int64? {
        wordSize.value(fromPattern: octal, radix: 8)
    }

    private func octHistoryValue(fromDecimal decimalValue: String) -> String {
        guard let intValue = Int64(decimalValue) else { return decimalValue }
        return wordSize.octalString(intValue)
    }

    private func pasteFromClipboardToOctalCalculator() {
        let pastedInput = UIPasteboard.general.string ?? "0"

        var stripped = pastedInput.components(separatedBy: .whitespacesAndNewlines).joined()
        // Accept Swift/Python-style "0o" prefixes
        if stripped.lowercased().hasPrefix("0o") {
            stripped = String(stripped.dropFirst(2))
        }
        let isValidOctal = !stripped.isEmpty
            && stripped.rangeOfCharacter(from: CharacterSet(charactersIn: "01234567").inverted) == nil
        stripped = stripped.replacingOccurrences(of: "^0+", with: "", options: .regularExpression)

        if isValidOctal && (stripped.isEmpty || wordSize.fits(octalPattern: stripped)) {
            // Only zeroes were pasted (leading zeroes are stripped above)
            if (stripped.isEmpty) {
                runningNumber = ""
                leftValue = ""
                rightValue = ""
                result = ""
                historyLeftValue = ""
                historyRightValue = ""
                updateOutputLabel(value: "0")
                stateController?.convValues.largerThan64Bits = false
                stateController?.convValues.decimalVal = "0"
                stateController?.convValues.hexVal = "0"
                stateController?.convValues.binVal = "0"
            }
            else {
                runningNumber = stripped
                updateOutputLabel(value: runningNumber)
                quickUpdateStateController()
            }
        }
        else {
            var alertMessage = "Your clipboard did not contain a valid octal string."
            if (isValidOctal) {
                alertMessage = "The octal value in your clipboard is too large for the \(wordSize.title) word size (at most \(wordSize.octalString(-1)))."
            }
            let alert = UIAlertController(title: "Paste Failed", message: alertMessage, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
            self.present(alert, animated: true)
        }
    }
}
