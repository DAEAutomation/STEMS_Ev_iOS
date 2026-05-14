//
//  AppDefine.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/7/24.
//


import Foundation
import SwiftUI

//Domain
public let ApiDomain:String = "https://stemsev.dae.tw/"

// Color
public let grayColor = Color(red: 44/255, green: 44/255, blue: 44/255).opacity(1)
public let grayColorHalfOpacity = Color(red: 44/255, green: 44/255, blue: 44/255).opacity(0.8)

// MARK: - Request 輔助列舉
public enum RequestResult {
    case success
    case tokenExpired
    case failure(String)
}

public enum DeviceMode: Int {
    case loading_data = -1     // 資料載入中
    case standby = 0      // 待機中
    case charging = 1     // 充電中
    case abnormal = 2     // 異常中
    case shutdown = 3     // 關機
    case maintenance = 4  // 維護中
    case standby_free = 5 // 待機中-免費模式
    case charging_free = 6 // 充電中-免費模式
    case wait_charging = 7 // 7 該狀態是APP自己給的，表示等待充電
}

public enum ReservationStatus: String {
    case full = "full"          //滿位
    case almostFull = "almost_full"    //即將滿位
    case available = "available"     //尚有空位
}

public enum PlansItem: Int {
    case unknow = 0
    case bassic = 1
    case advanced = 2
}

public func validateInput(_ text: String) -> Bool {
    // 使用單一正則表達式（較複雜但一次完成）
    let pattern = "^(?=.*[A-Z])(?=.*[a-z])(?=.*[0-9]).+$"
    return text.range(of: pattern, options: .regularExpression) != nil
}
