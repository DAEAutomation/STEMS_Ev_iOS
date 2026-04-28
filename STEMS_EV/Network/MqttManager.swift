//
//  MqttManager.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/10/7.
//

import Foundation
import CocoaMQTT
import CryptoSwift
import UserNotifications
import MBProgressHUD

// MARK: - 列舉定義

/// 交易狀態
enum TransactionState: Int {
    case received = 1      // 已收款
    case toppingUp = 2     // 儲值中
}

/// 付款方式
enum PaymentType: Int {
    case cash = 1          // 現金
    case easyCard = 2      // 悠遊卡
    case ipass = 3         // 一卡通
    
    /// 取得本地化名稱
    func localizedName() -> String {
        switch self {
        case .cash: return "cash".localized()
        case .easyCard: return "easy_card".localized()
        case .ipass: return "ipass".localized()
        }
    }
}

/// MQTT 錯誤類型
enum MQTTError: Error {
    case invalidConfiguration   // 設定無效
    case encryptionFailed      // 加密失敗
    case decryptionFailed      // 解密失敗
    case invalidData           // 資料無效
    case connectionFailed      // 連線失敗
}

// MARK: - MQTT 管理器

class MqttManager: CocoaMQTTDelegate {
    
    // MARK: - 單例模式
    static let shared = MqttManager()
    
    private init() {
        loadCreditValueArray()
    }
    
    // MARK: - 屬性
    
    /// MQTT 客戶端實例
    private(set) var mqtt: CocoaMQTT?
    
    /// 並發隊列，用於保護共享資源的線程安全
    private let queue = DispatchQueue(label: "com.app.mqttmanager", attributes: .concurrent)
    
    /// 通知隊列，專門處理本地通知
    private let notificationQueue = DispatchQueue(label: "com.app.mqttmanager.notification")
    
    // MARK: 線程安全的屬性
    
    /// 儲值記錄陣列（線程安全）
    private var _creditValueArray = [String]()
    var creditValueArray: [String] {
        get { queue.sync { _creditValueArray } }
        set {
            queue.async(flags: .barrier) { [weak self] in
                self?._creditValueArray = newValue
                UserDefaults.standard.set(newValue, forKey: "creditValueArray")
            }
        }
    }
    
    /// 是否已收到退款回執（線程安全）
    private var _isRecept = false
    private var isRecept: Bool {
        get { queue.sync { _isRecept } }
        set { queue.async(flags: .barrier) { self._isRecept = newValue } }
    }
    
    // MARK: 重連管理
    
    /// 當前重連嘗試次數
    private var reconnectAttempts = 0
    
    /// 最大重連嘗試次數
    private let maxReconnectAttempts = 5
    
    /// 重連計時器
    private var reconnectTimer: Timer?
    
    private let authManager = AuthenticationManager.shared
    
    private var timerWorkItem: DispatchWorkItem?
    
    // 保存初始化錯誤狀態
    private(set) var initError: String?
    
    // 紀錄訂閱數量
    private var expectedSubscriptions: Set<String> = []
    private var completedSubscriptions: Set<String> = []
    
    var onSuccess:(() -> Void)?
    var onSuccessReceiveMqttMsg:(() -> Void)?
    var onErrorAlert: ((String) -> Void)?
    
    // MARK: - MQTT 設定與連線
    
    /// 設定 MQTT 客戶端
    /// - Note: 從 UserDefaults 讀取設定資訊並初始化 MQTT 實例
    func setupMQTT() {
        let clientID = "CocoaMQTT-" + String(ProcessInfo().processIdentifier)
        
        guard let host = UserDefaults.EvInfo.string(forKey: .E4),
              let port = UserDefaults.EvInfo.intValue(for: .E5),
              let userName = authManager.getMqttUserName(),
              let userPassword = authManager.getMqttPassword() else {
            print("❌ MQTT 設定資訊不完整")
            // 初始化失敗時
            self.initError = "initialize_error"
            return
        }
        
        let decyptHost:String = EvAES.decryptText(value: host)
        
        mqtt = CocoaMQTT(clientID: clientID, host: decyptHost, port: UInt16(port))
        mqtt?.username = userName
        mqtt?.password = userPassword
        mqtt?.keepAlive = 60          // 心跳間隔 60 秒
        mqtt?.delegate = self
        mqtt?.cleanSession = true     // 清除會話
        mqtt?.autoReconnect = true    // 自動重連
        
        print("✅ MQTT 設定完成: \(decyptHost):\(port)")
    }
    
