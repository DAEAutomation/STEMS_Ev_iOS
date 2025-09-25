//
//  LoginModel.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/9/23.
//

struct EvLgoin: Codable {
    var result: Bool?
    var message: String?
    var data: LoginData?
}

struct LoginData: Codable {
    var id: Int?
    var name: String?
    var email: String?
    var last_login_at: String?
    var refund_enabled: Bool?
    var access_token: String?
    var refresh_token: String?
    var mqtt: MqttInfo?
    var chargers: [ChargerData]?
}

struct MqttInfo: Codable {
    var topic: String?
    var server: MqttServer?
}

struct MqttServer: Codable {
    var host: String?
    var port: Int?
    var username: String?
    var password: String?
}

struct ChargerData: Codable {
    var mac_address: String?
    var device_code: String?
    var charger_id: Int?
    var charger_type: Int?
    var charger_name: String?
    var credit_relay: Bool?
}
