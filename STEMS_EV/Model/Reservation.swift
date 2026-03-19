//
//  Reservation.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/3/18.
//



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
    var date: String?
    var start_time: String?
    var end_time: String?
    var status: Int?
    var status_name: String?
    var can_cancel: Bool?
    var created_at: String?
}

struct ReservationListResult {
    let status: RequestResult
    let data: ReservationListData?
}
