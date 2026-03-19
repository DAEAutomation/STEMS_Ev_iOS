//
//  ReservationViewModel.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/3/18.
//

import SwiftUI
import MBProgressHUD

class ReservationViewModel: ObservableObject {
    
    private let authManager = AuthenticationManager.shared
    
    
    @MainActor
    func fetchMyParkingSpaceList() async -> (isSuccess: Bool, message: String, isLogout: Bool, myParkingSpaceData: MyParkingSpaceData?) {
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
        let firstResult = await performMyParkingSpaceListRequest(accessToken: aToken, email: aEmail)
        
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
            
            let retryResult = await performMyParkingSpaceListRequest(accessToken: newAccessToken, email: aEmail)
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
    
    @MainActor
    func fetchMyReservationList() async -> (isSuccess: Bool, message: String, isLogout: Bool, reservationListData: ReservationListData?) {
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
        let firstResult = await performMyReservationListRequest(accessToken: aToken, email: aEmail)
        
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
            
            let retryResult = await performMyReservationListRequest(accessToken: newAccessToken, email: aEmail)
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
    
    //MARK: - Perform
    
    // My Parking Space
    
    private func performMyParkingSpaceListRequest(accessToken: String, email: String) async -> MyParkingSpaceResult {
        do {
            let success = try await NetworkController.shared.myParkingSpaceList(accessToken: accessToken, email: email)
            if success.result == true {
                return MyParkingSpaceResult(status: .success, data: success.data)
            } else {
                // 檢查是否為 token 過期錯誤
                if let errorCode = success.data?.error_code, errorCode == 440 {
                    return MyParkingSpaceResult(status: .tokenExpired, data: nil)
                }
                let errorMessage = success.message ?? "請求失敗"
                return MyParkingSpaceResult(status: .failure(errorMessage), data: nil)
            }
            
        } catch {
            return MyParkingSpaceResult(status: .failure(error.localizedDescription), data: nil)
        }
    }
    
    // My Reservation List
    
    private func performMyReservationListRequest(accessToken: String, email: String) async -> ReservationListResult {
        do {
            let success = try await NetworkController.shared.myReservationList(accessToken: accessToken, email: email)
            if success.result == true {
                return ReservationListResult(status: .success, data: success.data)
            } else {
                // 檢查是否為 token 過期錯誤
                if let errorCode = success.data?.error_code, errorCode == 440 {
                    return ReservationListResult(status: .tokenExpired, data: nil)
                }
                let errorMessage = success.message ?? "請求失敗"
                return ReservationListResult(status: .failure(errorMessage), data: nil)
            }
            
        } catch {
            return ReservationListResult(status: .failure(error.localizedDescription), data: nil)
        }
    }
}
