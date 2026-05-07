//
//  DeviceModel.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/9/30.
//

struct EvSingleDevice: Codable {
    var result: Bool?
    var message: String?
    var data: SingleChargerData?
}

struct SingleChargerData: Codable {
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
    var error_code: Int?
}

struct SingleDeviceResult {
    let status: RequestResult
    let data: SingleChargerData?
}



//struct EvMultipleDevice: Codable {
//    var result: Bool?
//    var message: String?
//    var data: [MultipleChargerData]?
//}



// 定義 error data 的結構
struct ErrorData: Codable {
    var error_code: Int?
}

// 使用 enum 來處理兩種可能的 data 格式
enum MultipleDeviceData: Codable {
    case chargers([MultipleChargerData])
    case error(ErrorData)
    
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        
        if let chargers = try? container.decode([MultipleChargerData].self) {
            self = .chargers(chargers)
        } else if let error = try? container.decode(ErrorData.self) {
            self = .error(error)
        } else {
            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Data could not be decoded"
            )
        }
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .chargers(let chargers):
            try container.encode(chargers)
        case .error(let error):
            try container.encode(error)
        }
    }
}

struct EvMultipleDevice: Codable {
    var result: Bool?
    var message: String?
    var data: MultipleDeviceData?
    
    // 方便取得 chargers 的 computed property
    var chargers: [MultipleChargerData]? {
        if case .chargers(let list) = data {
            return list
        }
        return nil
    }
    
    // 方便取得 error_code 的 computed property
    var errorCode: Int? {
        if case .error(let errorData) = data {
            return errorData.error_code
        }
        return nil
    }
}

struct MultipleChargerData: Codable {
    var mac_address: String?
    var device_code: String?
    var field_name: String?
    var charger_id: Int?
    var space_id: Int?
    var channel_type: Int?
    var charger_name: String?
    var credit_relay: Bool?
    var reservation_enabled: Bool?
    var unpaired_channel: Bool?
}

struct MultipleDeviceResult {
    let status: RequestResult
    let data: EvMultipleDevice?
}


struct EvUpdateSingleDevice: Codable {
    var result: Bool?
    var message: String?
    var data: UpdateError?
}

struct UpdateError: Codable {
    var error_code: Int?
}

struct UpdateResult {
    let status: RequestResult
    let data: UpdateError?
}


