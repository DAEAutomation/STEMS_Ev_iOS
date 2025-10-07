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
    
    @State private var showSplash = true
    var body: some Scene {
        WindowGroup {
            if showSplash {
                SplashScreenView()
                    .task {
                        // 同時執行兩個任務
                        async let authCheck: () = session.checkRefreshToken()
                        async let minDelay: () = Task.sleep(nanoseconds: 4_000_000_000)
                        
                        // 等待兩者都完成
                        _ = try? await (authCheck, minDelay)
                        
                        // 然後才關閉啟動畫面
                        withAnimation(.easeOut(duration: 0.5)) {
                            showSplash = false
                        }
                    }
            } else {
                Group {
                    if session.isLoggedIn {
                        MainTabView()
                            .environmentObject(session)
                    } else {
                        LoginView()
                            .environmentObject(session)
                    }
                }
                .transition(.opacity)
            }
        }
    }
}
