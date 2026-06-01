//
//  ReservationFlagStore.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/5/7.
//

import Foundation
import Combine

@MainActor
final class ReservationFlagStore: ObservableObject {
    @Published var isEnabled: Bool = false

    private let dModel = DeviceViewModel()

    func refresh() async {
        let result = await dModel.fetchMultipleDevice()

        // logout 不動 isEnabled,交由登入流程處理
        if result.isLogout { return }

        // 後端 result:false 或網路失敗 → 一律當隱藏
        if !result.isSuccess {
            isEnabled = false
            return
        }

        let chargers = result.multipleDeviceData?.chargers ?? []
        isEnabled = chargers.contains { $0.reservation_enabled == true }
    }
}
