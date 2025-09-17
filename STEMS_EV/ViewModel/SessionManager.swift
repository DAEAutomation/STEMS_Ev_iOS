//
//  SessionManager.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/9/10.
//

import SwiftUI

class SessionManager: ObservableObject {
    @Published var isLoggedIn = false

    func login() {
        isLoggedIn = true
    }

    func logout() {
        isLoggedIn = false
    }
}
