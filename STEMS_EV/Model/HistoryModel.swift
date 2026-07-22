//
//  HistoryModel.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/3/4.
//


struct Pagination: Codable {
    var page: Int?
    var page_size: Int?
    var total_records: Int?
    var total_pages: Int?
}


//儲值紀錄

struct EvTopUpHistory: Codable {
    var result: Bool?
    var message: String?
    var data:TopUpHistoryData?
}

struct TopUpHistoryData: Codable {
    var pagination: Pagination?
    var records: [RecordsData]?
    var error_code: Int?
}

struct RecordsData: Codable, Identifiable {
    var id: Int? { record_id }
    var record_id: Int?
    var tx_code: String?
    var device_code: String?
    var channel_name: String?
    var tx_type: String?
    var tx_type_name: String?
    var deposit_name: String?
    var payment_type: Int?
    var payment_type_name: String?
    var amount: String?
    var balance_before: String?
    var balance_after: String?
    var tx_state: Int?
    var tx_state_name: String?
    var tx_timestamp: String?
    var credit_task_status: Int?
    var credit_task_receive: String?
}

struct TopUpHistoryResult {
    let status: RequestResult
    let data: TopUpHistoryData?
}

// 充電紀錄

struct EvChargingHistory: Codable {
    var result: Bool?
    var message: String?
    var data: ChargingHistoryData?
}

struct ChargingHistoryData: Codable {
    var pagination: Pagination?
    var sessions: [SessionsData]?
    var error_code: Int?
}

struct SessionsData: Codable {
    var id: Int?
    var device_code: String?
    var channel_name: String?
    var charging_type: Int?
    var charging_type_name: String?
    var start_time: String?
    var end_time: String?
    var duration_minutes: Int?
    var peak_kwh: String?
    var half_peak_kwh: String?
    var off_peak_kwh: String?
    var total_kwh: String?
    var avg_power_kw: String?
    var avg_rate: String?
    var charging_fee: String?
    var extra_fee: String?
    var deduction_status: Int?
    var balance: String?
    var stop_reason: String?
}

struct ChargingHistoryResult {
    let status: RequestResult
    let data: ChargingHistoryData?
}

// 用量紀錄查詢

struct EvUseHistory: Codable {
    var result: Bool?
    var message: String?
    var data: UseHistoryData?
}

struct UseHistoryData: Codable {
    var pagination: Pagination?
    var records: [UseData]?
    var error_code: Int?
}

struct UseData: Codable {
    var device_code: String?
    var channel_name: String?
    var consumption_value: String?
    var consumption_amount: String?
    var consumed_at: String?
}

struct UseHistoryResult {
    let status: RequestResult
    let data: UseHistoryData?
}

// 用量紀錄摘要

struct EvUseSummaryHistory: Codable {
    var result: Bool?
    var message: String?
    var data: SummaryData?
}

struct SummaryData: Codable {
    var today: SummaryDetail?
    var yesterday: SummaryDetail?
    var current_month: SummaryDetail?
    // 後端尚未回傳，欄位名待確認
    var last_month: SummaryDetail?
    var total: SummaryDetail?
    var error_code: Int?
}

struct SummaryDetail: Codable {
    var date: String?
    var total_kwh: String?
    var total_amount: String?
}

struct UseSummaryHistoryResult {
    let status: RequestResult
    let data: SummaryData?
}


// 預約紀錄

struct EvReservationHistory: Codable {
    var result: Bool?
    var message: String?
    var data: ReservationHistoryData?
}

struct ReservationHistoryData: Codable {
    var pagination: Pagination?
    var no_show_count: Int?
    var max_no_show_count: Int?
    var reservations: [ReservationsData]?
    var error_code: Int?
}

struct ReservationsData: Codable {
    var id: Int? { reservation_id }
    var reservation_id: Int?
    var space_id: Int?
    var space_name: String?
    var group_name: String?
    var date: String?
    var start_time: String?
    var end_time: String?
    var status: Int?
    var status_name: String?
    var rate_period: String?
    var rate_period_name: String?
}

struct ReservationHistoryResult {
    let status: RequestResult
    let data: ReservationHistoryData?
}
