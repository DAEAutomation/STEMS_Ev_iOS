//
//  LoginViewModel.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/7/23.
//

import SwiftUI
import MBProgressHUD
import LocalAuthentication

class LoginViewModel: ObservableObject {
    private let authManager = AuthenticationManager.shared
    @Published var accountTf: String = ""
    @Published var pwTf: String = ""
    @Published var isAuthenticated = false
    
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
    
    
    @MainActor
    func signInByBiometrics() async -> (isSuccess: Bool, message: String) {

        MBProgressHUD.showWait()
        defer { MBProgressHUD.clearHUD() } // 確保函數結束時一定會執行
        do {
            let login_account = authManager.getUserName()
            let login_pw = authManager.getPassword()
            // 等待網路請求完成
            let success = try await NetworkController.shared.accountLogin(email: login_account ?? "", password: login_pw ?? "")
            if success.result == true {
                if success.data != nil {
                    let refresh_token = success.data?.refresh_token ?? ""
                    let access_token = success.data?.access_token ?? ""
                    self.authManager.saveTokens(accessToken: access_token, refreshToken: refresh_token)
                    print(">> accessToken = \(access_token)")
                    print(">> refreshToken = \(refresh_token)")
                    self.authManager.saveCredentials(username: login_account ?? "", password: login_pw ?? "")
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
    
    func setRememberLoginInfo(flag: Bool) {
        if flag == true {
            accountTf = authManager.getUserName() ?? ""
            pwTf = authManager.getPassword() ?? ""
        }else{
            accountTf = ""
            pwTf = ""
        }
        
    }
    
    @MainActor
    func checkBiometricsAndAuthentication() async -> (isOK: Bool, message: String) {
        let localAuthContext = LAContext()
        var authError: NSError?
        let reason = "需要驗證您的身份以登入應用程式"
        if localAuthContext.canEvaluatePolicy(LAPolicy.deviceOwnerAuthenticationWithBiometrics, error: &authError) {
            if UserDefaults.EvInfo.boolValue(for: .E10) == true {
                do {
                    // 使用 async/await 方式
                    let success = try await localAuthContext.evaluatePolicy(
                        .deviceOwnerAuthentication,
                        localizedReason: reason
                    )
                    
                    if success {
                        return (true, "")
                    } else {
                        return (false, "驗證失敗")
                    }
                } catch {
                    let message = error.localizedDescription
                    return (false, message)
                }
                
            }else{
                return (false, "BiometricLoginNotEnabled".localized())
            }
        }else{
            return (false, "BiometricNotSupportedOrDisabled".localized())
        }
    }
    
    @MainActor
    func checkBiometrics() async -> (isOK: Bool, message: String) {
        let localAuthContext = LAContext()
        var authError: NSError?
        if localAuthContext.canEvaluatePolicy(LAPolicy.deviceOwnerAuthenticationWithBiometrics, error: &authError) {
            if UserDefaults.EvInfo.boolValue(for: .E10) == true {
                return (true, "")
                
            }else{
                return (false, "BiometricLoginNotEnabled".localized())
            }
        }else{
            return (false, "BiometricNotSupportedOrDisabled".localized())
        }
    }
    
    @MainActor
    func performBiometricsAuthentication() async -> (isOK: Bool, message: String) {
        let localAuthContext = LAContext()
        let reason = "需要驗證您的身份以登入應用程式"
        do {
            // 使用 async/await 方式
            let success = try await localAuthContext.evaluatePolicy(
                .deviceOwnerAuthentication,
                localizedReason: reason
            )
            
            if success {
                return (true, "")
            } else {
                return (false, "驗證失敗")
            }
        } catch {
            let message = error.localizedDescription
            return (false, message)
        }
    }
}
