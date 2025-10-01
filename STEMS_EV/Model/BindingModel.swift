//
//  BindingModel.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/9/25.
//

struct EvChargerInfo: Codable {
    var result: Bool?
    var message: String?
    var data: ChargerInfoData?
}

struct ChargerInfoData: Codable {
    var device_code: String?
    var field_name: String?
    var charger_id: Int?
    var charger_name: String?
    var pair_enable: Bool?
    var error_code: Int?

}

struct ChargerInfoResult {
    let status: RequestResult
    let data: ChargerInfoData?
}



struct EvBinding: Codable {
    var result: Bool?
    var message: String?
    var data: BindingData?
}

struct BindingData: Codable {
    var mac_address: String?
    var field_name: String?
    var charger:ChargerInfoData?
    var error_code: Int?
}

struct BindingResult {
    let status: RequestResult
    let data: BindingData?
}

struct UnBindingResult {
    let status: RequestResult
    let data: EvBinding?
}



