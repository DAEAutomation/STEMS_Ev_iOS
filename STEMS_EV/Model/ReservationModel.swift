//
//  ReservationModel.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/3/19.
//

//車位列表

struct EvMyParkingSpace: Codable {
    var result: Bool?
    var message: String?
    var data:MyParkingSpaceData?
}

struct MyParkingSpaceData: Codable {
    var groups: [GroupsData]?
    var error_code: Int?
}

struct GroupsData: Codable {
    var group_id: Int?
    var group_name: String?
    var site_id: Int?
    var site_name: String?
    var spaces: [Spaces]?
}

struct Spaces: Codable {
    var space_id: Int?
    var space_name: String?
    var device_code: String?
    var device_mode: Int?
    var device_mode_name: String?
    var status: String?
    var status_name: String?
    var today_reserved: Int?
    var today_capacity: Int?
    var available_count: Int?
    var next_slot: String?
    var waitlist_enabled: Bool?
    var reservation_enabled: Bool?
    var can_reserve: Bool?
    var suspend_reason: String?
    
}

struct MyParkingSpaceResult {
    let status: RequestResult
    let data: MyParkingSpaceData?
}

struct GroupedSpace {
    let groupName: String
    let siteName: String
    let space: Spaces
}

//我的預約清單

struct EvReservationList: Codable {
    var result: Bool?
    var message: String?
    var data:ReservationListData?
}

struct ReservationListData: Codable {
    var pagination: Pagination?
    var reservations: [ReservationListDetail]?
    var error_code: Int?
}

struct ReservationListDetail: Codable, Identifiable {
    var id: Int? { reservation_id }
    var reservation_id: Int?
    var space_id: Int?
    var space_name: String?
    var group_name: String?
    var site_id: Int?
    var site_name: String?
    var date: String?
    var end_date: String?
    var start_time: String?
    var end_time: String?
    var duration_minutes: Int?
    var status: Int?
    var status_name: String?
    var can_cancel: Bool?
    var created_at: String?
}

struct ReservationListResult {
    let status: RequestResult
    let data: ReservationListData?
}

//可選擇日期

struct EvAvailableDates: Codable {
    var result: Bool?
    var message: String?
    var data:AvailableDatesData?
}

struct AvailableDatesData: Codable {
    var min_duration_minutes: Int?
    var max_duration_minutes: Int?
    var time_slot_minutes: Int?
    var grid_minutes: Int?
    var advance_hours: Int?
    var min_date: String?
    var max_date: String?
    var cancel_grace_minutes: Int?
    var no_show_wait_minutes: Int?
    var max_no_show_count: Int?
    var stop_charging_buffer_minutes: Int?
    var allow_waiting_list: Int?
    var reservation_status: Int?
    var operating_start_hour: Int?
    var operating_start_min: Int?
    var operating_end_hour: Int?
    var operating_end_min: Int?
    var waitlist_max_hours: Int?
    var waitlist_latest_end: String?
    var waitlist_latest_end_time: String?
    var error_code: Int?
}

struct AvailableDatesResult {
    let status: RequestResult
    let data: AvailableDatesData?
}

//可選擇時段

struct EvAvailableTimeSlot: Codable {
    var result: Bool?
    var message: String?
    var data:AvailableTimeSlotData?
}

struct AvailableTimeSlotData: Codable {
    var space_id: Int?
    var space_name: String?
    var group_name: String?
    var site_id: Int?
    var site_name: String?
    var device_code: String?
    var date: String?
    var start_time: String?
    var max_duration_minutes: Int?
    var time_slot_minutes: Int?
    var grid_minutes: Int?
    var dates: [String: Dates]
    var slots: [SlotRange]?
    var demandControl: String?
    var error_code: Int?
}

struct Dates: Codable {
    var operating_start: String?
    var operating_end: String?
    var slots: [TimeSlot]?
   
}

struct TimeSlot: Codable {
    var time: String?
    var status: String?
    var reserved: Int?
    var capacity: Int?
}

struct SlotRange: Codable {
    var start_time: String?
    var end_time: String?
    var status: String?
    var reserved: Int?
    var capacity: Int?
}

struct AvailableTimeSlotResult {
    let status: RequestResult
    let data: AvailableTimeSlotData?
}

//送出預約

struct EvCreateReservation: Codable {
    var result: Bool?
    var message: String?
    var data:CreateReservationData?
}

struct CreateReservationData: Codable {
    var reservation_id: Int?
    var space_name: String?
    var date: String?
    var end_date: String?
    var start_time: String?
    var end_time: String?
    var status: Int?
    var status_name: String?
    var message: String?
    var error_code: Int?
}

struct CreateReservationResult {
    let status: RequestResult
    let data: CreateReservationData?
}

//取消預約

struct EvCancelReservation: Codable {
    var result: Bool?
    var message: String?
    var data:CancelReservationData?
}

struct CancelReservationData: Codable {
    var reservation_id: Int?
    var status: Int?
    var status_name: String?
    var message: String?
    var waitlist_notified: Bool?
    var error_code: Int?
}

struct CancelReservationResult {
    let status: RequestResult
    let data: CancelReservationData?
}

//費用預估

struct EvFeeEstimate: Codable {
    var result: Bool?
    var message: String?
    var data:FeeEstimateData?
}

struct FeeEstimateData: Codable {
    var space_name: String?
    var date: String?
    var start_time: String?
    var end_time: String?
    var duration_minutes: Int?
    var rate_season: String?
    var breakdown: [BreakdownData]?
    var estimated_total: String?
    var note: String?
    var error_code: Int?
}

