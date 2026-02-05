//
//  MainTabView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/7/24.
//

import SwiftUI

enum Tab {
    case home
    case notification
    case function
}


struct MainTabView: View {
    @State private var selectedTab: Tab = .home
    @State private var isShowTabBar: Bool = true
    @State var isTabBarHidden: Bool = false
    @Environment(\.horizontalSizeClass) var horizontalSizeClass
    var isIPad: Bool {
        horizontalSizeClass == .regular
    }
    var onLogout: (() -> Void)?   // callback
    var body: some View {
        ZStack {
            
            // 顯示不同畫面
            switch selectedTab {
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
                }
            }
            
            // 自定義 Tab Bar
            VStack {
                Spacer()
                switch selectedTab {
                case .home:
                    if isShowTabBar {
                        homePage()
                    }
                    
                case .notification:
                    if isShowTabBar {
                        notificationPage()
                    }
                    
                case .function:
                    if isShowTabBar {
                        functionPage()
                    }
                }
                
            }
            
           
        }.background(Color.clear)
        
    }
    
    //MARK: - Subviews
    
    fileprivate func homePage() -> some View {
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
                        selectedTab = .home
                    }
                    Spacer().frame(width: 30)
                    Button(action: {
                        selectedTab = .notification
                    }, label: {
                        Image("BellRinging_ligh")
                    })
                    Spacer().frame(width: 30)
                    Button(action: {
                        selectedTab = .function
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
    
    fileprivate func notificationPage() -> some View {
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
                        selectedTab = .home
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
                        selectedTab = .notification
                    }
                    Spacer().frame(width: 20)
                    Button(action: {
                        selectedTab = .function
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
    
    fileprivate func functionPage() -> some View {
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
                        selectedTab = .home
                    }, label: {
                        Image("BatteryChargingVertical_ligh")
                    })
                    Spacer().frame(width: 20)
                    Button(action: {
                        selectedTab = .notification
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
                        selectedTab = .function
                    }
                    
                }
                .padding(10)
                
            }
            Spacer()
                .frame(width: isIPad ? 250 : 60)
        }
    }
}

#Preview {
    MainTabView()
}



