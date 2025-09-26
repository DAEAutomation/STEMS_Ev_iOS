//
//  Network.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/9/20.
//

import SwiftUI

struct NetworkController {
    
    static var shared = NetworkController()
    private init() {
    }
    
    private lazy var apiUrl = URL(string: "\(ApiDomain)ws/app.php")
    private lazy var request = URLRequest(url:apiUrl!,cachePolicy: .reloadIgnoringLocalAndRemoteCacheData,timeoutInterval: 30)
    private lazy var session = URLSession(configuration: .ephemeral)
    
    
    //MARK: - 註冊
    
    // 帳號註冊
    mutating func accountRegister(email:String, completion:@escaping(_ result: Bool?, _ message: String?) -> Void) {
        let langCode = "zh-Hant"
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.httpBody = "d=register&m=verify&email=\(email)&lang-code=\(langCode)".data(using: .utf8)
        let dataTask = session.dataTask(with: request) { (data, response, error) in
            if error == nil {
                if let data = data {
                    do {
                        let parseData = try JSONDecoder().decode(RegisterData.self, from: data)
                        let result = parseData.result
                        let message = parseData.message
                        
                        if (result == true){
                            completion(result, message)
                        }else{
                            completion(result, message)
                        }
                    }catch {
                        completion(false,"error_in_receiving_data_from_server".localized())
                    }
                }
            }else{
                completion(false,"ConfirmNetworkConnected".localized())
                print(error!)
            }
        }
        dataTask.resume()
    }
    
    // 註冊碼驗證
    mutating func accountVerification(mParameter:String, email:String, code:String, completion:@escaping(_ result:Bool?, _ message:String?) -> Void) {
        
        let langCode = "zh-Hant"
        request.httpMethod = "POST"
        request.setValue("", forHTTPHeaderField: "Accept-Language")
        request.httpBody = "d=profile-verification&m=\(mParameter)&email=\(email)&code=\(code)&lang-code=\(langCode)".data(using: .utf8)
        let dataTask = session.dataTask(with: request) { (data, response, error) in
            
            if error == nil {
                if let data = data {
                    do {
                        let parseData = try JSONDecoder().decode(RegisterData.self, from: data)
                        let result = parseData.result
                        let message = parseData.message
                        
                        if result == true {
                            completion(result,message)
                        }else{
                            completion(result, message)
                        }
                    }catch{
                        completion(false,"error_in_receiving_data_from_server".localized())
                    }
                }
            }else{
                completion(false,"ConfirmNetworkConnected".localized())
                print(error!)
            }
        }
        dataTask.resume()
    }
    
    // 重寄碼驗證
    mutating func reSendVerification(mParameter:String, email:String, completion:@escaping(_ result:Bool?, _ message:String?) -> Void) {

        let langCode = "zh-Hant"
        request.httpMethod = "POST"
        request.setValue("", forHTTPHeaderField: "Accept-Language")
        request.httpBody = "d=resend-verification&m=\(mParameter)&email=\(email)&lang-code=\(langCode)".data(using: .utf8)
        let dataTask = session.dataTask(with: request) { (data, response, error) in
            
            if error == nil {
                if let data = data {
                    do {
                        let parseData = try JSONDecoder().decode(RegisterData.self, from: data)
                        let result = parseData.result
                        let message = parseData.message
                        
                        if result == true {
                            completion(result,message)
                        }else{
                            completion(result,message)
                        }
                    }catch{
                        completion(false,"error_in_receiving_data_from_server".localized())
                        print("車主重寄註冊驗證解析錯誤")
                    }
                }
            }else{
                completion(false,"ConfirmNetworkConnected".localized())
                print("下載車主重寄註冊驗證資料失敗")
                print(error!)
            }
        }
        dataTask.resume()
    }
    
    // 完成註冊(填寫帳號密碼)
    mutating func signUpInfo(email:String, userName:String, password:String, completion:@escaping(_ result: Bool?, _ message: String?) -> Void) {
        let langCode = "zh-Hant"
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.httpBody = "d=register&m=submit&email=\(email)&username=\(userName)&password=\(password)&lang-code=\(langCode)".data(using: .utf8)
        let dataTask = session.dataTask(with: request) { (data, response, error) in
            if error == nil {
                if let data = data {
                    do {
                        let parseData = try JSONDecoder().decode(RegisterData.self, from: data)
                        let result = parseData.result
                        let message = parseData.message
                        
                        if (result == true){
                            completion(result, message)
                        }else{
                            completion(result, message)
                        }
                    }catch {
                        completion(false,"error_in_receiving_data_from_server".localized())
                    }
                }
            }else{
                completion(false,"ConfirmNetworkConnected".localized())
                print(error!)
            }
        }
        dataTask.resume()
    }
    
