//
//  MainTabView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/7/24.
//

import SwiftUI

enum Tab_basic {
    case home
    case notification
    case function
}

enum Tab_advanced {
    case home
    case reservation
    case notification
    case function
}


struct MainTabView: View {
    @StateObject private var pModel = PlanViewModel()
    @State private var selectedTab_basic: Tab_basic = .home
    @State private var selectedTab_advanced: Tab_advanced = .home
    @State private var planLevel: PlansItem = .unknow
    @State private var isShowTabBar: Bool = true
    @State var isTabBarHidden: Bool = false
    @Environment(\.horizontalSizeClass) var horizontalSizeClass
    var isIPad: Bool {
        horizontalSizeClass == .regular
    }
    var onLogout: (() -> Void)?   // callback
    var body: some View {
        ZStack {
            
            switch planLevel {
            case .unknow:
                // 顯示不同畫面
                switch selectedTab_basic {
                case .home:
                    HomeInfoView { value in
                        isShowTabBar = value
                    }
                case .notification:
                    NotificationView{ value in
                        isShowTabBar = value
                    }
                case .function:
                    FunctionInfoView{ value in
                        isShowTabBar = value
                    } onLogout: {
                        onLogout?()
                    } onNavigateToReservation: {
                        
                    }
                }
                
                // 自定義 Tab Bar
                VStack {
                    Spacer()
                    switch selectedTab_basic {
                    case .home:
                        if isShowTabBar {
                            homePage_basic()
                        }
                        
                    case .notification:
                        if isShowTabBar {
                            notificationPage_basic()
                        }
                        
                    case .function:
                        if isShowTabBar {
                            functionPage_basic()
                        }
                    }
                }
            case .bassic:
                // 顯示不同畫面
                switch selectedTab_basic {
                case .home:
                    HomeInfoView { value in
                        isShowTabBar = value
                    }
                case .notification:
                    NotificationView{ value in
                        isShowTabBar = value
                    }
                case .function:
                    FunctionInfoView{ value in
                        isShowTabBar = value
                    } onLogout: {
                        onLogout?()
                    } onNavigateToReservation: {
                        
                    }
                }
                
                // 自定義 Tab Bar
                VStack {
                    Spacer()
                    switch selectedTab_basic {
                    case .home:
                        if isShowTabBar {
                            homePage_basic()
                        }
                        
                    case .notification:
                        if isShowTabBar {
                            notificationPage_basic()
                        }
                        
                    case .function:
                        if isShowTabBar {
                            functionPage_basic()
                        }
                    }
                }
            case .advanced:
                // 顯示不同畫面
                switch selectedTab_advanced {
                case .home:
                    HomeInfoView { value in
                        isShowTabBar = value
                    }
                case .reservation:
                    ReservationView{ value in
                        isShowTabBar = value
                    }
                case .notification:
                    NotificationView { value in
                        isShowTabBar = value
                    }
                case .function:
                    FunctionInfoView{ value in
                        isShowTabBar = value
                    } onLogout: {
                        onLogout?()
                    } onNavigateToReservation: {
                        // 切換到 reservation tab
                        selectedTab_advanced = .reservation
                    }
                }
                
                // 自定義 Tab Bar
                VStack {
                    Spacer()
                    switch selectedTab_advanced {
                    case .home:
                        if isShowTabBar {
                            homePage_advanced()
                        }
                    case .reservation:
                        if isShowTabBar {
                            reservationPage_advanced()
                        }
                    case .notification:
                        if isShowTabBar {
                            notificationPage_advanced()
                        }
                    case .function:
                        if isShowTabBar {
                            functionPage_advanced()
                        }
                    }
                }
            }
           
        }
        .background(Color.clear)
        .onAppear {
            Task {
                let result = await pModel.planData()
                if result.isSuccess {
                    self.planLevel = PlansItem(rawValue: result.plansInfo?.level ?? 0) ?? .unknow
                }else{
                    self.planLevel = .unknow
                }
            }
        }
        
    }
    
