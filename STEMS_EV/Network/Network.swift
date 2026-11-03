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
    
    private var apiURL: URL {
        guard let url = URL(string: "\(ApiDomain)ws/app.php") else {
            fatalError("Invalid API domain")
        }
        return url
    }
    
    private let session = URLSession(configuration: .ephemeral)
    
    private func createBaseRequest() -> URLRequest {
        URLRequest(
            url: apiURL,
            cachePolicy: .reloadIgnoringLocalAndRemoteCacheData,
            timeoutInterval: 30
        )
    }
    
    // 組 x-www-form-urlencoded body，每個值都做 percent-encode，避免 email 的「+」或密碼的「&」「=」「%」被後端解析錯誤
    private func formBody(_ params: KeyValuePairs<String, Any>) -> Data? {
        let allowed = CharacterSet(charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~")
        return params.map { key, value in
            let encoded = "\(value)".addingPercentEncoding(withAllowedCharacters: allowed) ?? ""
            return "\(key)=\(encoded)"
        }
        .joined(separator: "&")
        .data(using: .utf8)
    }
    
    enum NetworkError: Error {
        case noData
        case decodingError(String)
        case networkError(Error)
    }
    
    //MARK: - Service Check
    
    func serviceCheck() async throws -> EvServiceChecck {
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.httpBody = formBody(["d": "service-check", "app-id": "com.dae.STEMS-EV"])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(EvServiceChecck.self, from: data)
            return parseData
            
        }catch let error as DecodingError {
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            throw NetworkError.networkError(error)
        }
    }
    
    //MARK: - 方案取得
    
    func fetchPlanData(email:String) async throws -> EvPlan {
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.httpBody = formBody(["d": "plans", "email": email])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(EvPlan.self, from: data)
            return parseData
            
        }catch let error as DecodingError {
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            throw NetworkError.networkError(error)
        }
    }
    
    
    //MARK: - 註冊
    
    // 帳號註冊
    func accountRegister(email:String) async throws -> RegisterData {
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.httpBody = formBody(["d": "register", "m": "verify", "email": email, "lang-code": langCode])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(RegisterData.self, from: data)
            return parseData
            
        }catch let error as DecodingError {
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            throw NetworkError.networkError(error)
        }
    }
    
    // 註冊碼驗證
    func accountVerification(mParameter:String, email:String, code:String) async throws -> RegisterData {
        
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue("", forHTTPHeaderField: "Accept-Language")
        request.httpBody = formBody(["d": "profile-verification", "m": mParameter, "email": email, "code": code, "lang-code": langCode])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(RegisterData.self, from: data)
            return parseData
            
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
    }
    
    // 重寄碼驗證
    func reSendVerification(mParameter:String, email:String) async throws -> RegisterData {

        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue("", forHTTPHeaderField: "Accept-Language")
        request.httpBody = formBody(["d": "resend-verification", "m": mParameter, "email": email, "lang-code": langCode])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(RegisterData.self, from: data)
            return parseData
            
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
    }
    
    // 完成註冊(填寫帳號密碼)
    func signUpInfo(email:String, userName:String, password:String) async throws -> RegisterData {
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.httpBody = formBody(["d": "register", "m": "submit", "email": email, "username": userName, "password": password, "lang-code": langCode])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(RegisterData.self, from: data)
            return parseData
            
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
    }
    
    //忘記密碼
    
    func accountPasswordForgot(email:String) async throws -> RegisterData {
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.httpBody = formBody(["d": "forgot-password", "m": "verify", "email": email, "lang-code": langCode])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(RegisterData.self, from: data)
            return parseData
            
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
    }
    
    //完成忘記密碼變更
    func resetPasswordInfo(email:String, password:String) async throws -> RegisterData {
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.httpBody = formBody(["d": "forgot-password", "m": "reset", "email": email, "password": password, "lang-code": langCode])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(RegisterData.self, from: data)
            return parseData
            
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
    }
    
    //MARK: - 登入
    
    func accountLogin(email:String, password:String) async throws -> EvLgoin {
        let langCode = "zh-Hant"
        let appid = Bundle.main.infoDictionary?["CFBundleIdentifier"] ?? ""
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.httpBody = formBody(["d": "login", "email": email, "password": password, "app-id": appid, "lang-code": langCode])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(EvLgoin.self, from: data)
            
            return parseData
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
    }
    
    //MARK: - 登出
    
    func accountLogout(rToken:String, aEmail:String) async throws -> EvToken {
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.httpBody = formBody(["d": "logout", "refresh-token": rToken, "email": aEmail])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(EvToken.self, from: data)
            
            return parseData
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
        
    }
    
    //MARK: - Refresh Token
    
    func refreshToken(aToken:String, rToken:String, aEmail:String) async throws -> EvToken {
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.setValue(aToken, forHTTPHeaderField: "Authorization")
        request.httpBody = formBody(["d": "refresh", "refresh-token": rToken, "email": aEmail])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(EvToken.self, from: data)
            
            return parseData
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
        
    }
    
    //MARK: - Charger Device
    
    //單一裝置查詢
    func fetchSingleDeviceData(accessToken:String, email:String, deviceCode:String) async throws -> EvSingleDevice {
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.setValue(accessToken, forHTTPHeaderField: "Authorization")
        request.httpBody = formBody(["d": "device", "m": "query", "email": email, "device-code": deviceCode])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(EvSingleDevice.self, from: data)
            
            return parseData
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
    }
    
    //列出全部裝置
    func fetchMultipleDeviceData(accessToken:String, email:String) async throws -> EvMultipleDevice {
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.setValue(accessToken, forHTTPHeaderField: "Authorization")
        request.httpBody = formBody(["d": "device", "m": "list", "email": email])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(EvMultipleDevice.self, from: data)
            
            return parseData
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
    }
    
    //更新裝置狀態(開關機)
    func updateSingleDevice(accessToken:String, email:String, deviceCode:String, mode:Int) async throws -> EvUpdateSingleDevice {
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.setValue(accessToken, forHTTPHeaderField: "Authorization")
        request.httpBody = formBody(["d": "device", "m": "update", "email": email, "device-code": deviceCode, "mode": mode])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(EvUpdateSingleDevice.self, from: data)
            
            return parseData
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
    }
    
    
    //MARK: - 綁定
    
    //查詢充電樁資訊
    func fetchChargerInfo(accessToken:String, email:String, deviceCode:String) async throws -> EvChargerInfo {
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.setValue(accessToken, forHTTPHeaderField: "Authorization")
        request.httpBody = formBody(["d": "device-binding", "m": "query", "email": email, "device-code": deviceCode])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(EvChargerInfo.self, from: data)
            
            return parseData
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
    }
    
    //綁定充電樁-有配對碼
    func bindChargerByCaptcha(accessToken:String, email:String, memberID:Int, deviceCode:String, chargerID:Int, pairCaptcha:String) async throws -> EvBinding {
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.setValue(accessToken, forHTTPHeaderField: "Authorization")
        request.httpBody = formBody(["d": "device-binding", "m": "bind", "email": email, "member-id": memberID, "device-code": deviceCode, "charger-id": chargerID, "pair-captcha": pairCaptcha])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(EvBinding.self, from: data)
            
            return parseData
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
    }
    
    //綁定充電樁-無配對碼
    func bindCharger(accessToken:String, email:String, memberID:Int, deviceCode:String, chargerID:Int) async throws -> EvBinding  {
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.setValue(accessToken, forHTTPHeaderField: "Authorization")
        request.httpBody = formBody(["d": "device-binding", "m": "bind", "email": email, "member-id": memberID, "device-code": deviceCode, "charger-id": chargerID])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(EvBinding.self, from: data)
            
            return parseData
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
    }
    
    // 解除綁定充電樁
    func unbindCharger(accessToken:String, email:String, memberID:Int, deviceCode:String, chargerID:Int) async throws -> EvBinding {
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.setValue(accessToken, forHTTPHeaderField: "Authorization")
        request.httpBody = formBody(["d": "device-binding", "m": "unbind", "email": email, "member-id": memberID, "device-code": deviceCode, "charger-id": chargerID])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(EvBinding.self, from: data)
            
            return parseData
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
    }
    
    //MARK: - Data
    
    func fetchElectricityUsage(accessToken:String, email:String, deviceCode:String) async throws -> EvData{
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.setValue(accessToken, forHTTPHeaderField: "Authorization")
        request.httpBody = formBody(["d": "data", "email": email, "device-code": deviceCode])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(EvData.self, from: data)
            
            return parseData
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
    }
    
    //MARK: - Config
    
    // 更改姓名
    func changeName(accessToken:String, email:String, aName:String) async throws -> EvConfig {
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.setValue(accessToken, forHTTPHeaderField: "Authorization")
        request.httpBody = formBody(["d": "config", "email": email, "name": aName])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(EvConfig.self, from: data)
            
            return parseData
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
    }
    
    // 更改密碼
    func changePassword(accessToken:String, email:String, aPw:String) async throws -> EvConfig {
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.setValue(accessToken, forHTTPHeaderField: "Authorization")
        request.httpBody = formBody(["d": "config", "email": email, "password": aPw])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(EvConfig.self, from: data)
            
            return parseData
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
    }
    
    // 驗證密碼
    func pwAuthentication(accessToken:String, email:String, aPw:String) async throws -> EvConfig {
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.setValue(accessToken, forHTTPHeaderField: "Authorization")
        request.httpBody = formBody(["d": "authentication", "email": email, "password": aPw])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(EvConfig.self, from: data)
            
            return parseData
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
    }
    
    // 刪除帳號
    func deleteAccount(aToken:String, rToken:String, aEmail:String) async throws -> EvConfig {
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(aToken, forHTTPHeaderField: "Authorization")
        request.httpBody = formBody(["d": "destroy", "refresh-token": rToken, "email": aEmail])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(EvConfig.self, from: data)
            
            return parseData
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
        
    }
    
    //MARK: - 通知
    
    func fetchNotification(accessToken:String, email:String, memberID:Int) async throws -> EvNotification {
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.setValue(accessToken, forHTTPHeaderField: "Authorization")
        request.httpBody = formBody(["d": "alert-history", "email": email, "member-id": memberID])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(EvNotification.self, from: data)
            
            return parseData
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
    }
    
    //MARK: -  推播金鑰
    
    func sendFCMToken(accessToken:String, email:String, token:String, memberID:Int) async throws -> EvPushNotificationToken {
        let langCode = "zh-Hant"
        var appId = ""
        if let appid = Bundle.main.infoDictionary?["CFBundleIdentifier"] as? String {
            appId = appid
        }
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.setValue(accessToken, forHTTPHeaderField: "Authorization")
        request.httpBody = formBody(["d": "push-notification-token", "email": email, "member-id": memberID, "app-id": appId, "os-type": "2", "app-token": token])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(EvPushNotificationToken.self, from: data)
            return parseData
            
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
    }
    
    //MARK: - 充電紀錄
    
    func chargingHistory(accessToken:String, email:String, deviceCode:String) async throws -> EvChargingHistory {
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.setValue(accessToken, forHTTPHeaderField: "Authorization")
        request.httpBody = formBody(["d": "charging-session", "m": "list", "email": email, "device-code": deviceCode])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(EvChargingHistory.self, from: data)
            
            return parseData
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
    }
    
    //MARK: - 儲值紀錄
    
    func topUpHistory(accessToken:String, email:String, deviceCode:String) async throws -> EvTopUpHistory {
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.setValue(accessToken, forHTTPHeaderField: "Authorization")
        request.httpBody = formBody(["d": "deposit-record", "m": "list", "email": email, "device-code": deviceCode])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(EvTopUpHistory.self, from: data)
            
            return parseData
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
    }
    
    //MARK: - 用量紀錄
    
    func useSummaryHistory(accessToken:String, email:String, deviceCode:String) async throws -> EvUseSummaryHistory {
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.setValue(accessToken, forHTTPHeaderField: "Authorization")
        request.httpBody = formBody(["d": "usage-summary", "email": email, "device-code": deviceCode])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(EvUseSummaryHistory.self, from: data)
            
            return parseData
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
    }
    
    func useHistory(accessToken:String, email:String, deviceCode:String, beginDate:String, endDate:String) async throws -> EvUseHistory {
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.setValue(accessToken, forHTTPHeaderField: "Authorization")
        request.httpBody = formBody(["d": "consumption-record", "m": "list", "email": email, "device-code": deviceCode, "begin-date": beginDate, "end-date": endDate])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(EvUseHistory.self, from: data)
            
            return parseData
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
    }
    
    
    //MARK: - 預約紀錄
    
    func reservationHistory(accessToken:String, email:String) async throws -> EvReservationHistory {
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.setValue(accessToken, forHTTPHeaderField: "Authorization")
        request.httpBody = formBody(["d": "charging-reservation", "m": "history", "email": email])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(EvReservationHistory.self, from: data)
            
            return parseData
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
    }
    
    func reservationHistoryByDevice(accessToken:String, email:String, deviceCode:String) async throws -> EvReservationHistory {
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.setValue(accessToken, forHTTPHeaderField: "Authorization")
        request.httpBody = formBody(["d": "charging-reservation", "m": "history", "email": email, "device-code": deviceCode])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(EvReservationHistory.self, from: data)
            
            return parseData
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
    }
    
    //MARK: - 費率
    
    func rateInfo(accessToken:String, email:String, deviceCode:String) async throws -> EvRate {
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.setValue(accessToken, forHTTPHeaderField: "Authorization")
        request.httpBody = formBody(["d": "rate-info", "m": "schedule", "email": email, "device-code": deviceCode])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(EvRate.self, from: data)
            
            return parseData
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
    }
    
    //MARK: - 預約
    
    //我的車位列表
    
    func myParkingSpaceList(accessToken:String, email:String) async throws -> EvMyParkingSpace {
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.setValue(accessToken, forHTTPHeaderField: "Authorization")
        request.httpBody = formBody(["d": "charging-reservation", "m": "spaces", "email": email])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(EvMyParkingSpace.self, from: data)
            
            return parseData
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
    }
    
    func myParkingSpaceByDeviceCode(accessToken:String, email:String, deviceCode:String) async throws -> EvMyParkingSpace {
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.setValue(accessToken, forHTTPHeaderField: "Authorization")
        request.httpBody = formBody(["d": "charging-reservation", "m": "spaces", "email": email, "device-code": deviceCode])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(EvMyParkingSpace.self, from: data)
            
            return parseData
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
    }
    
    //我的預約清單
    
    func myReservationList(accessToken:String, email:String) async throws -> EvReservationList {
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.setValue(accessToken, forHTTPHeaderField: "Authorization")
        request.httpBody = formBody(["d": "charging-reservation", "m": "my-list", "email": email])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(EvReservationList.self, from: data)
            
            return parseData
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
    }
    
    func myReservationList(accessToken:String, email:String, spaceID:Int) async throws -> EvReservationList {
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.setValue(accessToken, forHTTPHeaderField: "Authorization")
        request.httpBody = formBody(["d": "charging-reservation", "m": "my-list", "email": email, "space-id": spaceID])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(EvReservationList.self, from: data)
            
            return parseData
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
    }
    
    //可用日期
    
    func availableDates(accessToken:String, email:String, spaceID:Int) async throws -> EvAvailableDates {
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.setValue(accessToken, forHTTPHeaderField: "Authorization")
        request.httpBody = formBody(["d": "charging-reservation", "m": "settings", "email": email, "space-id": spaceID])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(EvAvailableDates.self, from: data)
            
            return parseData
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
    }
    
    //可用時段
    
    func availableTimeSlot(accessToken:String, email:String, spaceID:Int, dateTimeSt:String, startTime:String) async throws -> EvAvailableTimeSlot {
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.setValue(accessToken, forHTTPHeaderField: "Authorization")
        request.httpBody = formBody(["d": "charging-reservation", "m": "available-slots", "email": email, "space-id": spaceID, "date": dateTimeSt, "start-time": startTime])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(EvAvailableTimeSlot.self, from: data)
            
            return parseData
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
    }
    
    //建立預約
    
    func createReservation(accessToken:String, email:String, spaceID:Int, startDate:String, endDate:String, startTime:String, endTime:String) async throws -> EvCreateReservation {
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.setValue(accessToken, forHTTPHeaderField: "Authorization")
        request.httpBody = formBody(["d": "charging-reservation", "m": "create", "email": email, "space-id": spaceID, "date": startDate, "end-date": endDate, "start-time": startTime, "end-time": endTime])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(EvCreateReservation.self, from: data)
            
            return parseData
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
    }
    
    //取消預約
    
    func cancelReservation(accessToken:String, email:String, reservationId:Int) async throws -> EvCancelReservation {
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.setValue(accessToken, forHTTPHeaderField: "Authorization")
        request.httpBody = formBody(["d": "charging-reservation", "m": "cancel", "email": email, "reservation-id": reservationId])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(EvCancelReservation.self, from: data)
            
            return parseData
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
    }
    
    //取得預約資訊（下一筆／進行中的預約，含未到場截止時間）

    func nextEvent(accessToken:String, email:String, deviceCode:String) async throws -> EvNextEvent {
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.setValue(accessToken, forHTTPHeaderField: "Authorization")
        request.httpBody = formBody(["d": "charging-reservation", "m": "next-event", "email": email, "device-code": deviceCode])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(EvNextEvent.self, from: data)

            return parseData
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
    }

    //黑名單檢查（是否被封鎖預約）

    func blacklistCheck(accessToken:String, email:String) async throws -> EvBlacklistCheck {
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.setValue(accessToken, forHTTPHeaderField: "Authorization")
        request.httpBody = formBody(["d": "charging-reservation", "m": "blacklist-check", "email": email])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(EvBlacklistCheck.self, from: data)

            return parseData
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
    }

    //費用預估
    
    func feeEstimate(accessToken:String, email:String, spaceID:Int, startDate:String, startTime:String, endTime:String) async throws -> EvFeeEstimate {
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.setValue(accessToken, forHTTPHeaderField: "Authorization")
        request.httpBody = formBody(["d": "charging-reservation", "m": "fee-estimate", "email": email, "space-id": spaceID, "date": startDate, "start-time": startTime, "end-time": endTime])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(EvFeeEstimate.self, from: data)
            
            return parseData
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            print("=====\(error.localizedDescription)")
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
    }
    
    //立即充電 - 取得結束時間
    
    func instantChargeOptions(accessToken:String, email:String, spaceID:Int) async throws -> EvInstantChargeOptions {
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.setValue(accessToken, forHTTPHeaderField: "Authorization")
        request.httpBody = formBody(["d": "charging-reservation", "m": "instant-charge-options", "email": email, "space-id": spaceID])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(EvInstantChargeOptions.self, from: data)
            
            return parseData
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            print("=====\(error.localizedDescription)")
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
    }
    
    //立即充電 - 建立預約單進行充電
    
    func instantCharge(accessToken:String, email:String, spaceID:Int, endTime:String) async throws -> EvInstantCharge {
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.setValue(accessToken, forHTTPHeaderField: "Authorization")
        request.httpBody = formBody(["d": "charging-reservation", "m": "instant-charge", "email": email, "space-id": spaceID, "end-time": endTime])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(EvInstantCharge.self, from: data)
            
            return parseData
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            print("=====\(error.localizedDescription)")
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
    }
    
    
    //MARK: - 候補
    
    //加入候補
    
    func waitlistJoin(accessToken:String, email:String, spaceID:Int, date:String, startTime:String, endTime:String) async throws -> EvWaitlistJoin {
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.setValue(accessToken, forHTTPHeaderField: "Authorization")
        request.httpBody = formBody(["d": "charging-reservation", "m": "waitlist-join", "email": email, "space-id": spaceID, "date": date, "start-time": startTime, "end-time": endTime])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(EvWaitlistJoin.self, from: data)
            
            return parseData
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            print("=====\(error.localizedDescription)")
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
    }
    
    
    //候補查詢
    
    func waitlistDetail(accessToken:String, email:String, spaceID:Int) async throws -> EvWaitlistDetail {
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.setValue(accessToken, forHTTPHeaderField: "Authorization")
        request.httpBody = formBody(["d": "charging-reservation", "m": "waitlist-detail", "email": email, "space-id":spaceID])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(EvWaitlistDetail.self, from: data)
            
            return parseData
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            print("=====\(error.localizedDescription)")
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
    }
    
    //取消候補
    
    func waitlistCancel(accessToken:String, email:String, waitlistId:Int) async throws -> EvWaitlistCancel {
        let langCode = "zh-Hant"
        var request = createBaseRequest()
        request.httpMethod = "POST"
        request.setValue(langCode, forHTTPHeaderField: "Accept-Language")
        request.setValue(accessToken, forHTTPHeaderField: "Authorization")
        request.httpBody = formBody(["d": "charging-reservation", "m": "waitlist-cancel", "email": email, "waitlist-id": waitlistId])
        do {
            let (data, _) = try await session.data(for: request)
            let parseData = try JSONDecoder().decode(EvWaitlistCancel.self, from: data)
            
            return parseData
        }catch let error as DecodingError {
            // 處理 JSON 錯誤
            print("=====\(error.localizedDescription)")
            throw NetworkError.decodingError("\("error_in_receiving_data_from_server".localized())\n解碼失敗: \(error.localizedDescription)")
        } catch {
            
            // 處理網路錯誤
            throw NetworkError.networkError(error)
        }
    }
}
