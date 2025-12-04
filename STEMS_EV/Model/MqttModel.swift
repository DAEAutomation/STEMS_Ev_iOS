//
//  MqttModel.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/10/7.
//

struct MqttTransaction: Codable {
    var username: String
    var device_code: String
    var deposit_code: String
    var refund_code: String?
    
    private enum CodingKeys: String, CodingKey{
        case username
        case device_code = "device-code"
        case deposit_code = "deposit-code"
        case refund_code = "refund-code"
    }
}

struct MqttChargerMode: Codable {
    var result: Bool?
    var message: String?
    var data: ChargerModeData?
}

struct ChargerModeData: Codable {
    var device: ChargerMode?
}

struct ChargerMode: Codable {
    var timestamp: String?
    var device_code: String?
    var device_mode: String?
    var deposit_value: String?
    var meter_power: String?
    var meter_use: String?
    var rate: String?
    var charging_timestamp: String?
}
