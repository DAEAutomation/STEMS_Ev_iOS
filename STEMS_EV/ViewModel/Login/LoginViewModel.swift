//
//  LoginViewModel.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/7/23.
//

import SwiftUI

class LoginViewModel: ObservableObject {
    @Published var accountTf: String = ""
    @Published var pwTf: String = ""
    
   
    
    
    func signIn() {
        print(">>>>",accountTf)
    }
}