    //MARK: - Subviews

    //基本方案
    
    fileprivate func homePage_basic() -> some View {
        HStack {
            Spacer()
                .frame(width: isIPad ? 250 : 60)
            
            ZStack {
                Spacer()
                RoundedRectangle(cornerRadius: 60)
                    .fill(Color(red: 146/255, green: 146/255, blue: 146/255).opacity(0.3))
                    .background {
                        RoundedRectangle(cornerRadius: 60)
                            .fill(.ultraThinMaterial)
                            .opacity(0.95)
                    }
                    .frame(height: 60)

                HStack {
                    ZStack {
                        RoundedRectangle(cornerRadius: 60)
                            .fill(Color(red: 217/255, green: 217/255, blue: 217/255).opacity(1))
                            .frame(height: 50)
                        HStack {
                            Image("BatteryChargingVertical_dark")
                            Text("Home")
                                .foregroundColor(.black)
                                .font(.callout)
                                .bold()
                        }
                    }
                    .onTapGesture {
                        selectedTab_basic = .home
                    }
                    Spacer().frame(width: 20)
                    Button(action: {
                        selectedTab_basic = .notification
                    }, label: {
                        Image("BellRinging_ligh")
                    })
                    Spacer().frame(width: 20)
                    Button(action: {
                        selectedTab_basic = .function
                    }, label: {
                        Image("DotsThreeCircle_ligh")
                    })
                    Spacer()
                        .frame(width: 10)
                }
                .padding(10)
                
            }
            Spacer()
                .frame(width: isIPad ? 250 : 60)
        }
    }
    
    fileprivate func notificationPage_basic() -> some View {
        HStack {
            Spacer()
                .frame(width: isIPad ? 250 : 60)
            
            ZStack {
                Spacer()
                RoundedRectangle(cornerRadius: 60)
                    .fill(Color(red: 146/255, green: 146/255, blue: 146/255).opacity(0.3))
                    .background {
                        RoundedRectangle(cornerRadius: 60)
                            .fill(.ultraThinMaterial)
                            .opacity(0.95)
                    }
                    .frame(height: 60)

                HStack {
                    Spacer()
                        .frame(width: 10)
                    Button(action: {
                        selectedTab_basic = .home
                    }, label: {
                        Image("BatteryChargingVertical_ligh")
                    })
                    Spacer().frame(width: 20)
                    ZStack {
                        RoundedRectangle(cornerRadius: 60)
                            .fill(Color(red: 217/255, green: 217/255, blue: 217/255).opacity(1))
                            .frame(height: 50)
                        HStack {
                            Image("BellRinging_dark")
                            Text("Notification")
                                .foregroundColor(.black)
                                .font(.callout)
                                .bold()
                        }
                    }
                    .onTapGesture {
                        selectedTab_basic = .notification
                    }
                    Spacer().frame(width: 20)
                    Button(action: {
                        selectedTab_basic = .function
                    }, label: {
                        Image("DotsThreeCircle_ligh")
                    })
                    Spacer()
                        .frame(width: 10)
                }
                .padding(10)
                
            }
            Spacer()
                .frame(width: isIPad ? 250 : 60)
        }
    }
    
