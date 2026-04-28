//
//  CreditBindingViewModel.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/10/14.
//

import SwiftUI

class CreditBindingViewModel: ObservableObject {
    
    @Published var depositCode: String = ""
    @Published var creditMethod: Int = 1    // 1: credit 2:refund
//    @Published var onShowAlert: ((String) -> Void)?
//    var onNextPageAction: ((_ connectedMsg: String, _ depositName: String, _ depositAmount: String, _ maxCreditAmount: String) -> Void)?
//    
    @Published var connectedMessage: String = ""
    @Published var depositName: String = ""
    @Published var depositAmount: String = ""
    @Published var maxCreditAmount: String = ""
    @Published var shouldNavigateToNextPage: Bool = false
    @Published var errorMessage: String = ""
    @Published var shouldShowError: Bool = false
    
    init()  {
        
        let name = NSNotification.Name(rawValue: "MQTTReceiveMag")
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleNotification(_:)),
            name: name,
            object: nil
        )
    }
    func credit() {
        print("====\(depositCode)")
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
        print("===\(depositCode) -- \(deviceCode)")
        MqttManager.shared.transaction(depositCode: depositCode, deviceCode: deviceCode)
    }
    
    func mqttDisconnect() {
        MqttManager.shared.disconnect()
    }
    
    //MARK: - Notification
    
    @objc func handleNotification(_ notification: Notification) {
        guard let userInfo = notification.userInfo as? [String: AnyObject],
              let jsonData = userInfo["message"] as? [String: AnyObject],
              let topic = userInfo["topic"] as? String,
              let mqttTopic = userInfo["mqtt_topic"] as? String,
              let macAddress = userInfo["mac_address"] as? String,
              let id = userInfo["client_id"] as? String else {return}
        let topic_server = "\(mqttTopic)/\(macAddress)/\(id)/server"

        
        if topic == "\(topic_server)/response/transaction" || topic == "\(topic_server)/response/refund-transaction" {
            if let result = jsonData["result"] as? Bool {
                if result {
                    //print("mqtt content: \(jsonData)")
                    guard let data = jsonData["data"] as? [String:Any] else { return }
                    guard let depositName = data["deposit-name"] as? String else { return }
                    
                    guard let device = data["device"] as? [String:Any] else { return }
                    guard let creditValue = device["credit-value"] as? String else { return }
                    guard let displayName = device["display-name"] as? String else { return }
                    guard let rate = device["rate"] as? String else { return }
                    let maxCreditAmount = device["max-credit-amount"] as? Int ?? 0
                    let refundAmount = device["amount"] as? Int ?? 0

                    DispatchQueue.main.async { [weak self] in
                        
                        guard let self = self else { return }
                        
                        self.depositName = depositName
                        self.depositAmount = creditValue
                        self.maxCreditAmount = processAmount(valueString: String(maxCreditAmount))
                        
                        
                        var msgDialog = ""
                        //"請依儲值機指示操作\n單次最高儲值為\(maxCreditAmount)元"
                        let appLang = "zh-Hant"
                        if self.creditMethod == 1{
                            
                            if (appLang == "en"){
                                msgDialog = "FollowTheInstructionsByKiosk".localized() + "\n" + "MaxTopUpAmountIs".localized() + " $\(self.maxCreditAmount) " + "CurrencyUnit".localized();
                            }else{
                                msgDialog = "FollowTheInstructionsByKiosk".localized() + "\n" + "MaxTopUpAmountIs".localized() + " \(self.maxCreditAmount) " + "CurrencyUnit".localized();
                            }
                        }else{
                            msgDialog = "FollowTheInstructionsByKiosk".localized()
                        }
                        self.connectedMessage = "\("KioskConnected".localized())\n\(msgDialog)"
                        self.shouldNavigateToNextPage = true
                    }
                    
                } else {
                    if let message = jsonData["message"] as? String {
                        DispatchQueue.main.async { [weak self] in
                            self?.errorMessage = message
                            self?.shouldShowError = true
                        }
                    }
                }
            } else {
                if let message = jsonData["message"] as? String {
                    DispatchQueue.main.async { [weak self] in
                        if message == "No such deposit machine" {
                            self?.errorMessage = "\("KioskNoError".localized()) \("ConncetionFailed".localized())"
                        } else {
                            self?.errorMessage = message
                        }
                        self?.shouldShowError = true
                    }
                }
            }
        }
    }
    
    //MARK: - Assistant Methods
    
    //處理金額顯示 (四捨五入，但小於1時無需四捨五入直接小數點兩位顯示即可)
    fileprivate func processAmount(valueString:String) -> String {
        guard let value = Double(valueString) else {
            return "0"
        }
        
        let formatter = NumberFormatter()
        formatter.usesGroupingSeparator = true
        formatter.groupingSeparator = ","
        formatter.decimalSeparator = "."
        formatter.locale = Locale(identifier: "en")
        
        if value >= 1 {
            // 大於等於 1：四捨五入到整數
            // 顯示整數，帶千分位
            formatter.minimumFractionDigits = 0
            formatter.maximumFractionDigits = 0
            return formatter.string(from: NSNumber(value: value)) ?? "0"
        } else if value > 0 {
            // 大於 0 但小於 1：顯示小數點後兩位
            // 顯示小數點後兩位，帶千分位
            formatter.minimumFractionDigits = 0
            formatter.maximumFractionDigits = 2
            return formatter.string(from: NSNumber(value: value)) ?? "0"
        } else {
            // 等於 0
            return "0"
        }
    }
}