    /// 連線到 MQTT 伺服器
    /// - Throws: MQTTError.invalidConfiguration 當 MQTT 未初始化時
    func connectToServer() throws {
        MBProgressHUD.showWait()
        startTimer()
        guard mqtt != nil else {
            throw MQTTError.invalidConfiguration
        }
        _ = mqtt?.connect()
    }
    
    /// 中斷 MQTT 連線
    func disconnect() {
        mqtt?.disconnect()
        reconnectTimer?.invalidate()
        reconnectTimer = nil
        reconnectAttempts = 6 //才不會進行重連
    }
    
    // 清除錯誤
    func clearError() {
        self.initError = nil
    }
    
    //MARK: - 計時器
    
    func startTimer() {
        print("計時器開始")
        
        // 取消之前的計時器
        timerWorkItem?.cancel()
        
        // 創建計時器任務
        let workItem = DispatchWorkItem { [weak self] in
            print("一分鐘到了！")
            self?.handleTimeout()
        }
        
        timerWorkItem = workItem
        
        // 60秒後執行
        DispatchQueue.main.asyncAfter(deadline: .now() + 60, execute: workItem)
    }
    
    func stopTimer() {
        print("計時器停止")
        timerWorkItem?.cancel()
        timerWorkItem = nil
    }
    
    private func handleTimeout() {
        print("執行超時處理")
        MBProgressHUD.clearHUD()
        onErrorAlert?("連線錯誤:Q3")
    }
    
    // MARK: - 私有輔助方法
    
    /// 從 UserDefaults 載入儲值記錄
    private func loadCreditValueArray() {
        if let array = UserDefaults.standard.array(forKey: "creditValueArray") as? [String] {
            _creditValueArray = array
        }
    }
    
    
    // MARK: - 交易相關
    
    /// 發起交易
    /// - Parameters:
    ///   - depositCode: 儲值機代碼
    ///   - deviceCode: 裝置代碼
    ///   - refundCode: 退款代碼（可選，預設為空字串）
    func transaction(depositCode: String, deviceCode: String, refundCode: String = "") {
        guard let account = authManager.getUserName() else {
            print("❌ 找不到帳號資訊")
            return
        }
        
        // 建立交易資料
        let dict: MqttTransaction
        if refundCode.isEmpty {
            dict = MqttTransaction(username: account, device_code: deviceCode, deposit_code: depositCode)
        } else {
            dict = MqttTransaction(username: account, device_code: deviceCode, deposit_code: depositCode, refund_code: refundCode)
        }
        
        print("📤 發送交易: \(deviceCode), \(dict)")
        
        do {
            let jsonData = try JSONEncoder().encode(dict)
            guard let jsonString = String(data: jsonData, encoding: .utf8) else {
                throw MQTTError.invalidData
            }
            
            let action = refundCode.isEmpty ? "transaction" : "refund-transaction"
            try publishMessage(jsonString, action)
        } catch {
            print("❌ 交易錯誤: \(error)")
        }
    }
    
    // MARK: - 訊息發布
    
