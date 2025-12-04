//
//  SettingViewModel.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/9/8.
//

import SwiftUI
import MBProgressHUD
import LocalAuthentication

class SettingViewModel: ObservableObject {
    
    @Published var accountNameTf: String = ""
    
    @Published var mailTf: String = ""
    
    @Published var newPwTf: String = ""
    @Published var confirmNewPwTf: String = ""
    
    @Published var checkPwTf: String = ""
    
    @Published var languageList:[LanguageData] = []
    @Published var currentSelectLanguageCode: String = ""
    
    
    private let authManager = AuthenticationManager.shared

    @MainActor
    func changeName() async -> (isSuccess: Bool, message: String, isLogout: Bool, errorTag: Int)  {
        if accountNameTf.isEmpty {
            return (false,"UsernameNotEntered".localized(),false,1)
        }else if accountNameTf.count > 20 {
            return(false,"UsernameMax20Chars".localized(),false,1)
        }else{
            let rToken:String = authManager.getRefreshToken() ?? ""
            // 檢查必要的認證資訊
            guard let aToken = authManager.getAccessToken(),
                  let aEmail = authManager.getUserName() else {
                return (false, "請重新登入", true,0)
            }

            MBProgressHUD.showWait()
            defer { MBProgressHUD.clearHUD() } // 確保函數結束時一定會執行
            
            // 第一次嘗試請求
            let firstResult = await performChangeName(accessToken: aToken, email: aEmail, aName: accountNameTf)
            switch firstResult.status {
            case .success:
                
                return (true, "", false,0)
                
            case .tokenExpired:
                // Token 過期，嘗試刷新
                let refreshSuccess = await TokenManager.shared.refreshTokenIfNeeded(aToken: aToken, rToken: rToken, aEmail: aEmail)
                guard refreshSuccess else {
                    return (false, "請重新登入", true,0)
                }
                
                // 使用新的 token 重新請求
                guard let newAccessToken = authManager.getAccessToken() else {
                    return (false, "請重新登入", true,0)
                }
                
                let retryResult = await performChangeName(accessToken: newAccessToken, email: aEmail, aName: accountNameTf)
                switch retryResult.status {
                case .success:
                    
                    
                    return (true, "", false,0)
                case .tokenExpired:
                    return (false, "請重新登入", true,0)
                case .failure(let message):
                    return (false, message, false,0)
                }
                
            case .failure(let message):
                return (false, message, false,0)
            }
        }
    }
    
    
    @MainActor
    func changePassword() async -> (isSuccess: Bool, message: String, isLogout: Bool, errorTag: Int)  {
        if newPwTf.isEmpty {
            return(false,"NewPasswordNotEntered".localized(),false,1)
        }else if newPwTf.count < 8 || newPwTf.count > 20 {
            return(false,"PasswordRule".localized(),false,1)
        }else if confirmNewPwTf.isEmpty {
            return(false,"ReenterNewPasswordNotEntered".localized(),false,2)
        }else{
            
            if !validateInput(newPwTf) {
                return(false,"PasswordRule".localized(),false,1)
            }else if newPwTf != confirmNewPwTf {
                return(false,"PasswordsDoNotMatch".localized(),false,2)
            }else{
                let rToken:String = authManager.getRefreshToken() ?? ""
                // 檢查必要的認證資訊
                guard let aToken = authManager.getAccessToken(),
                      let aEmail = authManager.getUserName() else {
                    return (false, "請重新登入", true,0)
                }

                MBProgressHUD.showWait()
                defer { MBProgressHUD.clearHUD() } // 確保函數結束時一定會執行
                
                // 第一次嘗試請求
                let firstResult = await performChangePassword(accessToken: aToken, email: aEmail, aPw: confirmNewPwTf)
                switch firstResult.status {
                case .success:
                    
                    authManager.saveCredentials(username: aEmail, password: confirmNewPwTf)
                    
                    return (true, "", false,0)
                    
                case .tokenExpired:
                    // Token 過期，嘗試刷新
                    let refreshSuccess = await TokenManager.shared.refreshTokenIfNeeded(aToken: aToken, rToken: rToken, aEmail: aEmail)
                    guard refreshSuccess else {
                        return (false, "請重新登入", true,0)
                    }
                    
                    // 使用新的 token 重新請求
                    guard let newAccessToken = authManager.getAccessToken() else {
                        return (false, "請重新登入", true,0)
                    }
                    
                    let retryResult = await performChangePassword(accessToken: newAccessToken, email: aEmail, aPw: confirmNewPwTf)
                    switch retryResult.status {
                    case .success:
                        authManager.saveCredentials(username: aEmail, password: confirmNewPwTf)
                        
                        return (true, "", false,0)
                    case .tokenExpired:
                        return (false, "請重新登入", true,0)
                    case .failure(let message):
                        return (false, message, false,0)
                    }
                    
                case .failure(let message):
                    return (false, message, false,0)
                }
            }
        }
    }
    
    
    @MainActor
    func pwAuthentication() async -> (isSuccess: Bool, message: String, isLogout: Bool, errorTag: Int)  {
        if checkPwTf.isEmpty {
            return (false,"PasswordNotEntered".localized(),false,1)
        }else{
            let rToken:String = authManager.getRefreshToken() ?? ""
            // 檢查必要的認證資訊
            guard let aToken = authManager.getAccessToken(),
                  let aEmail = authManager.getUserName() else {
                return (false, "請重新登入", true,0)
            }

            MBProgressHUD.showWait()
            defer { MBProgressHUD.clearHUD() } // 確保函數結束時一定會執行
            
            // 第一次嘗試請求
            let firstResult = await performPwAuthentication(accessToken: aToken, email: aEmail, aPw: checkPwTf)
            switch firstResult.status {
            case .success:
                
                return (true, "", false,0)
                
            case .tokenExpired:
                // Token 過期，嘗試刷新
                let refreshSuccess = await TokenManager.shared.refreshTokenIfNeeded(aToken: aToken, rToken: rToken, aEmail: aEmail)
                guard refreshSuccess else {
                    return (false, "請重新登入", true,0)
                }
                
                // 使用新的 token 重新請求
                guard let newAccessToken = authManager.getAccessToken() else {
                    return (false, "請重新登入", true,0)
                }
                
                let retryResult = await performPwAuthentication(accessToken: newAccessToken, email: aEmail, aPw: checkPwTf)
                switch retryResult.status {
                case .success:
                    
                    
                    return (true, "", false,0)
                case .tokenExpired:
                    return (false, "請重新登入", true,0)
                case .failure(let message):
                    return (false, message, false,0)
                }
                
            case .failure(let message):
                return (false, message, false,0)
            }
        }
    }
    
