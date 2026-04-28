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
    @Published var isCheckingAuth = true  // 新增這個
    @Published var authorizationStatus: UNAuthorizationStatus = .notDetermined
    private let authManager = AuthenticationManager.shared
    
    init() {
       
    }
    
    func checkRefreshToken() async {
        let refreshToken = authManager.getRefreshToken() ?? ""
        let accessToken = authManager.getAccessToken() ?? ""
        let email = authManager.getUserName() ?? ""
        
        let refreshSuccess = await TokenManager.shared.refreshTokenIfNeeded(aToken: accessToken, rToken: refreshToken, aEmail: email)
        await MainActor.run {
            isLoggedIn = refreshSuccess
            isCheckingAuth = false  // 檢查完成
        }
        //重置選擇裝置flag(每次啟動時)
//        UserDefaults.EvInfo.save(value: false, forKey: .E11)
    }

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
    
    
    func checkNotificationPermission() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                self.authorizationStatus = settings.authorizationStatus
            }
        }
    }
    
    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            DispatchQueue.main.async {
                self.checkNotificationPermission()
            }
        }
    }
}
