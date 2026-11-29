//
//  CalculationHistoryViewController.swift
//  HexaCalc
//
//  Created by Filippo Zazzeroni on 23/09/22.
//  Copyright © 2022 Anthony Hopkins. All rights reserved.
//

import UIKit

class CalculationHistoryViewController: UIViewController {
    
    // Newest first, as kept by CalculatorViewController
    var calculationHistory: [CalculationData] = []

    // calculationHistory grouped by calendar day, newest day first
    private var sections: [(header: String, entries: [CalculationData])] = []
    
    // Access singleton TelemetryManager class object
    let telemetryManager = TelemetryManager.sharedTelemetryManager
    let telemetryTab = TelemetryTab.History
    
    @IBOutlet weak var tableView: UITableView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.delegate = self
        tableView.dataSource = self
        sections = Self.groupByDay(calculationHistory)
        navigationItem.leftBarButtonItem = UIBarButtonItem(barButtonSystemItem: .close, target: self, action: #selector(dismissSelf))
    }

    @objc private func dismissSelf() {
        dismiss(animated: true)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        telemetryManager.sendCalculatorSignal(tab: telemetryTab, action: TelemetryCalculatorAction.Appeared)
    }

    // MARK: Day grouping

    // Splits newest-first history into one section per calendar day
    static func groupByDay(_ history: [CalculationData], now: Date = Date(), calendar: Calendar = .current) -> [(header: String, entries: [CalculationData])] {
        var result: [(header: String, entries: [CalculationData])] = []
        var currentDay: Date?
        for entry in history {
            let day = calendar.startOfDay(for: entry.timestamp)
            if day == currentDay {
                result[result.count - 1].entries.append(entry)
            } else {
                result.append((header: sectionHeader(for: day, now: now, calendar: calendar), entries: [entry]))
                currentDay = day
            }
        }
        return result
    }

    // "Today", "Yesterday", a weekday within the past week, "May 3" this year, else "May 3, 2025"
    static func sectionHeader(for day: Date, now: Date, calendar: Calendar) -> String {
        let today = calendar.startOfDay(for: now)
        let daysAgo = calendar.dateComponents([.day], from: day, to: today).day ?? 0
        if daysAgo == 0 { return "Today" }
        if daysAgo == 1 { return "Yesterday" }

        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.locale = .current
        if daysAgo > 1 && daysAgo < 7 {
            formatter.setLocalizedDateFormatFromTemplate("EEEE")
        } else if calendar.component(.year, from: day) == calendar.component(.year, from: today) {
            formatter.setLocalizedDateFormatFromTemplate("MMMd")
        } else {
            formatter.setLocalizedDateFormatFromTemplate("MMMdyyyy")
        }
        return formatter.string(from: day)
    }

}

extension CalculationHistoryViewController: UITableViewDelegate, UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        return sections.count
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return sections[section].entries.count
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        return sections[section].header
    }

    private func entry(at indexPath: IndexPath) -> CalculationData {
        return sections[indexPath.section].entries[indexPath.row]
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "calculationHistoryCell", for: indexPath)
        let operation = entry(at: indexPath).generateEquation()
        var contentConfiguration = cell.defaultContentConfiguration()
        contentConfiguration.attributedText = NSAttributedString(string: operation, attributes: [.foregroundColor: UIColor.white])
        cell.contentConfiguration = contentConfiguration

        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let result = entry(at: indexPath).result
        let uiPasteboard = UIPasteboard.general
        uiPasteboard.string = result
        
        let alert = UIAlertController(title: "Copied to clipboard", message: "\(result) has been added to your clipboard.", preferredStyle: .alert)
        
        present(alert, animated: true) {
            tableView.deselectRow(at: indexPath, animated: true)
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                alert.dismiss(animated: true, completion: nil)
            }
        }
        
        telemetryManager.sendCalculatorSignal(tab: telemetryTab, action: TelemetryCalculatorAction.Copy)
    }
    
}