struct BreakdownData: Codable {
    var period: String?
    var period_name: String?
    var hours: Double?
    var rate: String?
    var subtotal: String?
}

struct FeeEstimateResult {
    let status: RequestResult
    let data: FeeEstimateData?
}

//立即充電 - 取得結束時間

struct EvInstantChargeOptions: Codable {
    var result: Bool?
    var message: String?
    var data:InstantChargeOptionsData?
}

struct InstantChargeOptionsData: Codable {
    var space_id: Int?
    var space_name: String?
    var start_datetime: String?
    var earliest_end: String?
    var latest_end: String?
    var next_conflict_at: String?
    var max_duration_minutes: Int?
    var grid_minutes: Int?
    var options: [OptionsData]?
    var error_code: Int?
}

struct OptionsData: Codable {
    var end_datetime: String?
    var end_time: String?
    var duration_minutes: Int?
    var label: String?
}

struct InstantChargeOptionsResult {
    let status: RequestResult
    let data: InstantChargeOptionsData?
}

//立即充電 - 建立預約單進行充電

struct EvInstantCharge: Codable {
    var result: Bool?
    var message: String?
    var data:InstantChargeData?
}

struct InstantChargeData: Codable {
    var reservation_id: Int?
    var space_id: Int?
    var space_name: String?
    var date: String?
    var end_date: String?
    var start_time: String?
    var end_time: String?
    var start_datetime: String?
    var end_datetime: String?
    var duration_minutes: Int?
    var status: Int?
    var status_name: String?
    var note: String?
    var error_code: Int?
}


struct InstantChargeResult {
    let status: RequestResult
    let data: InstantChargeData?
}

//取得預約資訊（下一筆／進行中的預約）

struct EvNextEvent: Codable {
    var result: Bool?
    var message: String?
    var data:NextEventData?
}

struct NextEventData: Codable {
    var next_reservation: NextReservation?
    // next_waitlist 結構待後端確認，先不解析
    var error_code: Int?
}

struct NextReservation: Codable {
    var reservation_id: Int?
    var space_id: Int?
    var space_name: String?
    var device_code: String?
    var site_id: Int?
    var site_name: String?
    var date: String?
    var start_time: String?
    var end_time: String?
    var start_datetime: String?
    var end_datetime: String?
    var status: Int?
    var status_name: String?
    var is_active: Bool?
    var actual_start_datetime: String?
    var no_show_deadline: String?
    var max_duration_minutes: Int?
}

struct NextEventResult {
    let status: RequestResult
    let data: NextEventData?
}

//黑名單檢查（是否被封鎖預約）

struct EvBlacklistCheck: Codable {
    var result: Bool?
    var message: String?
    var data:BlacklistCheckData?
}

struct BlacklistCheckData: Codable {
    var is_blocked: Bool?
    var block_type: String?          // manual＝管理員封鎖、auto_no_show＝未到場過多自動封鎖
    var block_type_name: String?     // 可直接顯示
    var reason: String?              // 可直接顯示
    // 管理員封鎖才有
    var blocked_until: String?       // ISO 8601，例如 "2026-10-10T00:00:00+08:00"
    var remaining_days: Int?
    // 自動封鎖才有
    var no_show_count: Int?
    var max_no_show_count: Int?
    var error_code: Int?
}

struct BlacklistCheckResult {
    let status: RequestResult
    let data: BlacklistCheckData?
}

//加入候補

struct EvWaitlistJoin: Codable {
    var result: Bool?
    var message: String?
    var data:WaitlistJoinData?
}

struct WaitlistJoinData: Codable {
    var waitlist_id: Int?
    var position: Int?
    var ahead_count: Int?
    var space_name: String?
    var date: String?
    var start_time: String?
    var end_time: String?
    var message: String?
    var error_code: Int?
}

struct WaitlistJoinResult {
    let status: RequestResult
    let data: WaitlistJoinData?
}

//候補查詢

struct EvWaitlistDetail: Codable {
    var result: Bool?
    var message: String?
    var data:WaitlistDetailData?
}

struct WaitlistDetailData: Codable {
    var waitlist: WaitlistData?
    var space_waitlist: SpaceWaitlist?
    var error_code: Int?
}

struct WaitlistData: Codable {
    var waitlist_id: Int?
    var space_id: Int?
    var space_name: String?
    var device_code: String?
    var site_id: Int?
    var site_name: String?
    var date: String?
    var start_time: String?
    var end_time: String?
    var position: Int?
    var ahead_count: Int?
    var status: Int?
    var status_name: String?
    var reservation_id: Int?
    var notified_at: String?
    var created_at: String?
}

struct SpaceWaitlist: Codable {
    var space_id: Int?
    var space_name: String?
    var device_code: String?
    var site_id: Int?
    var site_name: String?
    var allow_waiting_list: Int?
    var waiting_count: Int?
    var my_position: Int?
}

struct WaitlistDetailResult {
    let status: RequestResult
    let data: WaitlistDetailData?
}


//取消後補

struct EvWaitlistCancel: Codable {
    var result: Bool?
    var message: String?
    var data:WaitlistCancelData?
}

struct WaitlistCancelData: Codable {
    var waitlist_id: Int?
    var message: String?
    var error_code: Int?
}

struct WaitlistCancelResult {
    let status: RequestResult
    let data: WaitlistCancelData?
}
