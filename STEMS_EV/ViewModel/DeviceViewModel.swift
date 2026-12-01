//
//  DeviceViewModel.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/9/30.
//

import SwiftUI
import MBProgressHUD

class DeviceViewModel: ObservableObject {
    
    private let authManager = AuthenticationManager.shared
    @Published var creditValue: String = ""
    @Published var mode: Int = -1
    
    init () {
        let name = NSNotification.Name(rawValue: "MQTTReceiveMode")
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleNotification(_:)),
            name: name,
            object: nil
        )
    }
    
    @MainActor
    func fetchSingleDevice(deviceCode:String) async -> (isSuccess: Bool, message: String, isLogout: Bool) {
        if deviceCode.isEmpty {
            return(false, "".localized(), false)
        }else{
            let rToken:String = authManager.getRefreshToken() ?? ""
            // 檢查必要的認證資訊
            guard let aToken = authManager.getAccessToken(),
                  let aEmail = authManager.getUserName() else {
                return (false, "請重新登入", true)
            }
            
            MBProgressHUD.showWait()
            defer { MBProgressHUD.clearHUD() } // 確保函數結束時一定會執行
            
            // 第一次嘗試請求
            let firstResult = await performSingleDeviceDataRequest(accessToken: aToken, email: aEmail, deviceCode: deviceCode)
            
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
                
                let retryResult = await performSingleDeviceDataRequest(accessToken: newAccessToken, email: aEmail, deviceCode: deviceCode)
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
    /// - Parameter showHUD: 是否顯示全螢幕 loading；背景更新時傳 false（clearHUD 會連其他進行中的 HUD 一起關掉）
    func fetchMultipleDevice(showHUD: Bool = true) async -> (isSuccess: Bool, message: String, isLogout: Bool, multipleDeviceData: EvMultipleDevice?) {
        let rToken:String = authManager.getRefreshToken() ?? ""
        // 檢查必要的認證資訊
        guard let aToken = authManager.getAccessToken(),
              let aEmail = authManager.getUserName() else {
            return (false, "請重新登入", true, nil)
        }
        
        if showHUD { MBProgressHUD.showWait() }
        defer { if showHUD { MBProgressHUD.clearHUD() } } // 確保函數結束時一定會執行
        print("～～～～Email = \(aEmail)   aToken = \(aToken)")
        // 第一次嘗試請求
        let firstResult = await performMultipleDeviceDataRequest(accessToken: aToken, email: aEmail)
        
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
            
            let retryResult = await performMultipleDeviceDataRequest(accessToken: newAccessToken, email: aEmail)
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
    
    @MainActor
    func updateSingleDevice(deviceCode:String, mode: Int) async -> (isSuccess: Bool, message: String, isLogout: Bool) {
        let rToken:String = authManager.getRefreshToken() ?? ""
        // 檢查必要的認證資訊
        guard let aToken = authManager.getAccessToken(),
              let aEmail = authManager.getUserName() else {
            return (false, "請重新登入", true)
        }
        
        MBProgressHUD.showWait()
        defer { MBProgressHUD.clearHUD() } // 確保函數結束時一定會執行
        
        // 第一次嘗試請求
        let firstResult = await performUpdateSingleDevice(accessToken: aToken, email: aEmail, deviceCode: deviceCode, mode: mode)
        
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
            
            let retryResult = await performUpdateSingleDevice(accessToken: newAccessToken, email: aEmail, deviceCode: deviceCode, mode: mode)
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
    
    //MARK: - 監聽MQTT
    
    @objc func handleNotification(_ notification: Notification) {
        guard let userInfo = notification.userInfo as? [String: AnyObject],
              let timestamp = userInfo["timestamp"] as? String,
              let deviceCode = userInfo["device_code"] as? String,
              let deviceMode = userInfo["device_mode"] as? String,
              let depositValue = userInfo["deposit_value"] as? String,
              let meterPower = userInfo["meter_power"] as? String,
              let meterUse = userInfo["meter_use"] as? String else {return}
        creditValue = depositValue
        mode = Int(deviceMode) ?? 0

    }
    
    //MARK: - 連接到 MQTT Broker
    
    func mqttConnect() {
        do {
            // 已連線就不重複連
            if MqttManager.shared.mqtt?.connState == .connected { return }
            try MqttManager.shared.connectToServer()
        } catch {
            print("connect to mqtt server error")
        }
    }
    
    func mqttTransaction(depositCode:String, deviceCode:String) {
        MqttManager.shared.transaction(depositCode: depositCode, deviceCode: deviceCode)
    }
    
    func mqttDisconnect() {
        MqttManager.shared.disconnect()
    }
    
    // MARK: - private：執行單次請求
    
    // Single Device
    private func performSingleDeviceDataRequest(accessToken: String, email: String, deviceCode: String) async -> SingleDeviceResult {
        do {
            let success = try await NetworkController.shared.fetchSingleDeviceData(accessToken: accessToken, email: email, deviceCode: deviceCode)
            if success.result == true {
                return SingleDeviceResult(status: .success, data: success.data)
            } else {
                // 檢查是否為 token 過期錯誤
                if let errorCode = success.data?.error_code, errorCode == 440 {
                    return SingleDeviceResult(status: .tokenExpired, data: nil)
                }
                let errorMessage = success.message ?? "請求失敗"
                return SingleDeviceResult(status: .failure(errorMessage), data: nil)
            }
            
        } catch {
            return SingleDeviceResult(status: .failure(error.localizedDescription), data: nil)
        }
    }
    
    // Multiple Device
    private func performMultipleDeviceDataRequest(accessToken: String, email: String) async -> MultipleDeviceResult {
        do {
            let success = try await NetworkController.shared.fetchMultipleDeviceData(accessToken: accessToken, email: email)
            if success.result == true {
                return MultipleDeviceResult(status: .success, data: success)
            } else {
                // 檢查是否為 token 過期錯誤
                if let errorCode = success.errorCode, errorCode == 440 {
                    return MultipleDeviceResult(status: .tokenExpired, data: nil)
                }
                let errorMessage = success.message ?? "請求失敗"
                return MultipleDeviceResult(status: .failure(errorMessage), data: nil)
            }
            
        } catch {
            return MultipleDeviceResult(status: .failure(error.localizedDescription), data: nil)
        }
    }
    
    // Update Single Device
    private func performUpdateSingleDevice(accessToken: String, email: String, deviceCode: String, mode: Int) async -> UpdateResult {
        do {
            let success = try await NetworkController.shared.updateSingleDevice(accessToken: accessToken, email: email, deviceCode: deviceCode, mode: mode)
            if success.result == true {
                return UpdateResult(status: .success, data: success.data)
            } else {
                // 檢查是否為 token 過期錯誤
                if let errorCode = success.data?.error_code, errorCode == 440 {
                    return UpdateResult(status: .tokenExpired, data: nil)
                }
                let errorMessage = success.message ?? "請求失敗"
                return UpdateResult(status: .failure(errorMessage), data: nil)
            }
            
        } catch {
            return UpdateResult(status: .failure(error.localizedDescription), data: nil)
        }
    }
    
}
