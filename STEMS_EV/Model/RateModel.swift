//
//  RateModel.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/3/10.
//

struct EvRate: Codable {
    var result: Bool?
    var message: String?
    var data:RateData?
}

struct RateData: Codable {
    var channels: [ChannelData]?
    var selected_device_code: String?
    var channel_name: String?
    var rate_season: String?
    var rate_type: String?
    var display_rates: Rates?
    var schedule: ScheduleData?
    var schedule_legend: [String]?
    var flat_rate: FlatRate?
    var error_code: Int?
}

struct ChannelData: Codable {
    var device_code: String?
    var channel_name: String?
}

struct Rates: Codable {
    var peak_rate: String?
    var half_peak_rate: String?
    var off_peak_rate: String?
}

struct ScheduleData: Codable {
    var weekday: [Int]?
    var saturday: [Int]?
    var sunday: [Int]?
}

struct FlatRate: Codable {
    var summer_rate: String?
    var non_summer_rate: String?
    var current_rate: String?
}

struct RateResult {
    let status: RequestResult
    let data: RateData?
}