    /// 發布 MQTT 訊息（私有方法）
    /// - Parameters:
    ///   - originContent: 原始內容（JSON 字串）
    ///   - action: 動作類型（如 "transaction"）
    /// - Throws: MQTTError 相關錯誤
    private func publishMessage(_ originContent: String, _ action: String) throws {
        guard let mqttTopic = UserDefaults.EvInfo.string(forKey: .E3),
              let macAddress = UserDefaults.EvInfo.string(forKey: .E7),
              let memberID = UserDefaults.EvInfo.string(forKey: .E6) else {
            throw MQTTError.invalidConfiguration
        }
        
        let decryptTopic = EvAES.decryptText(value: mqttTopic)
        let decryptMacAddress = EvAES.decryptText(value: macAddress)
        print("📤 MQTT 發布: \(decryptTopic), \(decryptMacAddress)")
        
        // 建立 API Key 和主題
        let apiKeySeed = decryptTopic
        let apiKey = apiKeySeed + "+\(decryptMacAddress)"
        let topic = "\(apiKeySeed)/\(decryptMacAddress)/server/\(memberID)/request/\(action)"
        
        // AES 加密
        let keyBytes = apiKey.bytes.sha256()
        let iv = AES.randomIV(AES.blockSize)
        
        do {
            let encrypted = try AES(key: keyBytes, blockMode: CBC(iv: iv), padding: .pkcs7)
                .encrypt(originContent.bytes)
            let encryptedContent = (iv + encrypted).toBase64()
            
            print("🔐 已加密並發送")
            mqtt?.publish(topic, withString: encryptedContent)
        } catch {
            print("❌ 加密錯誤: \(error)")
            throw MQTTError.encryptionFailed
        }
    }
    
    // MARK: - 訂閱管理
    
    /// 變更訂閱的 MAC 地址
    /// - Parameter macAddress: 新的 MAC 地址
    /// - Note: 會取消訂閱舊的主題，並訂閱新的主題
    func changeSubscription(macAddress: String, newDeviceCode: String, oldDeviceCode: String) {
        guard let currentMacAddr = UserDefaults.EvInfo.string(forKey: .E7),
              let memberID = UserDefaults.EvInfo.string(forKey: .E6),
              let topic = UserDefaults.EvInfo.string(forKey: .E3)else {
            print("❌ 無法變更訂閱：設定資訊不完整")
            MBProgressHUD.clearHUD()
            onErrorAlert?("連線錯誤:Q3")
            return
        }
        let decryptTopic = EvAES.decryptText(value: topic)
        let decryptMacAddress = EvAES.decryptText(value: currentMacAddr)

        // 取消訂閱舊主題
        mqtt?.unsubscribe("\(decryptTopic)/\(decryptMacAddress)/\(memberID)/#")
        mqtt?.unsubscribe("\(decryptTopic)/\(decryptMacAddress)/all/#")
        mqtt?.unsubscribe("\(decryptTopic)/\(oldDeviceCode)/server/response/modestatus")
        expectedSubscriptions.removeAll()
        
        
        // 訂閱新主題
        mqtt?.subscribe("\(decryptTopic)/\(macAddress)/\(memberID)/#")
        mqtt?.subscribe("\(decryptTopic)/\(macAddress)/all/#")
        mqtt?.subscribe("\(decryptTopic)/\(newDeviceCode)/server/response/modestatus")
        
        //紀錄訂閱主題
        expectedSubscriptions.insert("\(decryptTopic)/\(macAddress)/\(memberID)/#")
        expectedSubscriptions.insert("\(decryptTopic)/\(macAddress)/all/#")
        expectedSubscriptions.insert("\(decryptTopic)/\(newDeviceCode)/server/response/modestatus")
        
        print("🔄 已變更訂閱到: \(macAddress)")
        
        let encryptDeviceCode = EvAES.encryptText(value: newDeviceCode)
        UserDefaults.EvInfo.save(value: encryptDeviceCode, forKey: .E8)
    }
    
    // MARK: - 本地通知
    
