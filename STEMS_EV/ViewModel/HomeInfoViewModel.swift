//
//  HomeInfoViewModel.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/9/25.
//

import SwiftUI
import MBProgressHUD

class HomeInfoViewModel: ObservableObject {
    
    private let authManager = AuthenticationManager.shared
    
    func getAccountName() -> String {
        let name:String = UserDefaults.EvInfo.string(forKey: .E2) ?? ""
        let decyptName:String = EvAES.decryptText(value: name)
        return decyptName
    }
    
    func getInfo() {
        
        print(">> Home email = \(authManager.getUserName())")
        print(">> Home accessToken = \(authManager.getAccessToken())")
        print(">> Home refreshToken = \(authManager.getRefreshToken())")
    }
    
    @MainActor
    func electricityUsageData(aDeviceCode:String) async -> (isSuccess: Bool, message: String, isLogout: Bool, usageData: ElectricityData?) {
        let rToken:String = authManager.getRefreshToken() ?? ""
        // 檢查必要的認證資訊
        guard let aToken = authManager.getAccessToken(),
              let aEmail = authManager.getUserName() else {
            return (false, "請重新登入", true, nil)
        }

        MBProgressHUD.showWait()
        defer { MBProgressHUD.clearHUD() } // 確保函數結束時一定會執行
        
        // 第一次嘗試請求
        let firstResult = await performElectricityUsage(accessToken: aToken, email: aEmail, deviceCode: aDeviceCode)
        switch firstResult.status {
        case .success:
            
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
            
            let retryResult = await performElectricityUsage(accessToken: newAccessToken, email: aEmail, deviceCode: aDeviceCode)
            switch retryResult.status {
            case .success:
                
                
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
    
    
    //MARK: - private：執行單次請求
    
    private func performElectricityUsage(accessToken: String, email: String, deviceCode: String) async -> ElectricityResult {
        do {
            let success = try await NetworkController.shared.fetchElectricityUsage(accessToken: accessToken, email: email, deviceCode: deviceCode)
            if success.result == true {
                return ElectricityResult(status: .success, data: success.data)
            } else {
                // 檢查是否為 token 過期錯誤
                if let errorCode = success.data?.error_code, errorCode == 440 {
                    return ElectricityResult(status: .tokenExpired, data: nil)
                }
                let errorMessage = success.message ?? "請求失敗"
                return ElectricityResult(status: .failure(errorMessage), data: nil)
            }
            
        } catch {
            return ElectricityResult(status: .failure(error.localizedDescription), data: nil)
        }
    }
}
