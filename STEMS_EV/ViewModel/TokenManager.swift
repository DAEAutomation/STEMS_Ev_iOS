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
        print("Email = \(aEmail)   aToken = \(aToken)")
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
}
