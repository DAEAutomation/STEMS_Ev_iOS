//
//  LoginViewModel.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/7/23.
//

import SwiftUI

class LoginViewModel: ObservableObject {
    private let authManager = AuthenticationManager.shared
    @Published var accountTf: String = ""
    @Published var pwTf: String = ""
    

    func signIn(completion:@escaping(_ isSuccess:Bool, _ message:String)->Void) {

        if accountTf.isEmpty {
            completion(false,"AccountNotEntered".localized())
        }else if pwTf.isEmpty {
            completion(false,"PasswordNotEntered".localized())
        }else{
            NetworkController.shared.accountLogin(email: accountTf, password: pwTf) { result, message, loginData in
                if result == true {
                    if loginData != nil {
                        
                        let refresh_token = loginData?.refresh_token ?? ""
                        let access_token = loginData?.access_token ?? ""
                        self.authManager.saveTokens(accessToken: access_token, refreshToken: refresh_token)
                        print(">> accessToken = \(access_token)")
                        print(">> refreshToken = \(refresh_token)")
                        let account = loginData?.email ?? ""
                        let encryEmail: String = EvAES.encryptText(value: account)
                        UserDefaults.EvInfo.save(value: encryEmail, forKey: .E1)
                        
                        let name = loginData?.name ?? ""
                        let encryName: String = EvAES.encryptText(value: name)
                        UserDefaults.EvInfo.save(value: encryName, forKey: .E2)
                        
                        let mqttTopic = loginData?.mqtt?.topic ?? ""
                        let encryTopic: String = EvAES.encryptText(value: mqttTopic)
                        UserDefaults.EvInfo.save(value: encryTopic, forKey: .E3)
                        
                        let mqttHost = loginData?.mqtt?.server?.host ?? ""
                        let encryHost: String = EvAES.encryptText(value: mqttHost)
                        UserDefaults.EvInfo.save(value: encryHost, forKey: .E4)

                        let mqttPort = loginData?.mqtt?.server?.port ?? 0
                        UserDefaults.EvInfo.save(value: mqttPort, forKey: .E5)
                        
                        let memberID = loginData?.id ?? 0
                        UserDefaults.EvInfo.save(value: memberID, forKey: .E6)
                        
                        
                        
                        completion(true,message ?? "")
                    }
                }else{
                    completion(true,message ?? "")
                }
            }
        }
    }
}
