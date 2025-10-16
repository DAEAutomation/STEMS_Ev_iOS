//
//  LoginViewModel.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/7/23.
//

import SwiftUI
import MBProgressHUD

class LoginViewModel: ObservableObject {
    private let authManager = AuthenticationManager.shared
    @Published var accountTf: String = ""
    @Published var pwTf: String = ""
    
    @MainActor
    func signIn() async -> (isSuccess: Bool, message: String) {

        if accountTf.isEmpty {
            return(false,"AccountNotEntered".localized())
        }else if pwTf.isEmpty {
            return(false,"PasswordNotEntered".localized())
        }else{
            MBProgressHUD.showWait()
            defer { MBProgressHUD.clearHUD() } // 確保函數結束時一定會執行
            do {
                // 等待網路請求完成
                let success = try await NetworkController.shared.accountLogin(email: accountTf, password: pwTf)
                if success.result == true {
                    if success.data != nil {
                        let refresh_token = success.data?.refresh_token ?? ""
                        let access_token = success.data?.access_token ?? ""
                        self.authManager.saveTokens(accessToken: access_token, refreshToken: refresh_token)
                        print(">> accessToken = \(access_token)")
                        print(">> refreshToken = \(refresh_token)")
                        self.authManager.saveCredentials(username: accountTf, password: pwTf)
                        let account = success.data?.email ?? ""
                        let encryEmail: String = EvAES.encryptText(value: account)
                        UserDefaults.EvInfo.save(value: encryEmail, forKey: .E1)
                        
                        let name = success.data?.name ?? ""
                        let encryName: String = EvAES.encryptText(value: name)
                        UserDefaults.EvInfo.save(value: encryName, forKey: .E2)
                        
                        let mqttTopic = success.data?.mqtt?.topic ?? ""
                        let encryTopic: String = EvAES.encryptText(value: mqttTopic)
                        UserDefaults.EvInfo.save(value: encryTopic, forKey: .E3)
                        
                        let mqttHost = success.data?.mqtt?.server?.host ?? ""
                        let encryHost: String = EvAES.encryptText(value: mqttHost)
                        UserDefaults.EvInfo.save(value: encryHost, forKey: .E4)

                        let mqttPort = success.data?.mqtt?.server?.port ?? 0
                        UserDefaults.EvInfo.save(value: mqttPort, forKey: .E5)
                        
                        let memberID = success.data?.id ?? 0
                        UserDefaults.EvInfo.save(value: memberID, forKey: .E6)
                        
                        let mqttUserName = success.data?.mqtt?.server?.username ?? ""
                        let mqttPassword = success.data?.mqtt?.server?.password ?? ""
                        self.authManager.saveMqttCredentials(username: mqttUserName, password: mqttPassword)
                        
                        let chaegers = success.data?.chargers?.count ?? 0
                        if chaegers > 0 {
                            let chaegerArray = success.data?.chargers
                            let macAddress = chaegerArray?[0].mac_address ?? ""
                            let encryMacAddress = EvAES.encryptText(value: macAddress)
                            UserDefaults.EvInfo.save(value: encryMacAddress, forKey: .E7)
                        }
                        
                        return (true, "")
                    }else{
                        return (false, "登入資料為空")
                    }
                    
                } else {
                    return (false, success.message ?? "未知錯誤")
                }
                
            }catch {
                return (false, error.localizedDescription)
            }
        }
    }
    
    func setRememberLoginInfo(flag: Bool) {
        if flag == true {
            accountTf = authManager.getUserName() ?? ""
            pwTf = authManager.getPassword() ?? ""
        }else{
            accountTf = ""
            pwTf = ""
        }
        
    }
}
