//
//  BindingViewModel.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/9/8.
//

import SwiftUI

class BindingViewModel: ObservableObject {
    
    @Published var deviceCode: String = ""
    
    func bindDevice(deviceCode:String) {
        print(">>>>\(deviceCode)")
    }
    
    func bindDevice(pairingCode:String) {
        print(">>>>\(pairingCode)")
    }
}
