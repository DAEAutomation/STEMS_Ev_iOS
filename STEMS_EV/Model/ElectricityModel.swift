//
//  ElectricityModel.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/10/2.
//

struct EvData: Codable {
    var result: Bool?
    var message: String?
    var data: ElectricityData?
}

struct ElectricityData: Codable {
    var device_code: String?
    var field_name: String?
    var charger_id: Int?
    var channel_type: Int?
    var charger_name: String?
    var credit_relay: Bool?
    var credit: Bool?
    var current_value: String?
    var current_kwh: String?
    var disconnected: Bool?
    var timestamp: String?
    var date_time: String?
    var rate: String?
    var credit_amount: String?
    var error_code: Int?
    var consumption: consumptionData?
}

struct consumptionData: Codable {
    var today_value: String?
    var yesterday_value: String?
    var current_month_value: String?
    var today_amount: String?
    var yesterday_amount: String?
    var current_month_amount: String?
}

struct ElectricityResult {
    let status: RequestResult
    let data: ElectricityData?
}