    @MainActor
    func deleteAccount() async -> (isSuccess: Bool, message: String, isLogout: Bool)  {
        let rToken:String = authManager.getRefreshToken() ?? ""
        // 檢查必要的認證資訊
        guard let aToken = authManager.getAccessToken(),
              let aEmail = authManager.getUserName() else {
            return (false, "請重新登入", true)
        }

        MBProgressHUD.showWait()
        defer { MBProgressHUD.clearHUD() } // 確保函數結束時一定會執行
        
        // 第一次嘗試請求
        let firstResult = await performDeleteAccount(accessToken: aToken, refreshToken: rToken, email: aEmail)
        switch firstResult.status {
        case .success:
            
            return (true, "", false)
            
        case .tokenExpired:
            // Token 過期，嘗試刷新
            let refreshSuccess = await TokenManager.shared.refreshTokenIfNeeded(aToken: aToken, rToken: rToken, aEmail: aEmail)
            guard refreshSuccess else {
                return (false, "請重新登入", true)
            }
            
            // 使用新的 token 重新請求
            guard let newAccessToken = authManager.getAccessToken() else {
                return (false, "請重新登入", true)
            }
            
            let retryResult = await performDeleteAccount(accessToken: newAccessToken, refreshToken: rToken, email: aEmail)
            switch retryResult.status {
            case .success:
                
                
                return (true, "", false)
            case .tokenExpired:
                return (false, "請重新登入", true)
            case .failure(let message):
                return (false, message, false)
            }
            
        case .failure(let message):
            return (false, message, false)
        }
    }
    