    fileprivate func functionPage_basic() -> some View {
        HStack {
            Spacer()
                .frame(width: isIPad ? 250 : 60)
            
            ZStack {
                Spacer()
                RoundedRectangle(cornerRadius: 60)
                    .fill(Color(red: 146/255, green: 146/255, blue: 146/255).opacity(0.3))
                    .background {
                        RoundedRectangle(cornerRadius: 60)
                            .fill(.ultraThinMaterial)
                            .opacity(0.95)
                    }
                    .frame(height: 60)

                HStack {
                    Spacer()
                        .frame(width: 10)
                    Button(action: {
                        selectedTab_basic = .home
                    }, label: {
                        Image("BatteryChargingVertical_ligh")
                    })
                    Spacer().frame(width: 20)
                    Button(action: {
                        selectedTab_basic = .notification
                    }, label: {
                        Image("BellRinging_ligh")
                    })
                    Spacer().frame(width: 20)
                    ZStack {
                        RoundedRectangle(cornerRadius: 60)
                            .fill(Color(red: 217/255, green: 217/255, blue: 217/255).opacity(1))
                            .frame(height: 50)
                        HStack {
                            Image("DotsThreeCircle_dark")
                            Text("More")
                                .foregroundColor(.black)
                                .font(.callout)
                                .bold()
                        }
                    }
                    .onTapGesture {
                        selectedTab_basic = .function
                    }
                    
                }
                .padding(10)
                
            }
            Spacer()
                .frame(width: isIPad ? 250 : 60)
        }
    }
    
    
    //進階方案
    
    fileprivate func homePage_advanced() -> some View {
        HStack {
            Spacer()
                .frame(width: isIPad ? 250 : 40)
            
            ZStack {
                Spacer()
                RoundedRectangle(cornerRadius: 60)
                    .fill(Color(red: 146/255, green: 146/255, blue: 146/255).opacity(0.3))
                    .background {
                        RoundedRectangle(cornerRadius: 60)
                            .fill(.ultraThinMaterial)
                            .opacity(0.95)
                    }
                    .frame(height: 60)

                HStack {
                    ZStack {
                        RoundedRectangle(cornerRadius: 60)
                            .fill(Color(red: 217/255, green: 217/255, blue: 217/255).opacity(1))
                            .frame(height: 50)
                        HStack {
                            Image("BatteryChargingVertical_dark")
                            Text("Home")
                                .foregroundColor(.black)
                                .font(.callout)
                                .bold()
                        }
                    }
                    .onTapGesture {
                        selectedTab_advanced = .home
                    }
                    Spacer().frame(width: 20)
                    Button(action: {
                        selectedTab_advanced = .reservation
                    }, label: {
                        Image("CalendarCheck_ligh")
                    })
                    Spacer().frame(width: 20)
                    Button(action: {
                        selectedTab_advanced = .notification
                    }, label: {
                        Image("BellRinging_ligh")
                    })
                    Spacer().frame(width: 20)
                    Button(action: {
                        selectedTab_advanced = .function
                    }, label: {
                        Image("DotsThreeCircle_ligh")
                    })
                    Spacer()
                        .frame(width: 10)
                }
                .padding(10)
                
            }
            Spacer()
                .frame(width: isIPad ? 250 : 40)
        }
    }
    
    fileprivate func reservationPage_advanced() -> some View {
        HStack {
            Spacer()
                .frame(width: isIPad ? 250 : 40)
            
            ZStack {
                Spacer()
                RoundedRectangle(cornerRadius: 60)
                    .fill(Color(red: 146/255, green: 146/255, blue: 146/255).opacity(0.3))
                    .background {
                        RoundedRectangle(cornerRadius: 60)
                            .fill(.ultraThinMaterial)
                            .opacity(0.95)
                    }
                    .frame(height: 60)

                HStack {
                    
                    Button(action: {
                        selectedTab_advanced = .home
                    }, label: {
                        Image("BatteryChargingVertical_ligh")
                    })
                    Spacer().frame(width: 20)
                    ZStack {
                        RoundedRectangle(cornerRadius: 60)
                            .fill(Color(red: 217/255, green: 217/255, blue: 217/255).opacity(1))
                            .frame(height: 50)
                        HStack {
                            Image("CalendarCheck_dark")
                            Text("Reservation")
                                .foregroundColor(.black)
                                .font(.callout)
                                .bold()
                        }
                    }
                    .onTapGesture {
                        selectedTab_advanced = .reservation
                    }
                    Spacer().frame(width: 20)
                    Button(action: {
                        selectedTab_advanced = .notification
                    }, label: {
                        Image("BellRinging_ligh")
                    })
                    Spacer().frame(width: 20)
                    Button(action: {
                        selectedTab_advanced = .function
                    }, label: {
                        Image("DotsThreeCircle_ligh")
                    })
                    Spacer()
                        .frame(width: 10)
                }
                .padding(10)
                
            }
            Spacer()
                .frame(width: isIPad ? 250 : 40)
        }
    }
    
