//
//  BindingModel.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/9/25.
//

struct EvBinding: Codable {
    var result: Bool?
    var message: String?
    var data: BindingData?
}

struct BindingData: Codable {
    var device_code: String?
    var field_name: String?
    var charger_id: Int?
    var charger_name: String?
    var pair_enable: Bool?
    var error_code: Int?

}