    @MainActor
    func pwAuthenticationByBiometrics() async -> (isSuccess: Bool, message: String, isLogout: Bool)  {
        let rToken:String = authManager.getRefreshToken() ?? ""
        // 檢查必要的認證資訊
        guard let aToken = authManager.getAccessToken(),
              let aEmail = authManager.getUserName(),let aPw = authManager.getPassword() else {
            return (false, "請重新登入", true)
        }

        MBProgressHUD.showWait()
        defer { MBProgressHUD.clearHUD() } // 確保函數結束時一定會執行
        
        // 第一次嘗試請求
        let firstResult = await performPwAuthentication(accessToken: aToken, email: aEmail, aPw: aPw)
        switch firstResult.status {
        case .success:
            
            return (true, "", false)
            
        case .tokenExpired:
            // Token 過期，嘗試刷新
            let refreshSuccess = await TokenManager.shared.refreshTokenIfNeeded(aToken: aToken, rToken: rToken, aEmail: aEmail)
            guard refreshSuccess else {
                return (false, "請重新登入", true)
            }
            
            // 使用新的 token 重新請求
            guard let newAccessToken = authManager.getAccessToken() else {
                return (false, "請重新登入", true)
            }
            
            let retryResult = await performPwAuthentication(accessToken: newAccessToken, email: aEmail, aPw: aPw)
            switch retryResult.status {
            case .success:
                
                
                return (true, "", false)
            case .tokenExpired:
                return (false, "請重新登入", true)
            case .failure(let message):
                return (false, message, false)
            }
            
        case .failure(let message):
            return (false, message, false)
        }
    }
    
    func getAccountName() -> String {
        let name:String = UserDefaults.EvInfo.string(forKey: .E2) ?? ""
        let decyptName:String = EvAES.decryptText(value: name)
        return decyptName
    }
    
    func getEmail() -> String {
        let email = authManager.getUserName()
        return email ?? ""
    }
    
    func saveAccountName(aName:String) {
        if aName.isEmpty == false {
            let encryptUserName = EvAES.encryptText(value: aName)
            UserDefaults.EvInfo.save(value: encryptUserName, forKey: .E2)
        }
    }
    
    func saveFaceIDLoginFlag(value: Bool) {
        UserDefaults.EvInfo.save(value: value, forKey: .E10)
    }
    
    func checkFaceIDLogin(value: Bool) -> String {
        var message:String = ""
        let localAuthContext = LAContext()
        var authError: NSError?
        if localAuthContext.canEvaluatePolicy(LAPolicy.deviceOwnerAuthenticationWithBiometrics, error: &authError) {
            if value == true {
                message = "EnableTouchFaceIDLogin"
            }else{
                message = "DisableTouchFaceIDLogin"
            }
        }else{
            if value == true {
                message = "BiometricNotSupportedOrDisabled"
            }else{
                message = "DisableTouchFaceIDLogin"
            }
            
        }
        return message
    }
    
    func getLanguageList() {
        
        languageList = [LanguageData(languageCode: "zh_TW",displayName: "LanguageChineseTraditional".localized(),isSelected: false)]
    }
    
    func getCurrentLanguageCode() {
        let code = UserDefaults.EvInfo.string(forKey: .E13) ?? ""
        if code == "" {
            if (Locale.current.language.languageCode?.identifier) != nil {
                currentSelectLanguageCode = Locale.current.identifier
                UserDefaults.EvInfo.save(value: currentSelectLanguageCode, forKey: .E13)
            }
        }else{
            currentSelectLanguageCode = code
        }
    }
    
    func setLanguage() {
        
    }
    
