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
        guard result.isSuccess, !result.isLogout else { return }
        let chargers = result.multipleDeviceData?.chargers ?? []
        isEnabled = chargers.contains { $0.reservation_enabled == true }
    }
}
