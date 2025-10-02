//
//  HomeInfoViewModel.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/9/25.
//

import SwiftUI

class HomeInfoViewModel: ObservableObject {
    
    private let authManager = AuthenticationManager.shared
    
    func getAccountName() -> String {
        let name:String = UserDefaults.EvInfo.string(forKey: .E2) ?? ""
        let decyptName:String = EvAES.decryptText(value: name)
        return decyptName
    }
    
    func getInfo() {
        
        print(">> Home email = \(authManager.getUserName())")
        print(">> Home accessToken = \(authManager.getAccessToken())")
        print(">> Home refreshToken = \(authManager.getRefreshToken())")
    }
}