    // 從底線格式轉換
    func normalizeLanguageCode(_ code: String) -> String {
        switch code {
        case "zh_TW", "zh_HK", "zh_MO", "zh-TW", "zh-HK":
            return "zh-Hant"
        case "zh_CN", "zh_SG", "zh-CN", "zh-SG":
            return "zh-Hans"
        case let c where c.hasPrefix("en"):
            return "en"
        case let c where c.hasPrefix("ja"):
            return "ja"
        default:
            // 移除地區代碼，只保留語言
            return code.components(separatedBy: CharacterSet(charactersIn: "_-")).first ?? code
        }
    }
    
    
    func logout() async {
        let aRtoken = authManager.getRefreshToken() ?? ""
        let aEmail = authManager.getUserName() ?? ""
        _ = await TokenManager.shared.performLogout(rToken: aRtoken, aEmail: aEmail)
    }
    
    // MARK: - private：執行單次請求

    //更改姓名
    private func performChangeName(accessToken: String, email: String, aName: String) async -> ConfigResult {
        do {
            let success = try await NetworkController.shared.changeName(accessToken: accessToken, email: email, aName: aName)
            if success.result == true {
                return ConfigResult(status: .success, data: success.data)
            }else {
                // 檢查是否為 token 過期錯誤
                if let errorCode = success.data?.error_code, errorCode == 440 {
                    return ConfigResult(status: .tokenExpired, data: nil)
                }
                let errorMessage = success.message ?? "請求失敗"
                return ConfigResult(status: .failure(errorMessage), data: nil)
            }
        } catch {
            return ConfigResult(status: .failure(error.localizedDescription), data: nil)
        }
    }

    //更改密碼
    private func performChangePassword(accessToken: String, email: String, aPw: String) async -> ConfigResult {
        do {
            let success = try await NetworkController.shared.changePassword(accessToken: accessToken, email: email, aPw: aPw)
            if success.result == true {
                return ConfigResult(status: .success, data: success.data)
            }else {
                // 檢查是否為 token 過期錯誤
                if let errorCode = success.data?.error_code, errorCode == 440 {
                    return ConfigResult(status: .tokenExpired, data: nil)
                }
                let errorMessage = success.message ?? "請求失敗"
                return ConfigResult(status: .failure(errorMessage), data: nil)
            }
        } catch {
            return ConfigResult(status: .failure(error.localizedDescription), data: nil)
        }
    }
    
    //密碼驗證
    private func performPwAuthentication(accessToken: String, email: String, aPw: String) async -> ConfigResult {
        do {
            let success = try await NetworkController.shared.pwAuthentication(accessToken: accessToken, email: email, aPw: aPw)
            if success.result == true {
                return ConfigResult(status: .success, data: success.data)
            }else{
                // 檢查是否為 token 過期錯誤
                if let errorCode = success.data?.error_code, errorCode == 440 {
                    return ConfigResult(status: .tokenExpired, data: nil)
                }
                let errorMessage = success.message ?? "請求失敗"
                return ConfigResult(status: .failure(errorMessage), data: nil)
            }
        }catch {
            return ConfigResult(status: .failure(error.localizedDescription), data: nil)
        }
    }
    
    //刪除帳號
    private func performDeleteAccount(accessToken: String, refreshToken:String, email: String) async -> ConfigResult {
        do {
            let success = try await NetworkController.shared.deleteAccount(aToken: accessToken, rToken: refreshToken, aEmail: email)
            if success.result == true {
                return ConfigResult(status: .success, data: success.data)
            }else{
                // 檢查是否為 token 過期錯誤
                if let errorCode = success.data?.error_code, errorCode == 440 {
                    return ConfigResult(status: .tokenExpired, data: nil)
                }
                let errorMessage = success.message ?? "請求失敗"
                return ConfigResult(status: .failure(errorMessage), data: nil)
            }
        }catch{
            return ConfigResult(status: .failure(error.localizedDescription), data: nil)
        }
    }

}
