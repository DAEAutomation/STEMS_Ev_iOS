//
//  CreditInfoViewModel.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/9/8.
//

import SwiftUI

class CreditInfoViewModel: ObservableObject {
    
    @Published var depositCode: String = ""
    @Published var isShowAlert: Bool = false
    @Published var topUpAmount: Int = 0
    
    @Published var alertMessage: String = ""
    @Published var shouldShowAlert: Bool = false
    
    private var creditAmount = 0
    private var isRecept = false
    
    init()  {
        
        let name = NSNotification.Name(rawValue: "MQTTReceiveMag")
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleNotification(_:)),
            name: name,
            object: nil
        )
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
    
    
    
    //MARK: - Notification
    
    @objc func handleNotification(_ notification: Notification) {
        guard let userInfo = notification.userInfo as? [String: AnyObject],
              let jsonData = userInfo["message"] as? [String: AnyObject],
              let topic = userInfo["topic"] as? String,
              let mqttTopic = userInfo["mqtt_topic"] as? String,
              let macAddress = userInfo["mac_address"] as? String,
              let id = userInfo["client_id"] as? String else {return}
        let topic_server = "\(mqttTopic)/\(macAddress)/\(id)/server"
        
        if let message = jsonData["message"] as? String {
            if message == "No such deposit machine" {
                DispatchQueue.main.async { [weak self] in
                    self?.alertMessage = message
                    self?.shouldShowAlert = true
                }
                return
            }
        }
        
        if (topic == "\(topic_server)/request/transaction-receipted") {
            if let amt = jsonData["tx-amt"] as? Int {
                print("mqtt amt:\(amt)")
                guard let resultCode = jsonData["tx-response-code"] as? String else { return }
                print("mqtt amt code:\(resultCode)")
                if resultCode == "0000" {
                    if amt > 0 {
                        self.isRecept = true
                        
                        guard let txState = jsonData["tx-state"] as? Int else { return }
                        print("mqtt state:\(txState)")
                        guard let paymentType = jsonData["payment-type"] as? Int else { return }
                        if paymentType == 1 {
                            
                            if let _ = jsonData["tx-timestamp"] as? String {
                                self.creditAmount += amt
                                self.topUpAmount = self.creditAmount
                            }
                        }else if paymentType >= 2 && paymentType <= 3 {
                            if let _ = jsonData["tx-timestamp"] as? String {
                                self.creditAmount = amt
                                self.topUpAmount = self.creditAmount
                               
                            }
                        }
                    }
                } else {
                    DispatchQueue.main.async { [weak self] in
                        self?.alertMessage = "TransactionCancellation".localized()
                        self?.shouldShowAlert = true
                    }
                }
            } else {
                DispatchQueue.main.async { [weak self] in
                    self?.alertMessage = "TransactionCancellation".localized()
                    self?.shouldShowAlert = true
                }
            }
                
        }else if (topic == "\(topic_server)/request/transaction-result"){
            if let data = jsonData["data"] as? [String:String] {
                if let creditValue = data["credit-value "] {
                    if let result = jsonData["result"] as? Bool {
                        if result {
                            
                            print("mqtt 儲值成功, 儲值完餘額:\(creditValue)")
                            
                        }
                    }
                }
            }
        }else if (topic == "\(topic_server)/request/transaction-finished"){
            let timeout = jsonData["timeout"] as? Int ?? 0
            if timeout == 1 {
                DispatchQueue.main.async { [weak self] in
                    self?.alertMessage = "TransactionCancellation".localized()
                    self?.shouldShowAlert = true
                }
            }else{
                if self.isRecept {
                    DispatchQueue.main.async { [weak self] in
                        self?.alertMessage = "TransactionSuccessful".localized()
                        self?.shouldShowAlert = true
                    }
                    self.isRecept = false
                }else{
                    DispatchQueue.main.async { [weak self] in
                        self?.alertMessage = "TransactionCancellation".localized()
                        self?.shouldShowAlert = true
                    }
                }
            }
        }

    }
}
