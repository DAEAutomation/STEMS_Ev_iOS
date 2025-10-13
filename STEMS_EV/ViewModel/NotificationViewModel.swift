//
//  NotificationViewModel.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/10/9.
//
import SwiftUI
import MBProgressHUD

class NotificationViewModel: ObservableObject {
    
    private let authManager = AuthenticationManager.shared
    
    @MainActor
    func fetchNotification() async -> (isSuccess: Bool, message: String, isLogout: Bool, NotificationData: EvNotification?) {
        let rToken:String = authManager.getRefreshToken() ?? ""
        // 檢查必要的認證資訊
        guard let aToken = authManager.getAccessToken(),
              let aEmail = authManager.getUserName(),
              let aMemberID = UserDefaults.EvInfo.intValue(for: .E6) else {
            return (false, "請重新登入", true, nil)
        }
        
        MBProgressHUD.showWait()
        defer { MBProgressHUD.clearHUD() } // 確保函數結束時一定會執行

        // 第一次嘗試請求
        let firstResult = await performFetchNotification(accessToken: aToken, email: aEmail, memberID: aMemberID)
        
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
            
            let retryResult = await performFetchNotification(accessToken: newAccessToken, email: aEmail, memberID: aMemberID)
            switch retryResult.status {
            case .success:

                return (true, "", false,retryResult.data)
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
    
    private func performFetchNotification(accessToken: String, email: String, memberID: Int) async -> NotificationResult {
        do {
            let success = try await NetworkController.shared.fetchNotification(accessToken: accessToken, email: email, memberID: memberID)
            if success.result == true {
                return NotificationResult(status: .success, data: success)
            } else {
                // 檢查是否為 token 過期錯誤
                if let errorCode = success.errorCode, errorCode == 440 {
                    return NotificationResult(status: .tokenExpired, data: nil)
                }
                let errorMessage = success.message ?? "請求失敗"
                return NotificationResult(status: .failure(errorMessage), data: nil)
            }
            
        } catch {
            return NotificationResult(status: .failure(error.localizedDescription), data: nil)
        }
    }
}
