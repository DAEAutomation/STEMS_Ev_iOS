//
//  TokenModel.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/9/25.
//

struct EvToken: Codable {
    var result: Bool?
    var message: String?
    var data: TokenData?
}

struct TokenData: Codable {
    var access_token: String?
    var error_code: String?
}


struct EvPushNotificationToken: Codable {
    var result: Bool?
    var message: String?
}
