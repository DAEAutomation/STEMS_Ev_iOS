//
//  MainTabView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/7/24.
//

import SwiftUI

enum AppTab: Hashable {
    case home
    case reservation
    case notification
    case function

    var title: String {
        switch self {
        case .home:         return "Home".localized()
        case .reservation:  return "Reservation".localized()
        case .notification: return "Notification".localized()
        case .function:     return "More".localized()
        }
    }

    var iconLight: String {
        switch self {
        case .home:         return "BatteryChargingVertical_ligh"
        case .reservation:  return "CalendarCheck_ligh"
        case .notification: return "BellRinging_ligh"
        case .function:     return "DotsThreeCircle_ligh"
        }
    }

    var iconDark: String {
        switch self {
        case .home:         return "BatteryChargingVertical_dark"
        case .reservation:  return "CalendarCheck_dark"
        case .notification: return "BellRinging_dark"
        case .function:     return "DotsThreeCircle_dark"
        }
    }
}

struct MainTabView: View {
    @StateObject private var pModel = PlanViewModel()
    @State private var selectedTab: AppTab = .home
    @State private var planLevel: PlansItem = .unknow
    @State private var isShowTabBar: Bool = true
    @State var isTabBarHidden: Bool = false
    @EnvironmentObject var reservationFlag: ReservationFlagStore
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.horizontalSizeClass) var horizontalSizeClass
    var isIPad: Bool {
        horizontalSizeClass == .regular
    }
    var onLogout: (() -> Void)?   // callback

    private var availableTabs: [AppTab] {
        var tabs: [AppTab] = [.home]
        if reservationFlag.isEnabled {
            tabs.append(.reservation)
        }
        tabs.append(contentsOf: [.notification, .function])
        return tabs
    }

    private var sideMargin: CGFloat {
        if isIPad { return 250 }
        return availableTabs.count >= 4 ? 40 : 60
    }

    var body: some View {
        ZStack {
            // 主畫面
            switch selectedTab {
            case .home:
                HomeInfoView { value in
                    isShowTabBar = value
                }
            case .reservation:
                ReservationView { value in
                    isShowTabBar = value
                }
            case .notification:
                NotificationView { value in
                    isShowTabBar = value
                }
            case .function:
                FunctionInfoView(showTabBar: { value in
                    isShowTabBar = value
                }, onLogout: {
                    onLogout?()
                }, onNavigateToReservation: {
                    if availableTabs.contains(.reservation) {
                        selectedTab = .reservation
                    }
                })
            }

            // 自定義 Tab Bar
            if isShowTabBar {
                VStack {
                    Spacer()
                    tabBar()
                }
            }
        }
        .background(Color.clear)
        .onAppear {
            Task {
                let result = await pModel.planData()
                if result.isSuccess {
                    self.planLevel = PlansItem(rawValue: result.plansInfo?.level ?? 0) ?? .unknow
                } else {
                    self.planLevel = .unknow
                }
            }
            Task { await reservationFlag.refresh() }
        }
        .onChange(of: availableTabs) { newTabs in
            if !newTabs.contains(selectedTab) {
                selectedTab = .home
            }
        }
        .onChange(of: scenePhase) { phase in
            if phase == .active {
                Task { await reservationFlag.refresh() }
            }
        }
        .onChange(of: selectedTab) { _ in
            Task { await reservationFlag.refresh() }
        }
    }

    //MARK: - Tab Bar

    @ViewBuilder
    private func tabBar() -> some View {
        HStack {
            Spacer().frame(width: sideMargin)

            ZStack {
                RoundedRectangle(cornerRadius: 60)
                    .fill(Color(red: 146/255, green: 146/255, blue: 146/255).opacity(0.3))
                    .background {
                        RoundedRectangle(cornerRadius: 60)
                            .fill(.ultraThinMaterial)
                            .opacity(0.95)
                    }
                    .frame(height: 60)

                HStack {
                    ForEach(Array(availableTabs.enumerated()), id: \.element) { index, tab in
                        tabItem(tab)
                        if index < availableTabs.count - 1 {
                            Spacer().frame(width: 20)
                        }
                    }
                }
                .padding(10)
            }

            Spacer().frame(width: sideMargin)
        }
    }

    @ViewBuilder
    private func tabItem(_ tab: AppTab) -> some View {
        if selectedTab == tab {
            ZStack {
                RoundedRectangle(cornerRadius: 60)
                    .fill(Color(red: 217/255, green: 217/255, blue: 217/255).opacity(1))
                    .frame(height: 50)
                HStack {
                    Image(tab.iconDark)
                    Text(tab.title)
                        .foregroundColor(.black)
                        .font(.callout)
                        .bold()
                }
                .padding(.horizontal, 12)
            }
            .onTapGesture {
                selectedTab = tab
            }
        } else {
            Button(action: {
                selectedTab = tab
            }, label: {
                Image(tab.iconLight)
            })
        }
    }
}

#Preview {
    MainTabView()
}
