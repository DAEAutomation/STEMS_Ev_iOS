//
//  STEMS_EVApp.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/7/23.
//

import SwiftUI

@main
struct STEMS_EVApp: App {
    @StateObject private var session = SessionManager()

    var body: some Scene {
        WindowGroup {
            LoginView()
                .environmentObject(session)
        }
    }
}