    /// 發送本地通知
    /// - Parameters:
    ///   - title: 通知標題
    ///   - body: 通知內容（預設為空）
    ///   - insertToHistory: 是否插入到歷史記錄（預設為 false）
    private func sendLocalNotification(title: String, body: String = "", insertToHistory: Bool = false) {
        notificationQueue.async { [weak self] in
            guard let self = self else { return }
            // 1. 先檢查權限
            UNUserNotificationCenter.current().getNotificationSettings { settings in
                print("📱 權限狀態: \(settings.authorizationStatus)")
                
                guard settings.authorizationStatus == .authorized else {
                    print("❌ 沒有通知權限")
                    return
                }
                
                // 2. 發送通知
                let content = UNMutableNotificationContent()
                content.title = title
                content.body = body
                content.sound = .default
                
                let request = UNNotificationRequest(
                    identifier: UUID().uuidString,
                    content: content,
                    trigger: nil
                )
                
                UNUserNotificationCenter.current().add(request) { error in
                    if let error = error {
                        print("❌ 失敗: \(error)")
                    } else {
                        print("✅ 已發送")
                        
                        // 3. 檢查待發送的通知
                        UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
                            print("📋 待發送通知數量: \(requests.count)")
                        }
                    }
                }
            }
            
            // 插入到歷史記錄
            if insertToHistory, !body.isEmpty {
                var history = self.creditValueArray
                history.insert("\(title)\n\(body)", at: 0)
                self.creditValueArray = history
            }
        }
    }
    
    // MARK: - CocoaMQTT 委派方法
    
    /// MQTT 狀態變更
    func mqtt(_ mqtt: CocoaMQTT, didStateChangeTo state: CocoaMQTTConnState) {
        print("🔄 MQTT 狀態變更: \(state)")
        
        switch state {
        case .connecting:
            print("🔌 連線中...")
        case .connected:
            print("✅ 已連線")
            reconnectAttempts = 0
            reconnectTimer?.invalidate()
        case .disconnected:
            print("❌ 已斷線")
            handleDisconnection()
        default:
            break
        }
    }
    
    /// 處理斷線重連邏輯
    /// - Note: 使用指數退避策略，最多重連 5 次
    private func handleDisconnection() {
        guard reconnectAttempts < maxReconnectAttempts else {
            print("❌ 已達到最大重連次數 (\(maxReconnectAttempts))")
            MBProgressHUD.clearHUD()
            return
        }
        
        reconnectAttempts += 1
        // 指數退避：2秒、4秒、8秒、16秒、30秒（最大值）
        let delay = min(Double(reconnectAttempts * 2), 30.0)
        
        print("🔄 將在 \(delay) 秒後重連 (第 \(reconnectAttempts)/\(maxReconnectAttempts) 次嘗試)")
        
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
            _ = self?.mqtt?.connect()
        }
    }
    
    /// MQTT 連線確認
    func mqtt(_ mqtt: CocoaMQTT, didConnectAck ack: CocoaMQTTConnAck) {
        print("📡 MQTT 連線確認: \(ack)")
        
        guard ack == .accept,
              let macAddress = UserDefaults.EvInfo.string(forKey: .E7),
              let memberID = UserDefaults.EvInfo.string(forKey: .E6),
              let topic = UserDefaults.EvInfo.string(forKey: .E3),
              let deviceCode = UserDefaults.EvInfo.string(forKey: .E8) else {
            print("❌ MQTT 連線確認：資訊不完整")
            MBProgressHUD.clearHUD()
            onErrorAlert?("連線錯誤:Q1")
            return
        }
        let decryptTopic = EvAES.decryptText(value: topic)
        let decryptMacAddress = EvAES.decryptText(value: macAddress)
        let decryptDeviceCode = EvAES.decryptText(value: deviceCode)
        // 連線成功後訂閱主題
        mqtt.subscribe("\(decryptTopic)/\(decryptMacAddress)/\(memberID)/#")
        mqtt.subscribe("\(decryptTopic)/\(decryptMacAddress)/all/#")
        mqtt.subscribe("\(decryptTopic)/\(decryptDeviceCode)/server/response/modestatus")
        
        //紀錄訂閱主題
        expectedSubscriptions.removeAll()
        expectedSubscriptions.insert("\(decryptTopic)/\(decryptMacAddress)/\(memberID)/#")
        expectedSubscriptions.insert("\(decryptTopic)/\(decryptMacAddress)/all/#")
        expectedSubscriptions.insert("\(decryptTopic)/\(decryptDeviceCode)/server/response/modestatus")
        print("✅ 已訂閱主題")
    }
    
    /// 訊息已發布
    func mqtt(_ mqtt: CocoaMQTT, didPublishMessage message: CocoaMQTTMessage, id: UInt16) {
        print("📤 訊息已發布: \(message.topic)")
    }
    
    /// 發布確認
    func mqtt(_ mqtt: CocoaMQTT, didPublishAck id: UInt16) {
        // 訊息發布成功確認
    }
    
    /// 接收到訊息
    func mqtt(_ mqtt: CocoaMQTT, didReceiveMessage message: CocoaMQTTMessage, id: UInt16) {
        onSuccessReceiveMqttMsg?()
        handleReceivedMessage(message)
    }
    
    // MARK: - 訊息處理
    
    /// 處理接收到的 MQTT 訊息
    /// - Parameter message: MQTT 訊息
    private func handleReceivedMessage(_ message: CocoaMQTTMessage) {
        guard let mqttTopic = UserDefaults.EvInfo.string(forKey: .E3),
              let macAddress = UserDefaults.EvInfo.string(forKey: .E7),
              let memberID = UserDefaults.EvInfo.string(forKey: .E6),
              let deviceCode = UserDefaults.EvInfo.string(forKey: .E8),
              let encryptedContent = message.string else {
            print("❌ 訊息資訊不完整")
            MBProgressHUD.clearHUD()
            onErrorAlert?("連線錯誤:Q2")
            return
        }
        let decryptTopic = EvAES.decryptText(value: mqttTopic)
        let decryptMacAddress = EvAES.decryptText(value: macAddress)
        let decryptDeviceCode = EvAES.decryptText(value: deviceCode)
        print("Mqtt Received Message =>\(encryptedContent)")
        
        //針對 response/modestatus 處理回應訊息 (因為該段訊息沒有加密)
        if message.topic == "\(decryptTopic)/\(decryptDeviceCode)/server/response/modestatus" {
            
            if let jsonData = encryptedContent.data(using: .utf8) {
                do {
                    let parseData = try JSONDecoder().decode(MqttChargerMode.self, from: jsonData)
                    // 根據主題處理特定訊息
                    handleChargerModeState(parseData)
                }catch{
                    print("Error parsing JSON: \(error.localizedDescription)")
                }
            }
        }else{
            do {
                // 解密訊息
                let jsonData = try decryptMessage(encryptedContent, mqttTopic: decryptTopic, macAddress: decryptMacAddress)
                
                // 發送通知給觀察者
                let notificationName = NSNotification.Name(rawValue: "MQTTReceiveMag")
                NotificationCenter.default.post(
                    name: notificationName,
                    object: self,
                    userInfo: [
                        "mqtt_topic": decryptTopic,
                        "mac_address": decryptMacAddress,
                        "client_id": memberID,
                        "message": jsonData,
                        "topic": message.topic
                    ]
                )
                
                // 根據主題處理特定訊息
                processMessageByTopic(message.topic, jsonData: jsonData, mqttTopic: decryptTopic, macAddress: decryptMacAddress, id: memberID)
                
            } catch {
                print("❌ 訊息處理錯誤: \(error)")
            }
        }
        MBProgressHUD.clearHUD()
    }
    
    /// 解密 MQTT 訊息
    /// - Parameters:
    ///   - encryptedContent: Base64 編碼的加密內容
    ///   - mqttTopic: MQTT 主題前綴
    ///   - macAddress: MAC 地址
    /// - Returns: 解密後的 JSON 字典
    /// - Throws: MQTTError 相關錯誤
    private func decryptMessage(_ encryptedContent: String, mqttTopic: String, macAddress: String) throws -> [String: Any] {
        // 建立解密金鑰
        let apiKeySeed = mqttTopic
        let apiKey = apiKeySeed + "+\(macAddress)"
        let keyBytes = apiKey.bytes.sha256()
        
        // Base64 解碼
        guard let base64DecodedData = Data(base64Encoded: encryptedContent) else {
            throw MQTTError.decryptionFailed
        }
        
        let base64DecodedBytes = Array(base64DecodedData)
        
        // 檢查資料長度
        guard base64DecodedBytes.count > AES.blockSize else {
            throw MQTTError.invalidData
        }
        
        // 分離 IV 和加密內容
        let iv = Array(base64DecodedBytes[..<AES.blockSize])
        let encryptedBytes = Array(base64DecodedBytes[AES.blockSize...])
        
        // AES 解密
        let decrypted = try AES(key: keyBytes, blockMode: CBC(iv: iv), padding: .pkcs7)
            .decrypt(encryptedBytes)
        let payload = Data(decrypted)
        
        // 解析 JSON
        guard let jsonData = try JSONSerialization.jsonObject(with: payload, options: []) as? [String: Any] else {
            throw MQTTError.invalidData
        }
        
        return jsonData
    }
    
    /// 根據主題處理訊息
    /// - Parameters:
    ///   - topic: MQTT 主題
    ///   - jsonData: JSON 資料
    ///   - mqttTopic: MQTT 主題前綴
    ///   - macAddress: MAC 地址
    ///   - id: 客戶端 ID
    private func processMessageByTopic(_ topic: String, jsonData: [String: Any], mqttTopic: String, macAddress: String, id: String) {
        let topicServer = "\(mqttTopic)/\(macAddress)/\(id)/server"
        let appLang = "zh-Hant"
        print("📨 收到訊息，主題: \(topic)")
        print("收到訊息 Json: \(jsonData)" )
        switch topic {
        case "\(topicServer)/request/transaction-receipted":
            // 交易回執
            handleTransactionReceipted(jsonData, appLang: appLang)
            
        case "\(topicServer)/request/transaction-result":
            // 交易結果
            handleTransactionResult(jsonData)
            
        case "\(topicServer)/request/refund-transaction-receipted":
            // 退款交易回執
            handleRefundTransactionReceipted(jsonData, appLang: appLang)
            
        case "\(topicServer)/request/refund-transaction-finished":
            // 退款交易完成
            handleRefundTransactionFinished(jsonData)
            
        default:
            print("未進入case - 收到訊息 Json: \(jsonData)" )
            print("未進入case - 收到訊息，主題: \(topic)")
        }
    }
    
    // MARK: - 特定訊息處理器
    
    
    private func handleChargerModeState(_ modeData: MqttChargerMode) {
        if modeData.result == true {
            // 發送通知給觀察者
            let notificationName = NSNotification.Name(rawValue: "MQTTReceiveMode")
            NotificationCenter.default.post(
                name: notificationName,
                object: self,
                userInfo: [
                    "timestamp": modeData.data?.device?.timestamp ?? "",
                    "device_code": modeData.data?.device?.device_code ?? "",
                    "device_mode": modeData.data?.device?.device_mode ?? "",
                    "deposit_value": modeData.data?.device?.deposit_value ?? "",
                    "meter_power": modeData.data?.device?.meter_power ?? "",
                    "meter_use":modeData.data?.device?.meter_use ?? "",
                    "rate":modeData.data?.device?.rate ?? "",
                    "charging_timestamp":modeData.data?.device?.charging_timestamp ?? "",
                    "reservation_enabled":modeData.data?.device?.reservation_enabled ?? "",
                    "estimated_fee":modeData.data?.device?.estimated_fee ?? "",
                    "is_waitlist_charging":modeData.data?.device?.is_waitlist_charging ?? "",
                    "charging_startTime":modeData.data?.session?.start_time ?? "",
                    "charging_endTime":modeData.data?.session?.end_time ?? "",
                    "duration":modeData.data?.session?.duration ?? "",
                    "total_kwh":modeData.data?.session?.total_kwh ?? "",
                    "charging_fee":modeData.data?.session?.charging_fee ?? "",
                    "balance":modeData.data?.session?.balance ?? "",
                    "avg_power_kw":modeData.data?.session?.avg_power_kw ?? "",
                    "charging_complete":modeData.message ?? ""
                ]
            )
        }else{
            // 發送通知給觀察者
            let notificationName = NSNotification.Name(rawValue: "MQTTReceiveMode")
            NotificationCenter.default.post(
                name: notificationName,
                object: self,
                userInfo: [
                    "timestamp": "",
                    "device_code": "",
                    "device_mode": "2",
                    "deposit_value": "--",
                    "meter_power": "",
                    "meter_use":"",
                    "rate":"",
                    "charging_timestamp":"",
                    "reservation_enabled":"",
                    "estimated_fee":"",
                    "is_waitlist_charging":"",
                    "charging_startTime":"",
                    "charging_endTime":"",
                    "duration":"",
                    "total_kwh":"",
                    "charging_fee":"",
                    "balance":"",
                    "avg_power_kw":"",
                    "charging_complete": ""
                ]
            )
        }

    }
    
    /// 處理交易回執訊息
    /// - Parameters:
    ///   - jsonData: JSON 資料
    ///   - appLang: 應用程式語言
    private func handleTransactionReceipted(_ jsonData: [String: Any], appLang: String) {

        guard let amt = jsonData["tx-amt"] as? Int,
              let resultCode = jsonData["tx-response-code"] as? String,
              resultCode == "0000",
              amt > 0,
              let txState = jsonData["tx-state"] as? Int,
              let state = TransactionState(rawValue: txState),
              let timestamp = jsonData["tx-timestamp"] as? String else {
            print("⚠️ 交易回執資料不完整或失敗")
            return
        }
        
        // 組合付款文字
        let paymentText: String
        if appLang == "en" {
            let prefix = state == .received ? "ReceivedPayment".localized() : "ToppingUpAmount".localized()
            paymentText = "\(prefix) : " + "CurrencyUnit".localized() + "\(amt)"
        } else {
            let prefix = state == .received ? "ReceivedPayment".localized() : "ToppingUpAmount".localized()
            paymentText = "\(prefix) : \(amt) " + "CurrencyUnit".localized()
        }
        
        let date = formatTimestamp(timestamp)
        print(">>>>\(paymentText)")
        sendLocalNotification(title: date, body: paymentText, insertToHistory: true)
    }
    
    /// 處理交易結果訊息
    /// - Parameter jsonData: JSON 資料
    private func handleTransactionResult(_ jsonData: [String: Any]) {
        guard let data = jsonData["data"] as? [String: String],
              let creditValue = data["credit-value"],
              let result = jsonData["result"] as? Bool,
              result,
              let timestamp = jsonData["timestamp"] as? String else {
            print("⚠️ 交易結果資料不完整或失敗")
            return
        }
        
        let date = formatTimestamp(timestamp)
        let successMessage = "\(date)\n" + "TopUpSuccessful".localized() + " , " + "credits".localized() + " : \(creditValue)"
        
        // 新增到歷史記錄
        var history = creditValueArray
        history.insert(successMessage, at: 0)
        creditValueArray = history
        
        sendLocalNotification(title: "TopUpSuccessful".localized())
    }
    
    /// 處理退款交易回執訊息
    /// - Parameters:
    ///   - jsonData: JSON 資料
    ///   - appLang: 應用程式語言
    private func handleRefundTransactionReceipted(_ jsonData: [String: Any], appLang: String) {
        guard let amt = jsonData["refund-amt"] as? Int,
              let paymentTypeRaw = jsonData["payment-type"] as? Int,
              let paymentType = PaymentType(rawValue: paymentTypeRaw),
              let resultCode = jsonData["refund-response-code"] as? String,
              let timestamp = jsonData["refund-timestamp"] as? String else {
            print("⚠️ 退款回執資料不完整")
            isRecept = false
            return
        }
        
        if resultCode == "0000" {
            isRecept = true
            
            let paymentTypeStr = paymentType.localizedName()
            let paymentText: String
            
            if appLang == "en" {
                paymentText = "refund_report_amount".localized() + " : " + "CurrencyUnit".localized() + " \(paymentTypeStr) \(amt)"
            } else {
                paymentText = "refund_report_amount".localized() + " : \(paymentTypeStr) \(amt) " + "CurrencyUnit".localized()
            }
            
            let date = formatTimestamp(timestamp)
            sendLocalNotification(title: date, body: paymentText, insertToHistory: true)
        } else {
            print("⚠️ 退款失敗，代碼: \(resultCode)")
            isRecept = false
        }
    }
    
    /// 處理退款交易完成訊息
    /// - Parameter jsonData: JSON 資料
    private func handleRefundTransactionFinished(_ jsonData: [String: Any]) {
        let timeout = jsonData["timeout"] as? Int ?? 0
        
        if timeout == 1 {
            // 逾時取消
            sendLocalNotification(title: "transaction_cancellation".localized())
        } else if isRecept {
            // 退款成功
            clearRefundUserDefaults()
            sendLocalNotification(title: "refund_success".localized())
            isRecept = false
        } else {
            // 取消交易
            sendLocalNotification(title: "transaction_cancellation".localized())
        }
    }
    
    // MARK: - 輔助方法
    
    /// 格式化時間戳
    /// - Parameter timestamp: ISO 格式時間戳（如 "2025-01-15T10:30:00"）
    /// - Returns: 格式化後的時間字串（如 "2025/01/15 10:30:00"）
    private func formatTimestamp(_ timestamp: String) -> String {
        return timestamp
            .replacingOccurrences(of: "T", with: " ")
            .replacingOccurrences(of: "-", with: "/")
    }
    
    /// 清除退款相關的 UserDefaults 資料
    private func clearRefundUserDefaults() {
//        UserDefaults.AccountInfo.remove(forKey: .isInitiator)
//        UserDefaults.AccountInfo.remove(forKey: .isConfirm)
//        UserDefaults.AccountInfo.remove(forKey: .isAllConfirm)
//        UserDefaults.AccountInfo.remove(forKey: .refundCode)
//        UserDefaults.AccountInfo.remove(forKey: .deviceCode)
//        UserDefaults.AccountInfo.remove(forKey: .displayName)
    }
    
    // MARK: - 其他委派方法
    
    /// 訂閱主題結果
    func mqtt(_ mqtt: CocoaMQTT, didSubscribeTopics success: NSDictionary, failed: [String]) {
        stopTimer()
        print("✅ 訂閱成功: \(success)")
        if !failed.isEmpty {
            print("❌ 訂閱失敗: \(failed)")
            MBProgressHUD.clearHUD()
            onErrorAlert?("Error：Q5")
        }else{
            // 記錄成功的訂閱
            for (topic, _) in success {
                if let topicString = topic as? String {
                    completedSubscriptions.insert(topicString)
                }
            }
            // 檢查是否全部完成
            if completedSubscriptions == expectedSubscriptions {
                completedSubscriptions.removeAll()
                MBProgressHUD.clearHUD()
                print("所有訂閱都已完成")
                onSuccess?()
            }
        }
    }
    
    /// 取消訂閱主題
    func mqtt(_ mqtt: CocoaMQTT, didUnsubscribeTopics topics: [String]) {
        print("📤 已取消訂閱: \(topics)")
    }
    
    /// 取消訂閱主題（單一）
    func mqtt(_ mqtt: CocoaMQTT, didUnsubscribeTopic topic: String) {
        print("📤 已取消訂閱: \(topic)")
    }
    
    /// MQTT Ping（心跳檢測）
    func mqttDidPing(_ mqtt: CocoaMQTT) {
        // 定期發送 Ping 以保持連線
    }
    
    /// MQTT Pong（心跳回應）
    func mqttDidReceivePong(_ mqtt: CocoaMQTT) {
        // 收到 Pong 回應
    }
    
    /// MQTT 斷線
    func mqttDidDisconnect(_ mqtt: CocoaMQTT, withError err: Error?) {
        if let error = err {
            print("❌ MQTT 斷線，錯誤: \(error.localizedDescription)")
        } else {
            print("📡 MQTT 已斷線")
        }
        MBProgressHUD.clearHUD()
//        onErrorAlert?("斷線：Q4")
    }
}

// MARK: - 擴展

extension Data {
    /// 將 Data 格式化為易讀的 JSON 字串
    /// - Returns: 格式化後的 JSON 字串
    func prettyPrintedJSONString() -> String {
        guard let jsonObject = try? JSONSerialization.jsonObject(with: self, options: []),
              let jsonData = try? JSONSerialization.data(withJSONObject: jsonObject, options: [.prettyPrinted]),
              let prettyJSONString = String(data: jsonData, encoding: .utf8) else {
            print("❌ JSON 格式化失敗")
            return ""
        }
        print(prettyJSONString)
        return prettyJSONString
    }
}
