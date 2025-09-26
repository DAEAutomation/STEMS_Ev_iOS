//
//  BindingViewModel.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/9/8.
//

import SwiftUI

class BindingViewModel: ObservableObject {
    
    @Published var deviceCode: String = ""
    
    private let authManager = AuthenticationManager.shared
    
    func fetchChargerInfo() {
        if deviceCode.isEmpty {
            
        }else{
            let aToken:String = authManager.getAccessToken() ?? ""
            let aEmail:String = authManager.getUserName() ?? ""
            
            NetworkController.shared.fetchChargerInfo(accessToken: aToken, email: aEmail , deviceCode: deviceCode) { result, message, bindingData in
                if result == true {
                    print("+++\(message)")
                }else{
                    print("+++>>\(bindingData?.error_code)")
                }
            }
        }
    }
    
    func bindDevice(deviceCode:String) {
        print(">>>>\(deviceCode)")
        
        
        
    }
    
    func bindDevice(pairingCode:String) {
        print(">>>>\(pairingCode)")
    }
}
