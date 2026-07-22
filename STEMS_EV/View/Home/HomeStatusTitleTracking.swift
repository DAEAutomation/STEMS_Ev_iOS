//
//  HomeStatusTitleTracking.swift
//  STEMS_EV
//
//  量測首頁「狀態大標」(待機中/充電中/…)在捲動時的位置，
//  供 HomeInfoView 判斷何時要把 Hi, XX 換成收合標題。
//
//  刻意把狀態的 Localizable key 一起帶上來，而不是在 header 另外寫一份
//  DeviceMode -> 文字 的對應表 —— 對應表跟 switch 裡的 8 個 case 是同一份知識，
//  分兩處遲早會不同步。
//

import SwiftUI

// 首頁 ScrollView 的座標空間名稱
let homeScrollSpace = "homeScroll"

struct HomeStatusTitleInfo: Equatable {
    var titleKey: String = ""
    // 大標底緣相對於 ScrollView 可視區域頂端的位置，未量測到時為極大值
    var maxY: CGFloat = .greatestFiniteMagnitude
}

struct HomeStatusTitleKey: PreferenceKey {
    static var defaultValue = HomeStatusTitleInfo()

    static func reduce(value: inout HomeStatusTitleInfo, nextValue: () -> HomeStatusTitleInfo) {
        let next = nextValue()
        if next.maxY < value.maxY {
            value = next
        }
    }
}

extension View {
    /// 標記這是狀態大標，並回報它的底緣位置。
    /// 只做量測，不影響版面與樣式(例如充電中的漸層字會原樣保留)。
    func trackHomeStatusTitle(_ titleKey: String) -> some View {
        background(
            GeometryReader { geo in
                Color.clear.preference(
                    key: HomeStatusTitleKey.self,
                    value: HomeStatusTitleInfo(
                        titleKey: titleKey,
                        maxY: geo.frame(in: .named(homeScrollSpace)).maxY
                    )
                )
            }
        )
    }
}
