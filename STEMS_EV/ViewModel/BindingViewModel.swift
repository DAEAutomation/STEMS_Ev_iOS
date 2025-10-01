//
//  BindingViewModel.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/9/8.
//

import SwiftUI
import MBProgressHUD

class BindingViewModel: ObservableObject {
    
    @Published var deviceCode: String = ""
    @Published var chargerID: Int = 0
    
    private let authManager = AuthenticationManager.shared
    
    
    @MainActor
    func fetchChargerInfo() async -> (isSuccess: Bool, message: String, isLogout: Bool, chargerData: ChargerInfoData?) {
        if deviceCode.isEmpty {
            return(false, "EnterChargerNumber".localized(), false, nil)
        }else{
            let rToken:String = authManager.getRefreshToken() ?? ""
            // 檢查必要的認證資訊
            guard let aToken = authManager.getAccessToken(),
                  let aEmail = authManager.getUserName() else {
                return (false, "請重新登入", true, nil)
            }
            
            MBProgressHUD.showWait()
            defer { MBProgressHUD.clearHUD() } // 確保函數結束時一定會執行
            print("email = \(aEmail)  -- token = \(aToken)")
            // 第一次嘗試請求
            let firstResult = await performChargerInfoRequest(accessToken: aToken, email: aEmail)
            
            switch firstResult.status {
            case .success:

                let pairEnable: Bool = firstResult.data?.pair_enable ?? false
                chargerID = firstResult.data?.charger_id ?? 0
                
                return (true, "", false, firstResult.data)
                
            case .tokenExpired:
                // Token 過期，嘗試刷新
                let refreshSuccess = await TokenManager.shared.refreshTokenIfNeeded(aToken: aToken, rToken: rToken, aEmail: aEmail)
                guard refreshSuccess else {
                    return (false, "請重新登入", true, nil)
                }
                
                // 使用新的 token 重新請求
                guard let newAccessToken = authManager.getAccessToken() else {
                    return (false, "請重新登入", true, nil)
                }
                
                let retryResult = await performChargerInfoRequest(accessToken: newAccessToken, email: aEmail)
                switch retryResult.status {
                case .success:


                    let pairEnable: Bool = retryResult.data?.pair_enable ?? false
                    chargerID = retryResult.data?.charger_id ?? 0
                    return (true, "", false, retryResult.data)
                case .tokenExpired:
                    return (false, "請重新登入", true, nil)
                case .failure(let message):
                    return (false, message, false, nil)
                }
                
            case .failure(let message):
                return (false, message, false, nil)
            }
        }
    }

