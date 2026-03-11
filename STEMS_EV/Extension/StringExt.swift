//
//  StringExt.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/7/23.
//

import Foundation

extension String {
    
    func localized() -> String {
        return NSLocalizedString(self, tableName: nil, bundle: Bundle.localizedBundle(), value: "", comment: "")
    }
    
    func localizeWithFormat(arguments: CVarArg...) -> String{
        return String(format: self.localized(), arguments: arguments)
    }
    
    func compareVersion(to other: String) -> ComparisonResult {
        let components1 = self.split(separator: ".").compactMap { Int($0) }
        let components2 = other.split(separator: ".").compactMap { Int($0) }
        
        let maxCount = max(components1.count, components2.count)
        for i in 0..<maxCount {
            let num1 = i < components1.count ? components1[i] : 0
            let num2 = i < components2.count ? components2[i] : 0
            
            if num1 < num2 {
                return .orderedAscending    // self < other
            } else if num1 > num2 {
                return .orderedDescending   // self > other
            }
        }
        return .orderedSame                 // self == other
    }
    
    
    var removingTrailingZeros: String {
        guard let decimal = Decimal(string: self) else { return self }
        let formatter = NumberFormatter()
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = 10
        return formatter.string(from: decimal as NSDecimalNumber) ?? self
    }
}