    fileprivate func notificationPage_advanced() -> some View {
        HStack {
            Spacer()
                .frame(width: isIPad ? 250 : 40)
            
            ZStack {
                Spacer()
                RoundedRectangle(cornerRadius: 60)
                    .fill(Color(red: 146/255, green: 146/255, blue: 146/255).opacity(0.3))
                    .background {
                        RoundedRectangle(cornerRadius: 60)
                            .fill(.ultraThinMaterial)
                            .opacity(0.95)
                    }
                    .frame(height: 60)

                HStack {
                    Spacer()
                        .frame(width: 10)
                    Button(action: {
                        selectedTab_advanced = .home
                    }, label: {
                        Image("BatteryChargingVertical_ligh")
                    })
                    Spacer().frame(width: 20)
                    Button(action: {
                        selectedTab_advanced = .reservation
                    }, label: {
                        Image("CalendarCheck_ligh")
                    })
                    Spacer().frame(width: 20)
                    ZStack {
                        RoundedRectangle(cornerRadius: 60)
                            .fill(Color(red: 217/255, green: 217/255, blue: 217/255).opacity(1))
                            .frame(height: 50)
                        HStack {
                            Image("BellRinging_dark")
                            Text("Notification")
                                .foregroundColor(.black)
                                .font(.callout)
                                .bold()
                        }
                    }
                    .onTapGesture {
                        selectedTab_advanced = .notification
                    }
                    Spacer().frame(width: 20)
                    Button(action: {
                        selectedTab_advanced = .function
                    }, label: {
                        Image("DotsThreeCircle_ligh")
                    })
                    Spacer()
                        .frame(width: 10)
                }
                .padding(10)
                
            }
            Spacer()
                .frame(width: isIPad ? 250 : 40)
        }
    }
    
    fileprivate func functionPage_advanced() -> some View {
        HStack {
            Spacer()
                .frame(width: isIPad ? 250 : 40)
            
            ZStack {
                Spacer()
                RoundedRectangle(cornerRadius: 60)
                    .fill(Color(red: 146/255, green: 146/255, blue: 146/255).opacity(0.3))
                    .background {
                        RoundedRectangle(cornerRadius: 60)
                            .fill(.ultraThinMaterial)
                            .opacity(0.95)
                    }
                    .frame(height: 60)

                HStack {
                    Spacer()
                        .frame(width: 10)
                    Button(action: {
                        selectedTab_advanced = .home
                    }, label: {
                        Image("BatteryChargingVertical_ligh")
                    })
                    Spacer().frame(width: 20)
                    Button(action: {
                        selectedTab_advanced = .reservation
                    }, label: {
                        Image("CalendarCheck_ligh")
                    })
                    Spacer().frame(width: 20)
                    Button(action: {
                        selectedTab_advanced = .notification
                    }, label: {
                        Image("BellRinging_ligh")
                    })
                    Spacer().frame(width: 20)
                    ZStack {
                        RoundedRectangle(cornerRadius: 60)
                            .fill(Color(red: 217/255, green: 217/255, blue: 217/255).opacity(1))
                            .frame(height: 50)
                        HStack {
                            Image("DotsThreeCircle_dark")
                            Text("More")
                                .foregroundColor(.black)
                                .font(.callout)
                                .bold()
                        }
                    }
                    .onTapGesture {
                        selectedTab_advanced = .function
                    }
                    
                }
                .padding(10)
                
            }
            Spacer()
                .frame(width: isIPad ? 250 : 40)
        }
    }
}

#Preview {
    MainTabView()
}



