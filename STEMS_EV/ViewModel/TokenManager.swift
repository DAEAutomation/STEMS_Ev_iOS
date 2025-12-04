//
//  TokenManager.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/9/30.
//

import SwiftUI

class TokenManager {
    
    static let shared = TokenManager()
    private let authManager = AuthenticationManager.shared
    
    private init() {}
    
    func refreshTokenIfNeeded(aToken:String, rToken:String, aEmail:String) async -> (Bool) {
        print("Email = \(aEmail)   aToken = \(aToken)   rtoken = \(rToken)")
        //刷新成功true 刷新失敗false
        do {
            let refreshSuccess = try await NetworkController.shared.refreshToken(aToken: aToken, rToken: rToken, aEmail: aEmail)
            if refreshSuccess.result == true {
                let access_token = refreshSuccess.data?.access_token ?? ""
                self.authManager.saveAccessTokens(accessToken: access_token)
                return true
            }else{
                return false
            }
        }catch {
            return false
        }
    }
    

    func performLogout(rToken:String, aEmail:String) async -> (Void) {
        //登出成功true 登出失敗false
        do {
            let logoutSuccess = try await NetworkController.shared.accountLogout(rToken: rToken, aEmail: aEmail)
            if logoutSuccess.result == true {
                self.authManager.clearAllTokenData()
                MqttManager.shared.disconnect()
            }
        }catch{
            self.authManager.clearAllTokenData()
            MqttManager.shared.disconnect()
        }
    }
}
