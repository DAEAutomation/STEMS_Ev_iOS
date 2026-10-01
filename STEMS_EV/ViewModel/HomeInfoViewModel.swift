//
//  HomeInfoViewModel.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/9/25.
//

import SwiftUI
import MBProgressHUD
import FirebaseMessaging

class HomeInfoViewModel: ObservableObject {
    
    @Published var mode: Int = -1
    @Published var modeUpdateID = UUID()   // 每收到一筆 MQTT 狀態就換一次，給切換車位判斷用（mode 值相同時 onChange 不會觸發）
    @Published var timestampValue: String = ""
    @Published var creditValue: String = ""
    @Published var meterPowerValue: String = ""
    @Published var meterUseValue: String = ""
    @Published var meterUseMoney: String = ""
    @Published var rateValue: String = ""
    @Published var chagerStartTimeStr: String = ""
    @Published var chagerStartTime: Date?
    @Published var isRunning = false
    @Published var mqttInitError: String = ""
    @Published var estimatedFee: String = ""
    @Published var reservationEnabled: String = ""
    
    @Published var complete_message: String = ""
    @Published var complete_startDate: String = ""
    @Published var complete_endDate: String = ""
    @Published var complete_duration: String = ""
    @Published var complete_kWh: String = ""
    @Published var complete_fee: String = ""
    @Published var complete_avgPower: String = ""
    
    private let authManager = AuthenticationManager.shared
    
    init() {

        let name = NSNotification.Name(rawValue: "MQTTReceiveMode")
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleNotification(_:)),
            name: name,
            object: nil
        )
        
        // 直接檢查狀態
        checkMQTTError()
    }

    func getInfo() {
        
        print(">> Home email = \(authManager.getUserName())")
        print(">> Home accessToken = \(authManager.getAccessToken())")
        print(">> Home refreshToken = \(authManager.getRefreshToken())")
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
    
    func mqttChangeSubscription(macAddress:String, newDeviceCode:String, oldDeviceCode: String) {
        MqttManager.shared.changeSubscription(macAddress: macAddress, newDeviceCode: newDeviceCode, oldDeviceCode: oldDeviceCode)
    }
    
    func mqttDisconnect() {
        MqttManager.shared.disconnect()
    }
    
    
    //MARK: - Get Data
    
    func getAccountName() -> String {
        let name:String = UserDefaults.EvInfo.string(forKey: .E2) ?? ""
        let decyptName:String = EvAES.decryptText(value: name)
        return decyptName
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
    
    // 推播金鑰
    @MainActor
    func sendFCMToken() async -> (isSuccess: Bool, message: String) {
        
        // 檢查必要的認證資訊
        guard let aToken = authManager.getAccessToken(),
              let aEmail = authManager.getUserName()   else {
            return (false, "請重新登入")
        }
        let memberID:Int = UserDefaults.EvInfo.intValue(for: .E6) ?? 0
        if memberID == 0 {
            return (false, "請重新登入")
        }
        do {
            
            // 等待一小段時間讓 APNS token 註冊完成
            try await Task.sleep(nanoseconds: 1_000_000_000) // 等待 1 秒
            
            // 取得 FCM token
            let token = try await Messaging.messaging().token()
            print("FCM registration token: \(token)")
            
            // 發送 token 到後端
            let success = try await NetworkController.shared.sendFCMToken(accessToken: aToken, email: aEmail, token: token, memberID: memberID)
            
            if success.result == true {
                return (true, "")
            } else {
                return (false, success.message ?? "未知錯誤")
            }
            
        }catch {
            return (false, error.localizedDescription)
        }
    }
    
    func computeEstimatedAmount(rate:String, meterUse:String) -> String {
        let rateF = Double(rate) ?? 0.0
        let value:Double = ((Double(meterUse) ?? 0.0) * rateF)
        
        return String(value)
    }
    
    func setStartTimeFromString(dateTimme:String) {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)  // 依字串 +08:00 自己會轉換
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ssXXXXX"

        // 直接解析完整的日期時間字串
        if let date = formatter.date(from: dateTimme) {
            chagerStartTime = date
            
            // 重要：設定完開始時間後，要將 isRunning 設為 true 才會開始計時
            isRunning = true
            
            // 如果需要，重置累積時間

        }
    }
    

    
    func computeAveragePower(energyKWh: Double, duration: TimeInterval) -> Double {
        let hours = duration / 3600.0       // 秒 → 小時
        print("--->\(energyKWh / hours)")
        return energyKWh / hours            // kW
    }
    
    //MARK: - 監聽MQTT
    
    @objc func handleNotification(_ notification: Notification) {
        guard let userInfo = notification.userInfo as? [String: AnyObject],
              let timestamp = userInfo["timestamp"] as? String,
              let deviceCode = userInfo["device_code"] as? String,
              let deviceMode = userInfo["device_mode"] as? String,
              let depositValue = userInfo["deposit_value"] as? String,
              let meterPower = userInfo["meter_power"] as? String,
              let meterUse = userInfo["meter_use"] as? String,
              let rate = userInfo["rate"] as? String,
              let chagerTimestamp = userInfo["charging_timestamp"] as? String,
              let reservation_Enabled = userInfo["reservation_enabled"] as? String,
              let estimated_Fee = userInfo["estimated_fee"] as? String,
              let chargingStartTime = userInfo["charging_startTime"] as? String,
              let chargingEndTime = userInfo["charging_endTime"] as? String,
              let duration = userInfo["duration"] as? String,
              let totalkwh = userInfo["total_kwh"] as? String,
              let chargingFee = userInfo["charging_fee"] as? String,
              let balance = userInfo["balance"] as? String,
              let avgPowerKw = userInfo["avg_power_kw"] as? String,
              let chargingComplete = userInfo["charging_complete"] as? String
        else {return}
        mode = Int(deviceMode) ?? 0
        timestampValue = timestamp
        creditValue = depositValue
        meterPowerValue = meterPower
        meterUseValue = meterUse
        rateValue = rate
        chagerStartTimeStr = chagerTimestamp
        setStartTimeFromString(dateTimme: chagerTimestamp)
        reservationEnabled = reservation_Enabled
        estimatedFee = estimated_Fee
        
        complete_message = chargingComplete
        complete_startDate = chargingStartTime
        complete_endDate = chargingEndTime
        complete_duration = duration
        complete_kWh = totalkwh
        complete_fee = chargingFee
        complete_avgPower = avgPowerKw
        modeUpdateID = UUID()
    }

    
    private func checkMQTTError() {
        if let error = MqttManager.shared.initError {
            handleInitError(error)
        }
    }
    
    private func handleInitError(_ error: String) {
        print("處理 MQTT 錯誤: \(error)")
        // 你的錯誤處理邏輯
        mqttInitError = error
        
        // 處理完清除錯誤，避免重複處理
        MqttManager.shared.clearError()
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
