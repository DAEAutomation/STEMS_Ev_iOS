//
//  ServiceCheckModel.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/12/4.
//

struct EvServiceChecck: Codable {
    var result: Bool?
    var message: String?
    var data: ServiceChecckData?
}

struct ServiceChecckData: Codable {
    var service_state: Bool?
    var service_message: String?
    var app_version: String?
    var app_store_uri: String?
    
    enum CodingKeys: String, CodingKey {
        case service_state = "service-state"
        case service_message = "service-message"
        case app_version = "app-version"
        case app_store_uri = "app-store-uri"
    }
}
