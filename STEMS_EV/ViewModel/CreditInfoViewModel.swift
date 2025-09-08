//
//  CreditInfoViewModel.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/9/8.
//

import SwiftUI

class CreditInfoViewModel: ObservableObject {
    
    @Published var deviceCode: String = ""
    
    
    func credit() {
        print("====\(deviceCode)")
    }
}
