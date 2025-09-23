//
//  SessionManager.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/9/10.
//

import SwiftUI

class SessionManager: ObservableObject {
    @Published var isLoggedIn = false
    @Published var isForgot = false

    func login() {
        isLoggedIn = true
    }

    func logout() {
        isLoggedIn = false
    }
    
    func forgot() {
        isForgot = true
    }
    
    func forgotBack() {
        isForgot = false
    }
}
