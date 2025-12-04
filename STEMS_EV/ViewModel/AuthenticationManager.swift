//
//  AuthenticationManager.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/9/25.
//

import SwiftUI
import KeychainSwift

// MARK: - 認證管理器 (使用 KeychainSwift)
class AuthenticationManager: ObservableObject {
    static let shared = AuthenticationManager()
    
    
    private let keychain = KeychainSwift()
    
    // Keychain 鍵值常數
    private let usernameKey = "saved_username"
    private let passwordKey = "saved_password"
    private let accessTokenKey = "access_token"
    private let refreshTokenKey = "refresh_token"
    private let mqttUserNameKey = "mqtt_username"
    private let mqttPasswordKey = "mqtt_password"
    
    init() {
        // 設定 Keychain 存取群組 (可選)
        // keychain.accessGroup = "your.app.bundle.id"
        
        // 設定同步到 iCloud Keychain (可選)
        keychain.synchronizable = false
        
    }
    
    // MARK: - 儲存使用者憑證
    func saveCredentials(username: String, password: String){
        keychain.set(username, forKey: usernameKey)
        keychain.set(password, forKey: passwordKey)
    }
    
    // MARK: - 讀取 username
    func getUserName() -> String? {
        return keychain.get(usernameKey)
    }
    
    // MARK: - 讀取 password
    func getPassword() -> String? {
        return keychain.get(passwordKey)
    }
    
    // MARK: - 驗證儲存的密碼
    func validateSavedPassword(_ inputPassword: String) -> Bool {
        guard let savedPassword = keychain.get(passwordKey) else {
            return false
        }
        return inputPassword == savedPassword
    }
    
    // MARK: - 儲存 Token
    func saveTokens(accessToken: String, refreshToken: String) {
        keychain.set(accessToken, forKey: accessTokenKey)
        keychain.set(refreshToken, forKey: refreshTokenKey)
    }
    
    func saveAccessTokens(accessToken: String) {
        keychain.set(accessToken, forKey: accessTokenKey)
    }
    
    // MARK: - 讀取 Access Token
    func getAccessToken() -> String? {
        return keychain.get(accessTokenKey)
    }
    
    // MARK: - 讀取 Refresh Token
    func getRefreshToken() -> String? {
        return keychain.get(refreshTokenKey)
    }
    
    // MARK: - 儲存Mqtt使用者憑證
    func saveMqttCredentials(username: String, password: String) {
        keychain.set(username, forKey: mqttUserNameKey)
        keychain.set(password, forKey: mqttPasswordKey)
    }
    
    // MARK: - 讀取 Mqtt Username
    func getMqttUserName() -> String? {
        return keychain.get(mqttUserNameKey)
    }
    
    // MARK: - 讀取 Mqtt Passwork
    func getMqttPassword() -> String? {
        return keychain.get(mqttPasswordKey)
    }
    
    
    // MARK: - 登出並清除所有資料
    func logout() {
        keychain.delete(usernameKey)
        keychain.delete(passwordKey)
        keychain.delete(accessTokenKey)
        keychain.delete(refreshTokenKey)
    }
    
    // MARK: - 清除密碼但保留使用者名稱
    func clearPassword() {
        keychain.delete(passwordKey)
    }
    
    // MARK: - 更新 Access Token
    func updateAccessToken(_ newToken: String) -> Bool {
        return keychain.set(newToken, forKey: accessTokenKey)
    }
    
    // MARK: - 清除所有 Keychain 資料
    func clearAllKeychainData() -> Bool {
        return keychain.clear()
    }
    
    // MARK: - 清除所有 Token 資料
    func clearAllTokenData() {
        keychain.delete(accessTokenKey)
        keychain.delete(refreshTokenKey)
    }
    
    // MARK: - 檢查特定 key 是否存在
    func hasCredentials() -> Bool {
        return keychain.get(usernameKey) != nil && keychain.get(passwordKey) != nil
    }
    
    // MARK: - 使用 Touch ID / Face ID 保護 (需要額外設定)
    func saveSecureCredentials(username: String, password: String) -> Bool {
        keychain.accessGroup = nil // 重置存取群組
        
        // 設定需要生物識別驗證
        keychain.set(username, forKey: usernameKey, withAccess: .accessibleWhenUnlockedThisDeviceOnly)
        
        // 密碼使用更高安全性設定
        return keychain.set(password, forKey: passwordKey, withAccess: .accessibleWhenPasscodeSetThisDeviceOnly)
    }
}