    //忘記密碼
    
    mutating func accountPasswordForgot(email:String, completion:@escaping(_ result: Bool?, _ message: String?) -> Void) {
        let langCode = "zh-Hant"
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.httpBody = "d=forgot-password&m=verify&email=\(email)&lang-code=\(langCode)".data(using: .utf8)
        let dataTask = session.dataTask(with: request) { (data, response, error) in
            if error == nil {
                if let data = data {
                    do {
                        let parseData = try JSONDecoder().decode(RegisterData.self, from: data)
                        let result = parseData.result
                        let message = parseData.message
                        
                        if (result == true){
                            completion(result, message)
                        }else{
                            completion(result, message)
                        }
                    }catch {
                        completion(false,"error_in_receiving_data_from_server".localized())
                    }
                }
            }else{
                completion(false,"ConfirmNetworkConnected".localized())
                print(error!)
            }
        }
        dataTask.resume()
    }
    
    //完成忘記密碼變更
    mutating func resetPasswordInfo(email:String, password:String, completion:@escaping(_ result: Bool?, _ message: String?) -> Void) {
        let langCode = "zh-Hant"
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.httpBody = "d=forgot-password&m=reset&email=\(email)&password=\(password)&lang-code=\(langCode)".data(using: .utf8)
        let dataTask = session.dataTask(with: request) { (data, response, error) in
            if error == nil {
                if let data = data {
                    do {
                        let parseData = try JSONDecoder().decode(RegisterData.self, from: data)
                        let result = parseData.result
                        let message = parseData.message
                        
                        if (result == true){
                            completion(result, message)
                        }else{
                            completion(result, message)
                        }
                    }catch {
                        completion(false,"error_in_receiving_data_from_server".localized())
                    }
                }
            }else{
                completion(false,"ConfirmNetworkConnected".localized())
                print(error!)
            }
        }
        dataTask.resume()
    }
    
    //MARK: - 登入
    
    mutating func accountLogin(email:String, password:String, completion:@escaping(_ result: Bool?, _ message: String?, _ loginData: LoginData?) -> Void) {
        let langCode = "zh-Hant"
        let appid = Bundle.main.infoDictionary?["CFBundleIdentifier"] ?? ""
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.httpBody = "d=login&email=\(email)&password=\(password)&app-id=\(appid)&lang-code=\(langCode)".data(using: .utf8)
        let dataTask = session.dataTask(with: request) { (data, response, error) in
            if error == nil {
                if let data = data {
                    do {
                        let parseData = try JSONDecoder().decode(EvLgoin.self, from: data)
                        let result = parseData.result
                        let message = parseData.message
                        let dataObject = parseData.data
                        if (result == true){
                            completion(result, message,dataObject)
                        }else{
                            completion(result, message,dataObject)
                        }
                    }catch {
                        completion(false,"error_in_receiving_data_from_server".localized(),nil)
                    }
                }
            }else{
                completion(false,"ConfirmNetworkConnected".localized(),nil)
                print(error!)
            }
        }
        dataTask.resume()
        
    }
    
    //MARK: - Refresh Token
    
    mutating func refreshToken(aToken:String, rToken:String, completion:@escaping(_ result: Bool?, _ message: String?, _ tokenData: TokenData?) -> Void) {
        let langCode = "zh-Hant"
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.setValue(aToken, forHTTPHeaderField: "Authorization")
        request.httpBody = "d=refresh&refresh-token=\(rToken)".data(using: .utf8)
        let dataTask = session.dataTask(with: request) { (data, response, error) in
            if error == nil {
                if let data = data {
                    do {
                        let parseData = try JSONDecoder().decode(EvToken.self, from: data)
                        let result = parseData.result
                        let message = parseData.message
                        let dataObject = parseData.data
                        if (result == true){
                            completion(result, message,dataObject)
                        }else{
                            completion(result, message,dataObject)
                        }
                    }catch {
                        completion(false,"error_in_receiving_data_from_server".localized(),nil)
                    }
                }
            }else{
                completion(false,"ConfirmNetworkConnected".localized(),nil)
                print(error!)
            }
        }
        dataTask.resume()
    }
    
    //MARK: - 綁定
    
