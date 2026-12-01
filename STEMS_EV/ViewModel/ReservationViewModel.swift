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
    func fetchMyParkingSpaceByDeviceCode(aDeviceCode: String) async -> (isSuccess: Bool, message: String, isLogout: Bool, myParkingSpaceData: MyParkingSpaceData?) {
        if aDeviceCode.isEmpty {
            return(false, "車位查詢失敗:P1".localized(), false, nil)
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
            let firstResult = await performMyParkingSpaceByDeviceCodeRequest(accessToken: aToken, email: aEmail, deviceCode: aDeviceCode)
            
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
                
                let retryResult = await performMyParkingSpaceByDeviceCodeRequest(accessToken: newAccessToken, email: aEmail, deviceCode: aDeviceCode)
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
    
    @MainActor
    func fetchMyReservationList(aSpaceID:Int, showHUD: Bool = true) async -> (isSuccess: Bool, message: String, isLogout: Bool, reservationListData: ReservationListData?) {
        let rToken:String = authManager.getRefreshToken() ?? ""
        // 檢查必要的認證資訊
        guard let aToken = authManager.getAccessToken(),
              let aEmail = authManager.getUserName() else {
            return (false, "請重新登入", true, nil)
        }
        
        if showHUD { MBProgressHUD.showWait() }
        defer { if showHUD { MBProgressHUD.clearHUD() } } // 確保函數結束時一定會執行
        print("email = \(aEmail)  -- token = \(aToken)")
        // 第一次嘗試請求
        let firstResult = await performMyReservationListRequest(accessToken: aToken, email: aEmail, spaceID: aSpaceID)
        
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
            
            let retryResult = await performMyReservationListRequest(accessToken: newAccessToken, email: aEmail, spaceID: aSpaceID)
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
    func fetchAvailableDates(aSpaceID:Int) async -> (isSuccess: Bool, message: String, isLogout: Bool, availableDatesData: AvailableDatesData?) {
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
        let firstResult = await performAvailableDatesRequest(accessToken: aToken, email: aEmail, spaceID: aSpaceID)
        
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
            
            let retryResult = await performAvailableDatesRequest(accessToken: newAccessToken, email: aEmail, spaceID: aSpaceID)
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
    func fetchAvailableTimeSlot(aSpaceID:Int, selectDate:String, selectTime:String) async -> (isSuccess: Bool, message: String, isLogout: Bool, availableTimeSlotData: AvailableTimeSlotData?) {
        
        if selectDate.isEmpty || selectTime.isEmpty {
            return(false, "選擇日期不正確".localized(), false, nil)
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
            let firstResult = await performAvailableTimeSlotRequest(accessToken: aToken, email: aEmail, spaceID: aSpaceID, dateTime: selectDate, startTime: selectTime)
            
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
                
                let retryResult = await performAvailableTimeSlotRequest(accessToken: newAccessToken, email: aEmail, spaceID: aSpaceID, dateTime: selectDate, startTime: selectTime)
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
    func fetchCreateReservation(aSpaceID:Int, aStartDate:String, aEndDate:String, aStartTime:String, aEndTime:String) async -> (isSuccess: Bool, message: String, isLogout: Bool, createReservationData: CreateReservationData?) {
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
        let firstResult = await performCreateReservationRequest(accessToken: aToken, email: aEmail, spaceID: aSpaceID, startDate: aStartDate, endDate: aEndDate, startTime: aStartTime, endTime: aEndTime)
        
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
            
            let retryResult = await performCreateReservationRequest(accessToken: newAccessToken, email: aEmail, spaceID: aSpaceID, startDate: aStartDate, endDate: aEndDate, startTime: aStartTime, endTime: aEndTime)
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
    func fetchCancelReservation(aReservationId:Int) async -> (isSuccess: Bool, message: String, isLogout: Bool, cancelReservationData: CancelReservationData?) {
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
        let firstResult = await performCancelReservationRequest(accessToken: aToken, email: aEmail, reservationId: aReservationId)
        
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
            
            let retryResult = await performCancelReservationRequest(accessToken: newAccessToken, email: aEmail, reservationId: aReservationId)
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
    func fetchFeeEstimate(aSpaceID:Int, aStartDate:String, aStartTime:String, aEndTime:String) async -> (isSuccess: Bool, message: String, isLogout: Bool, feeEstimateData : FeeEstimateData?) {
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
        let firstResult = await performFeeEstimateRequest(accessToken: aToken, email: aEmail, spaceID: aSpaceID, startDate: aStartDate, startTime: aStartTime, endTime: aEndTime)
        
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
            
            let retryResult = await performFeeEstimateRequest(accessToken: newAccessToken, email: aEmail, spaceID: aSpaceID, startDate: aStartDate, startTime: aStartTime, endTime: aEndTime)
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
    func fetchInstantChargeOptions(aSpaceID:Int) async -> (isSuccess: Bool, message: String, isLogout: Bool, instantChargeOptionsData : InstantChargeOptionsData?) {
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
        let firstResult = await performInstantChargeOptionsRequest(accessToken: aToken, email: aEmail, spaceID: aSpaceID)
        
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
            
            let retryResult = await performInstantChargeOptionsRequest(accessToken: newAccessToken, email: aEmail, spaceID: aSpaceID)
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
    func fetchInstantCharge(aSpaceID:Int, aEndTime:String) async -> (isSuccess: Bool, message: String, isLogout: Bool, instantChargeData : InstantChargeData?) {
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
        let firstResult = await performInstantChargeRequest(accessToken: aToken, email: aEmail, spaceID: aSpaceID, endTime: aEndTime)
        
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
            
            let retryResult = await performInstantChargeRequest(accessToken: newAccessToken, email: aEmail, spaceID: aSpaceID, endTime: aEndTime)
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
    
    //黑名單檢查（是否被封鎖預約）
    
    func fetchBlacklistCheck() async -> (isSuccess: Bool, message: String, isLogout: Bool, blacklistData: BlacklistCheckData?) {
        let rToken:String = authManager.getRefreshToken() ?? ""
        // 檢查必要的認證資訊
        guard let aToken = authManager.getAccessToken(),
              let aEmail = authManager.getUserName() else {
            return (false, "請重新登入", true, nil)
        }
        
        MBProgressHUD.showWait()
        defer { MBProgressHUD.clearHUD() } // 確保函數結束時一定會執行
        
        // 第一次嘗試請求
        let firstResult = await performBlacklistCheckRequest(accessToken: aToken, email: aEmail)
        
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
            
            let retryResult = await performBlacklistCheckRequest(accessToken: newAccessToken, email: aEmail)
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
    
    private func performMyParkingSpaceByDeviceCodeRequest(accessToken: String, email: String, deviceCode: String) async -> MyParkingSpaceResult {
        do {
            let success = try await NetworkController.shared.myParkingSpaceByDeviceCode(accessToken: accessToken, email: email, deviceCode: deviceCode)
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
    
    private func performMyReservationListRequest(accessToken: String, email: String, spaceID: Int) async -> ReservationListResult {
        do {
            let success = try await NetworkController.shared.myReservationList(accessToken: accessToken, email: email, spaceID: spaceID)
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
    
    //可用日期
    private func performAvailableDatesRequest(accessToken: String, email: String, spaceID: Int) async -> AvailableDatesResult {
        do {
            let success = try await NetworkController.shared.availableDates(accessToken: accessToken, email: email, spaceID: spaceID)
            if success.result == true {
                return AvailableDatesResult(status: .success, data: success.data)
            } else {
                // 檢查是否為 token 過期錯誤
                if let errorCode = success.data?.error_code, errorCode == 440 {
                    return AvailableDatesResult(status: .tokenExpired, data: nil)
                }
                let errorMessage = success.message ?? "請求失敗"
                return AvailableDatesResult(status: .failure(errorMessage), data: nil)
            }
            
        } catch {
            return AvailableDatesResult(status: .failure(error.localizedDescription), data: nil)
        }
    }
    
    //可用時段
    private func performAvailableTimeSlotRequest(accessToken: String, email: String, spaceID: Int, dateTime: String, startTime: String) async -> AvailableTimeSlotResult {
        do {
            let success = try await NetworkController.shared.availableTimeSlot(accessToken: accessToken, email: email, spaceID: spaceID, dateTimeSt: dateTime, startTime: startTime)
            if success.result == true {
                return AvailableTimeSlotResult(status: .success, data: success.data)
            } else {
                // 檢查是否為 token 過期錯誤
                if let errorCode = success.data?.error_code, errorCode == 440 {
                    return AvailableTimeSlotResult(status: .tokenExpired, data: nil)
                }
                let errorMessage = success.message ?? "請求失敗"
                return AvailableTimeSlotResult(status: .failure(errorMessage), data: nil)
            }
            
        } catch {
            return AvailableTimeSlotResult(status: .failure(error.localizedDescription), data: nil)
        }
    }
    
    //建立預約
    private func performCreateReservationRequest(accessToken: String, email: String, spaceID: Int, startDate:String, endDate:String, startTime:String, endTime:String) async -> CreateReservationResult {
        do {
            let success = try await NetworkController.shared.createReservation(accessToken: accessToken, email: email, spaceID: spaceID, startDate: startDate, endDate: endDate, startTime: startTime, endTime: endTime)
            if success.result == true {
                return CreateReservationResult(status: .success, data: success.data)
            } else {
                // 檢查是否為 token 過期錯誤
                if let errorCode = success.data?.error_code, errorCode == 440 {
                    return CreateReservationResult(status: .tokenExpired, data: nil)
                }
                let errorMessage = success.message ?? "請求失敗"
                return CreateReservationResult(status: .failure(errorMessage), data: nil)
            }
            
        } catch {
            return CreateReservationResult(status: .failure(error.localizedDescription), data: nil)
        }
    }
    
    //取消預約
    private func performCancelReservationRequest(accessToken: String, email: String, reservationId: Int) async -> CancelReservationResult {
        do {
            let success = try await NetworkController.shared.cancelReservation(accessToken: accessToken, email: email, reservationId: reservationId)
            if success.result == true {
                return CancelReservationResult(status: .success, data: success.data)
            } else {
                // 檢查是否為 token 過期錯誤
                if let errorCode = success.data?.error_code, errorCode == 440 {
                    return CancelReservationResult(status: .tokenExpired, data: nil)
                }
                let errorMessage = success.message ?? "請求失敗"
                return CancelReservationResult(status: .failure(errorMessage), data: nil)
            }
            
        } catch {
            return CancelReservationResult(status: .failure(error.localizedDescription), data: nil)
        }
    }
    
    //費用預估
    
    private func performFeeEstimateRequest(accessToken: String, email: String, spaceID: Int, startDate:String, startTime:String, endTime:String) async -> FeeEstimateResult {
        do {
            let success = try await NetworkController.shared.feeEstimate(accessToken: accessToken, email: email, spaceID: spaceID, startDate: startDate, startTime: startTime, endTime: endTime)
            if success.result == true {
                return FeeEstimateResult(status: .success, data: success.data)
            } else {
                // 檢查是否為 token 過期錯誤
                if let errorCode = success.data?.error_code, errorCode == 440 {
                    return FeeEstimateResult(status: .tokenExpired, data: nil)
                }
                let errorMessage = success.message ?? "請求失敗"
                return FeeEstimateResult(status: .failure(errorMessage), data: nil)
            }
            
        } catch {
            return FeeEstimateResult(status: .failure(error.localizedDescription), data: nil)
        }
    }
    
    //立即充電 - 取得結束時間
    private func performInstantChargeOptionsRequest(accessToken: String, email: String, spaceID: Int) async -> InstantChargeOptionsResult {
        do {
            let success = try await NetworkController.shared.instantChargeOptions(accessToken: accessToken, email: email, spaceID: spaceID)
            if success.result == true {
                return InstantChargeOptionsResult(status: .success, data: success.data)
            } else {
                // 檢查是否為 token 過期錯誤
                if let errorCode = success.data?.error_code, errorCode == 440 {
                    return InstantChargeOptionsResult(status: .tokenExpired, data: nil)
                }
                let errorMessage = success.message ?? "請求失敗"
                return InstantChargeOptionsResult(status: .failure(errorMessage), data: nil)
            }
            
        } catch {
            return InstantChargeOptionsResult(status: .failure(error.localizedDescription), data: nil)
        }
    }
    
    //立即充電 - 取得結束時間
    private func performInstantChargeRequest(accessToken: String, email: String, spaceID: Int, endTime: String) async -> InstantChargeResult {
        do {
            let success = try await NetworkController.shared.instantCharge(accessToken: accessToken, email: email, spaceID: spaceID, endTime: endTime)
            if success.result == true {
                return InstantChargeResult(status: .success, data: success.data)
            } else {
                // 檢查是否為 token 過期錯誤
                if let errorCode = success.data?.error_code, errorCode == 440 {
                    return InstantChargeResult(status: .tokenExpired, data: nil)
                }
                let errorMessage = success.message ?? "請求失敗"
                return InstantChargeResult(status: .failure(errorMessage), data: nil)
            }
            
        } catch {
            return InstantChargeResult(status: .failure(error.localizedDescription), data: nil)
        }
    }
    
    
    //黑名單檢查（是否被封鎖預約）
    private func performBlacklistCheckRequest(accessToken: String, email: String) async -> BlacklistCheckResult {
        do {
            let success = try await NetworkController.shared.blacklistCheck(accessToken: accessToken, email: email)
            if success.result == true {
                return BlacklistCheckResult(status: .success, data: success.data)
            } else {
                // 檢查是否為 token 過期錯誤
                if let errorCode = success.data?.error_code, errorCode == 440 {
                    return BlacklistCheckResult(status: .tokenExpired, data: nil)
                }
                let errorMessage = success.message ?? "請求失敗"
                return BlacklistCheckResult(status: .failure(errorMessage), data: nil)
            }
            
        } catch {
            return BlacklistCheckResult(status: .failure(error.localizedDescription), data: nil)
        }
    }
    
    //MARK: - 取得預約資訊（下一筆／進行中的預約）
    
    @MainActor
    func fetchNextEvent(aDeviceCode:String, showHUD: Bool = true) async -> (isSuccess: Bool, message: String, isLogout: Bool, nextEventData: NextEventData?) {
        let rToken:String = authManager.getRefreshToken() ?? ""
        // 檢查必要的認證資訊
        guard let aToken = authManager.getAccessToken(),
              let aEmail = authManager.getUserName() else {
            return (false, "請重新登入", true, nil)
        }
        
        if showHUD { MBProgressHUD.showWait() }
        defer { if showHUD { MBProgressHUD.clearHUD() } } // 確保函數結束時一定會執行
        
        // 第一次嘗試請求
        let firstResult = await performNextEventRequest(accessToken: aToken, email: aEmail, deviceCode: aDeviceCode)
        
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
            
            let retryResult = await performNextEventRequest(accessToken: newAccessToken, email: aEmail, deviceCode: aDeviceCode)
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
    
    private func performNextEventRequest(accessToken: String, email: String, deviceCode: String) async -> NextEventResult {
        do {
            let success = try await NetworkController.shared.nextEvent(accessToken: accessToken, email: email, deviceCode: deviceCode)
            if success.result == true {
                return NextEventResult(status: .success, data: success.data)
            } else {
                // 檢查是否為 token 過期錯誤
                if let errorCode = success.data?.error_code, errorCode == 440 {
                    return NextEventResult(status: .tokenExpired, data: nil)
                }
                let errorMessage = success.message ?? "請求失敗"
                return NextEventResult(status: .failure(errorMessage), data: nil)
            }
            
        } catch {
            return NextEventResult(status: .failure(error.localizedDescription), data: nil)
        }
    }
    
    // MARK: - 候補
    
    //加入候補（end-time 必須帶非空值，但伺服器不採用，實際結束時間以回應的 end_time 為準）
    @MainActor
    func fetchWaitlistJoin(aSpaceID:Int, aDate:String, aStartTime:String, aEndTime:String) async -> (isSuccess: Bool, message: String, isLogout: Bool, waitlistJoinData: WaitlistJoinData?) {
        let rToken:String = authManager.getRefreshToken() ?? ""
        // 檢查必要的認證資訊
        guard let aToken = authManager.getAccessToken(),
              let aEmail = authManager.getUserName() else {
            return (false, "請重新登入", true, nil)
        }
        
        MBProgressHUD.showWait()
        defer { MBProgressHUD.clearHUD() } // 確保函數結束時一定會執行
        
        // 第一次嘗試請求
        let firstResult = await performWaitlistJoinRequest(accessToken: aToken, email: aEmail, spaceID: aSpaceID, date: aDate, startTime: aStartTime, endTime: aEndTime)
        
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
            
            let retryResult = await performWaitlistJoinRequest(accessToken: newAccessToken, email: aEmail, spaceID: aSpaceID, date: aDate, startTime: aStartTime, endTime: aEndTime)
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
    
    //查我的候補（近 7 天起含未來，依日期、時刻排序；）
    @MainActor
    func fetchWaitlistDetail(aSpaceID:Int, showHUD: Bool = true) async -> (isSuccess: Bool, message: String, isLogout: Bool, waitlistDetailData: WaitlistDetailData?) {
        let rToken:String = authManager.getRefreshToken() ?? ""
        // 檢查必要的認證資訊
        guard let aToken = authManager.getAccessToken(),
              let aEmail = authManager.getUserName() else {
            return (false, "請重新登入", true, nil)
        }
        
        if showHUD { MBProgressHUD.showWait() }
        defer { if showHUD { MBProgressHUD.clearHUD() } } // 確保函數結束時一定會執行
        
        // 第一次嘗試請求
        let firstResult = await performWaitlistDetailRequest(accessToken: aToken, email: aEmail, spaceID: aSpaceID)
        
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
            
            let retryResult = await performWaitlistDetailRequest(accessToken: newAccessToken, email: aEmail, spaceID: aSpaceID)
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
    
    //取消候補（只能取消 status 0 候補中；已輪到 status 1 會回「查無此候補」，要改用 fetchCancelReservation 帶 reservation_id）
    @MainActor
    func fetchWaitlistCancel(aWaitlistId:Int) async -> (isSuccess: Bool, message: String, isLogout: Bool, waitlistCancelData: WaitlistCancelData?) {
        let rToken:String = authManager.getRefreshToken() ?? ""
        // 檢查必要的認證資訊
        guard let aToken = authManager.getAccessToken(),
              let aEmail = authManager.getUserName() else {
            return (false, "請重新登入", true, nil)
        }
        
        MBProgressHUD.showWait()
        defer { MBProgressHUD.clearHUD() } // 確保函數結束時一定會執行
        
        // 第一次嘗試請求
        let firstResult = await performWaitlistCancelRequest(accessToken: aToken, email: aEmail, waitlistId: aWaitlistId)
        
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
            
            let retryResult = await performWaitlistCancelRequest(accessToken: newAccessToken, email: aEmail, waitlistId: aWaitlistId)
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
    
    private func performWaitlistJoinRequest(accessToken: String, email: String, spaceID: Int, date: String, startTime: String, endTime: String) async -> WaitlistJoinResult {
        do {
            let success = try await NetworkController.shared.waitlistJoin(accessToken: accessToken, email: email, spaceID: spaceID, date: date, startTime: startTime, endTime: endTime)
            if success.result == true {
                return WaitlistJoinResult(status: .success, data: success.data)
            } else {
                // 檢查是否為 token 過期錯誤
                if let errorCode = success.data?.error_code, errorCode == 440 {
                    return WaitlistJoinResult(status: .tokenExpired, data: nil)
                }
                let errorMessage = success.message ?? "請求失敗"
                return WaitlistJoinResult(status: .failure(errorMessage), data: nil)
            }
            
        } catch {
            return WaitlistJoinResult(status: .failure(error.localizedDescription), data: nil)
        }
    }
    
    private func performWaitlistDetailRequest(accessToken: String, email: String, spaceID: Int) async -> WaitlistDetailResult {
        do {
            let success = try await NetworkController.shared.waitlistDetail(accessToken: accessToken, email: email, spaceID: spaceID)
            if success.result == true {
                return WaitlistDetailResult(status: .success, data: success.data)
            } else {
                // 檢查是否為 token 過期錯誤
                if let errorCode = success.data?.error_code, errorCode == 440 {
                    return WaitlistDetailResult(status: .tokenExpired, data: nil)
                }
                let errorMessage = success.message ?? "請求失敗"
                return WaitlistDetailResult(status: .failure(errorMessage), data: nil)
            }
            
        } catch {
            return WaitlistDetailResult(status: .failure(error.localizedDescription), data: nil)
        }
    }
    
    private func performWaitlistCancelRequest(accessToken: String, email: String, waitlistId: Int) async -> WaitlistCancelResult {
        do {
            let success = try await NetworkController.shared.waitlistCancel(accessToken: accessToken, email: email, waitlistId: waitlistId)
            if success.result == true {
                return WaitlistCancelResult(status: .success, data: success.data)
            } else {
                // 檢查是否為 token 過期錯誤
                if let errorCode = success.data?.error_code, errorCode == 440 {
                    return WaitlistCancelResult(status: .tokenExpired, data: nil)
                }
                let errorMessage = success.message ?? "請求失敗"
                return WaitlistCancelResult(status: .failure(errorMessage), data: nil)
            }
            
        } catch {
            return WaitlistCancelResult(status: .failure(error.localizedDescription), data: nil)
        }
    }
}
