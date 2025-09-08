//
//  SignInViewModel.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/9/4.
//

import SwiftUI

class SignInViewModel: ObservableObject {
    
    @Published var accountTf: String = ""
    @Published var pwTf: String = ""
    
   
    
    
    func signIn() {
        print(">>>>",accountTf)
    }
}
