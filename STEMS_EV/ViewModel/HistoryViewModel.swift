//
//  HistoryViewModel.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/3/4.
//

import SwiftUI
import MBProgressHUD

class HistoryViewModel: ObservableObject {
    
    private let authManager = AuthenticationManager.shared
    
    @MainActor
    func fetchChargingHistory(aDeviceCode:String) async -> (isSuccess: Bool, message: String, isLogout: Bool, chargingHistoryData: ChargingHistoryData?) {
        if aDeviceCode.isEmpty {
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
            let firstResult = await performChargingHistoryRequest(accessToken: aToken, email: aEmail, deviceCode: aDeviceCode)
            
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
                
                let retryResult = await performChargingHistoryRequest(accessToken: newAccessToken, email: aEmail, deviceCode: aDeviceCode)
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
    }
    
    @MainActor
    func fetchTopUpHistory(aDeviceCode:String) async -> (isSuccess: Bool, message: String, isLogout: Bool, topUpHistoryData: TopUpHistoryData?) {
        if aDeviceCode.isEmpty {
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
            let firstResult = await performTopUpHistoryRequest(accessToken: aToken, email: aEmail, deviceCode: aDeviceCode)
            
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
                
                let retryResult = await performTopUpHistoryRequest(accessToken: newAccessToken, email: aEmail, deviceCode: aDeviceCode)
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
    }
    
    @MainActor
    func fetchUseHistory(aDeviceCode:String, bedinDate:String, endDate:String) async -> (isSuccess: Bool, message: String, isLogout: Bool, useHistoryData: UseHistoryData?) {
        if aDeviceCode.isEmpty {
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
            let firstResult = await performUseHistoryRequest(accessToken: aToken, email: aEmail, deviceCode: aDeviceCode, beginDate: bedinDate, endDate: endDate)
            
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
                
                let retryResult = await performUseHistoryRequest(accessToken: newAccessToken, email: aEmail, deviceCode: aDeviceCode, beginDate: bedinDate, endDate: endDate)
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
    }
    
    @MainActor
    func fetchUseSummaryHistory(aDeviceCode:String) async -> (isSuccess: Bool, message: String, isLogout: Bool, summaryData: SummaryData?) {
        if aDeviceCode.isEmpty {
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
            let firstResult = await performUseSummaryHistoryRequest(accessToken: aToken, email: aEmail, deviceCode: aDeviceCode)
            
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
                
                let retryResult = await performUseSummaryHistoryRequest(accessToken: newAccessToken, email: aEmail, deviceCode: aDeviceCode)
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
    }
    
    
    // MARK: - private：執行單次請求
    
    // Charging History
    
    private func performChargingHistoryRequest(accessToken: String, email: String, deviceCode: String) async -> ChargingHistoryResult {
        do {
            let success = try await NetworkController.shared.chargingHistory(accessToken: accessToken, email: email, deviceCode: deviceCode)
            if success.result == true {
                return ChargingHistoryResult(status: .success, data: success.data)
            } else {
                // 檢查是否為 token 過期錯誤
                if let errorCode = success.data?.error_code, errorCode == 440 {
                    return ChargingHistoryResult(status: .tokenExpired, data: nil)
                }
                let errorMessage = success.message ?? "請求失敗"
                return ChargingHistoryResult(status: .failure(errorMessage), data: nil)
            }
            
        } catch {
            return ChargingHistoryResult(status: .failure(error.localizedDescription), data: nil)
        }
    }
    
    // TopUp History
    
    private func performTopUpHistoryRequest(accessToken: String, email: String, deviceCode: String) async -> TopUpHistoryResult {
        do {
            let success = try await NetworkController.shared.topUpHistory(accessToken: accessToken, email: email, deviceCode: deviceCode)
            if success.result == true {
                return TopUpHistoryResult(status: .success, data: success.data)
            } else {
                // 檢查是否為 token 過期錯誤
                if let errorCode = success.data?.error_code, errorCode == 440 {
                    return TopUpHistoryResult(status: .tokenExpired, data: nil)
                }
                let errorMessage = success.message ?? "請求失敗"
                return TopUpHistoryResult(status: .failure(errorMessage), data: nil)
            }
            
        } catch {
            return TopUpHistoryResult(status: .failure(error.localizedDescription), data: nil)
        }
    }
    
    // Use History
    
    private func performUseHistoryRequest(accessToken: String, email: String, deviceCode: String, beginDate:String, endDate:String) async -> UseHistoryResult {
        do {
            let success = try await NetworkController.shared.useHistory(accessToken: accessToken, email: email, deviceCode: deviceCode, beginDate: beginDate, endDate: endDate)
            if success.result == true {
                return UseHistoryResult(status: .success, data: success.data)
            } else {
                // 檢查是否為 token 過期錯誤
                if let errorCode = success.data?.error_code, errorCode == 440 {
                    return UseHistoryResult(status: .tokenExpired, data: nil)
                }
                let errorMessage = success.message ?? "請求失敗"
                return UseHistoryResult(status: .failure(errorMessage), data: nil)
            }
            
        } catch {
            return UseHistoryResult(status: .failure(error.localizedDescription), data: nil)
        }
    }
    
    // Use Summary
    
    private func performUseSummaryHistoryRequest(accessToken: String, email: String, deviceCode: String) async -> UseSummaryHistoryResult {
        do {
            let success = try await NetworkController.shared.useSummaryHistory(accessToken: accessToken, email: email, deviceCode: deviceCode)
            if success.result == true {
                return UseSummaryHistoryResult(status: .success, data: success.data)
            } else {
                // 檢查是否為 token 過期錯誤
                if let errorCode = success.data?.error_code, errorCode == 440 {
                    return UseSummaryHistoryResult(status: .tokenExpired, data: nil)
                }
                let errorMessage = success.message ?? "請求失敗"
                return UseSummaryHistoryResult(status: .failure(errorMessage), data: nil)
            }
            
        } catch {
            return UseSummaryHistoryResult(status: .failure(error.localizedDescription), data: nil)
        }
    }
    
}