    @MainActor
    func bindDevice() async -> (isSuccess: Bool, message: String, isLogout: Bool) {
        if deviceCode.isEmpty {
            return(false, "EnterChargerNumber".localized(), false)
        }else{
            let rToken:String = authManager.getRefreshToken() ?? ""
            // 檢查必要的認證資訊
            guard let aToken = authManager.getAccessToken(),
                  let aEmail = authManager.getUserName() else {
                return (false, "請重新登入", true)
            }
            
            let memberID:Int = UserDefaults.EvInfo.intValue(for: .E6) ?? 0
            if memberID == 0 {
                return (false, "請重新登入", true)
            }
            
            MBProgressHUD.showWait()
            defer { MBProgressHUD.clearHUD() } // 確保函數結束時一定會執行
            
            // 第一次嘗試請求
            let firstResult = await performBindCharger(accessToken: aToken, email: aEmail, memberID: memberID)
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
                
                let retryResult = await performBindCharger(accessToken: newAccessToken, email: aEmail, memberID: memberID)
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
    }
    
    @MainActor
    func bindDevice(pairingCode:String) async -> (isSuccess: Bool, message: String, isLogout: Bool) {
        print(">>>>\(pairingCode)")
        
        if deviceCode.isEmpty {
            return(false, "EnterChargerNumber".localized(), false)
        }else{
            let rToken:String = authManager.getRefreshToken() ?? ""
            // 檢查必要的認證資訊
            guard let aToken = authManager.getAccessToken(),
                  let aEmail = authManager.getUserName() else {
                return (false, "請重新登入", true)
            }
            
            let memberID:Int = UserDefaults.EvInfo.intValue(for: .E6) ?? 0
            if memberID == 0 {
                return (false, "請重新登入", true)
            }
            
            MBProgressHUD.showWait()
            defer { MBProgressHUD.clearHUD() } // 確保函數結束時一定會執行
            
            // 第一次嘗試請求
            let firstResult = await performBindChargerByCaptcha(accessToken: aToken, email: aEmail, memberID: memberID, captchaCode: pairingCode)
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
                
                let retryResult = await performBindChargerByCaptcha(accessToken: newAccessToken, email: aEmail, memberID: memberID, captchaCode: pairingCode)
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
    }
    
    
    @MainActor
    func unBindDevice(deviceCode:String, chargerID:Int) async -> (isSuccess: Bool, message: String, isLogout: Bool) {
        if deviceCode.isEmpty {
            return(false, "".localized(), false)
        }else{
            let rToken:String = authManager.getRefreshToken() ?? ""
            // 檢查必要的認證資訊
            guard let aToken = authManager.getAccessToken(),
                  let aEmail = authManager.getUserName() else {
                return (false, "請重新登入", true)
            }
            
            let memberID:Int = UserDefaults.EvInfo.intValue(for: .E6) ?? 0
            if memberID == 0 {
                return (false, "請重新登入", true)
            }
            
            MBProgressHUD.showWait()
            defer { MBProgressHUD.clearHUD() } // 確保函數結束時一定會執行
            
            // 第一次嘗試請求
            let firstResult = await performUnBindCharger(accessToken: aToken, email: aEmail, memberID: memberID, deviceCode: deviceCode, chargerID: chargerID)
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
                
                let retryResult = await performUnBindCharger(accessToken: newAccessToken, email: aEmail, memberID: memberID, deviceCode: deviceCode, chargerID: chargerID)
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
    }
    

    // MARK: - private：執行單次請求
    
    // Charger Info
    private func performChargerInfoRequest(accessToken: String, email: String) async -> ChargerInfoResult {
        do {
            let success = try await NetworkController.shared.fetchChargerInfo(accessToken: accessToken, email: email, deviceCode: deviceCode)
            if success.result == true {
                return ChargerInfoResult(status: .success, data: success.data)
            } else {
                // 檢查是否為 token 過期錯誤
                if let errorCode = success.data?.error_code, errorCode == 440 {
                    return ChargerInfoResult(status: .tokenExpired, data: nil)
                }
                let errorMessage = success.message ?? "請求失敗"
                return ChargerInfoResult(status: .failure(errorMessage), data: nil)
            }
            
        } catch {
            return ChargerInfoResult(status: .failure(error.localizedDescription), data: nil)
        }
    }
    
    // 綁定裝置-無配對碼
    private func performBindCharger(accessToken: String, email: String, memberID: Int) async -> BindingResult {
        do {
            let success = try await NetworkController.shared.bindCharger(accessToken: accessToken, email: email, memberID: memberID, deviceCode: deviceCode, chargerID: chargerID)
            if success.result == true {
                return BindingResult(status: .success, data: success.data)
            }else {
                // 檢查是否為 token 過期錯誤
                if let errorCode = success.data?.error_code, errorCode == 440 {
                    return BindingResult(status: .tokenExpired, data: nil)
                }
                let errorMessage = success.message ?? "請求失敗"
                return BindingResult(status: .failure(errorMessage), data: nil)
            }
        } catch {
            return BindingResult(status: .failure(error.localizedDescription), data: nil)
        }
    }
    
    // 綁定裝置-有配對碼
    private func performBindChargerByCaptcha(accessToken: String, email: String, memberID: Int, captchaCode: String) async -> BindingResult {
        do {
            let success = try await NetworkController.shared.bindChargerByCaptcha(accessToken: accessToken, email: email, memberID: memberID, deviceCode: deviceCode, chargerID: chargerID, pairCaptcha: captchaCode)
            if success.result == true {
                return BindingResult(status: .success, data: success.data)
            }else {
                // 檢查是否為 token 過期錯誤
                if let errorCode = success.data?.error_code, errorCode == 440 {
                    return BindingResult(status: .tokenExpired, data: nil)
                }
                let errorMessage = success.message ?? "請求失敗"
                return BindingResult(status: .failure(errorMessage), data: nil)
            }
        } catch {
            return BindingResult(status: .failure(error.localizedDescription), data: nil)
        }
    }
    
    // 解除綁定
    private func performUnBindCharger(accessToken: String, email: String, memberID: Int, deviceCode: String, chargerID: Int) async -> UnBindingResult {
        do {
            let success = try await NetworkController.shared.unbindCharger(accessToken: accessToken, email: email, memberID: memberID, deviceCode: deviceCode, chargerID: chargerID)
            if success.result == true {
                return UnBindingResult(status: .success, data: success)
            }else {
                // 檢查是否為 token 過期錯誤
                if let errorCode = success.data?.error_code, errorCode == 440 {
                    return UnBindingResult(status: .tokenExpired, data: nil)
                }
                let errorMessage = success.message ?? "請求失敗"
                return UnBindingResult(status: .failure(errorMessage), data: nil)
            }
        } catch {
            return UnBindingResult(status: .failure(error.localizedDescription), data: nil)
        }
    }
    
}
