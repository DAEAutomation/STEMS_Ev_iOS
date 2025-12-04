//
//  SettingModel.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/10/2.
//

struct EvConfig: Codable {
    var result: Bool?
    var message: String?
    var data: ConfigError?
}

struct ConfigError: Codable {
    var error_code: Int?
}

struct ConfigResult {
    let status: RequestResult
    let data: ConfigError?
}

//語言設定

struct LanguageData {
    var languageCode: String?
    var displayName: String?
    var isSelected: Bool?
}