    //查詢充電樁資訊
    mutating func fetchChargerInfo(accessToken:String, email:String, deviceCode:String, completion:@escaping(_ result: Bool?, _ message: String?, _ bindingData: BindingData?) -> Void) {
        let langCode = "zh-Hant"
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.setValue(accessToken, forHTTPHeaderField: "Authorization")
        request.httpBody = "d=device-binding&m=query&email=\(email)&device-code=\(deviceCode)".data(using: .utf8)
        let dataTask = session.dataTask(with: request) { (data, response, error) in
            if error == nil {
                if let data = data {
                    do {
                        let parseData = try JSONDecoder().decode(EvBinding.self, from: data)
                        let result = parseData.result
                        let message = parseData.message
                        let dataObject = parseData.data
                        if (result == true){
                            completion(result, message,dataObject)
                        }else{
                            completion(result, message,dataObject)
                        }
                    }catch {
                        completion(false,"error_in_receiving_data_from_server".localized(),nil)
                    }
                }
            }else{
                completion(false,"ConfirmNetworkConnected".localized(),nil)
                print(error!)
            }
        }
        dataTask.resume()
    }
    
    //綁定充電樁-有配對碼
    mutating func bindChargerByCaptcha(accessToken:String, email:String, memberID:String, deviceCode:String, chargerID:String, pairCaptcha:String, completion:@escaping(_ result: Bool?, _ message: String?, _ bindingData: BindingData?) -> Void) {
        let langCode = "zh-Hant"
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.setValue(accessToken, forHTTPHeaderField: "Authorization")
        request.httpBody = "d=device-binding&m=bind&email=\(email)&member-id=\(memberID)&device-code=\(deviceCode)&charger-id=\(chargerID)&pair-captcha=\(pairCaptcha)".data(using: .utf8)
        let dataTask = session.dataTask(with: request) { (data, response, error) in
            if error == nil {
                if let data = data {
                    do {
                        let parseData = try JSONDecoder().decode(EvBinding.self, from: data)
                        let result = parseData.result
                        let message = parseData.message
                        let dataObject = parseData.data
                        if (result == true){
                            completion(result, message,dataObject)
                        }else{
                            completion(result, message,dataObject)
                        }
                    }catch {
                        completion(false,"error_in_receiving_data_from_server".localized(),nil)
                    }
                }
            }else{
                completion(false,"ConfirmNetworkConnected".localized(),nil)
                print(error!)
            }
        }
        dataTask.resume()
    }
    
    //綁定充電樁-無配對碼
    mutating func bindCharger(accessToken:String, email:String, memberID:String, deviceCode:String, chargerID:String, completion:@escaping(_ result: Bool?, _ message: String?, _ bindingData: BindingData?) -> Void) {
        let langCode = "zh-Hant"
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.setValue(accessToken, forHTTPHeaderField: "Authorization")
        request.httpBody = "d=device-binding&m=bind&email=\(email)&member-id=\(memberID)&device-code=\(deviceCode)&charger-id=\(chargerID)".data(using: .utf8)
        let dataTask = session.dataTask(with: request) { (data, response, error) in
            if error == nil {
                if let data = data {
                    do {
                        let parseData = try JSONDecoder().decode(EvBinding.self, from: data)
                        let result = parseData.result
                        let message = parseData.message
                        let dataObject = parseData.data
                        if (result == true){
                            completion(result, message,dataObject)
                        }else{
                            completion(result, message,dataObject)
                        }
                    }catch {
                        completion(false,"error_in_receiving_data_from_server".localized(),nil)
                    }
                }
            }else{
                completion(false,"ConfirmNetworkConnected".localized(),nil)
                print(error!)
            }
        }
        dataTask.resume()
    }
    
    // 解除綁定充電樁
    
    mutating func unbindCharger(accessToken:String, email:String, memberID:String, deviceCode:String, chargerID:String, completion:@escaping(_ result: Bool?, _ message: String?, _ bindingData: BindingData?) -> Void) {
        let langCode = "zh-Hant"
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.setValue(accessToken, forHTTPHeaderField: "Authorization")
        request.httpBody = "d=device-binding&m=unbind&email=\(email)&member-id=\(memberID)&device-code=\(deviceCode)&charger-id=\(chargerID)".data(using: .utf8)
        let dataTask = session.dataTask(with: request) { (data, response, error) in
            if error == nil {
                if let data = data {
                    do {
                        let parseData = try JSONDecoder().decode(EvBinding.self, from: data)
                        let result = parseData.result
                        let message = parseData.message
                        let dataObject = parseData.data
                        if (result == true){
                            completion(result, message,dataObject)
                        }else{
                            completion(result, message,dataObject)
                        }
                    }catch {
                        completion(false,"error_in_receiving_data_from_server".localized(),nil)
                    }
                }
            }else{
                completion(false,"ConfirmNetworkConnected".localized(),nil)
                print(error!)
            }
        }
        dataTask.resume()
    }
}
