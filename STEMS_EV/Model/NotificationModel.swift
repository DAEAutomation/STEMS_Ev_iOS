//
//  NotificationModel.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/10/9.
//

//struct EvNotification: Codable {
//    var result: Bool?
//    var message: String?
//    var data: [NotificationData]?
//}
//
//
//




// 使用 enum 來處理兩種可能的 data 格式
enum NotificationPattem: Codable {
    case notifications([NotificationData])
    case error(ErrorData)
    
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        
        if let notifications = try? container.decode([NotificationData].self) {
            self = .notifications(notifications)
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
        case .notifications(let notifications):
            try container.encode(notifications)
        case .error(let error):
            try container.encode(error)
        }
    }
}

struct EvNotification: Codable {
    var result: Bool?
    var message: String?
    var data: NotificationPattem?
    
    // 方便取得 chargers 的 computed property
    var notifications: [NotificationData]? {
        if case .notifications(let list) = data {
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

struct NotificationData: Codable {
    var id: Int?
    var subject: String?
    var content: String?
    var type: Int?
    var state: Int?
    var timestamp: String?
}


struct NotificationResult {
    let status: RequestResult
    let data: EvNotification?
}
