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
    var session: ChargerDoneData?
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
    var reservation_enabled: String?
    var estimated_fee: String?
    var is_waitlist_charging: String?
}

struct ChargerDoneData: Codable {
    var start_time: String?
    var end_time: String?
    var duration: String?
    var total_kwh: String?
    var charging_fee: String?
    var balance: String?
    var avg_power_kw: String?
}
