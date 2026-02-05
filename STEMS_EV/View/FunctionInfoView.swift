//
//  FunctionInfoView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/7/25.
//

import SwiftUI

struct FunctionInfoView: View {
    
    @State private var goNextSettingPage = false
    @State private var goNextDevicePage = false
    @State private var goNextCreditPage = false
    @Environment(\.openURL) private var openURL
    @Environment(\.horizontalSizeClass) var horizontalSizeClass
    var isIPad: Bool {
        horizontalSizeClass == .regular
    }
    let showTabBar: (Bool) -> Void
    var onLogout: (() -> Void)?   // callback
    
    // 設定兩欄的 GridItem 配置
    let columns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible())
    ]
    
    var body: some View {
        NavigationStack {
            ZStack (alignment: .top){
                Color.black.ignoresSafeArea()
                
                // 右上角浮水印
                VStack {
                    HStack {
                        Spacer()
                        Image("BackgroundCircles")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 200) // 調整大小
                            .padding(.top, 0)
                            .padding(.trailing, 0)
                    }
                    Spacer()
                }
                
                VStack {
                    HStack {
                        Text("AllFeatures")
                            .font(.largeTitle)
                            .foregroundStyle(.white)
                            .bold()
                        Spacer()
                        
                    }
                    .padding(.top, 52)
                    .padding(.horizontal)
                    Spacer()
                        .frame(height: 20)
                    ScrollView {
                        
                        VStack {
                            Spacer()
                                .frame(height: 30)
                            HStack {
                                Spacer()
                                    .frame(width: 20)
                                Text("MainFeatures")
                                    .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255))
                                Spacer()
                            }
                            
                            LazyVGrid(columns: columns, spacing: 20) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 30)
                                        .fill(Color(red: 44/255, green: 44/255, blue: 44/255).opacity(0.5))
                                        .frame(height: isIPad ? 150 : 110)
                                    VStack {
                                        Image("PiggyBank")
                                        Spacer()
                                            .frame(height: isIPad ? 20 : 10)
                                        Text("Credit")
                                            .foregroundColor(.white)
                                            .font(isIPad ? .title2 : .callout)
                                            
                                    }
                                    
                                }
                                .onTapGesture {
                                    withAnimation {
                                        goNextCreditPage = true
                                        showTabBar(false)
                                    }
                                }
                                ZStack {
                                    RoundedRectangle(cornerRadius: 30)
                                        .fill(Color(red: 44/255, green: 44/255, blue: 44/255).opacity(0.5))
                                        .frame(height: isIPad ? 150 : 110)
                                    VStack {
                                        Image("ChargingStation")
                                        Spacer()
                                            .frame(height: isIPad ? 20 : 10)
                                        Text("DeviceManagement")
                                            .foregroundColor(.white)
                                            .font(isIPad ? .title2 : .callout)
                                            
                                    }
                                    
                                }
                                .onTapGesture {
                                    withAnimation {
                                        goNextDevicePage = true
                                        showTabBar(false)
                                    }
                                }
                                
                            }
                            .padding()
                            
                            Spacer()
                                .frame(height: 30)
                            HStack {
                                Spacer()
                                    .frame(width: 20)
                                Text("SystemSettings".localized())
                                    .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255))
                                Spacer()
                            }
                            LazyVGrid(columns: columns, spacing: 20) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 30)
                                        .fill(grayColorHalfOpacity)
                                        .frame(height: isIPad ? 150 : 110)
                                    VStack {
                                        Image("GearSix")
                                        
                                        Spacer()
                                            .frame(height: isIPad ? 20 : 10)
                                        Text("SystemConfig")
                                            .foregroundColor(.white)
                                            .font(isIPad ? .title2 : .callout)
                                            
                                    }
                                }
                                .onTapGesture {
                                    withAnimation {
                                        goNextSettingPage = true
                                        showTabBar(false)
                                    }
                                }
                                
                            }
                            .padding()
                            
                            Spacer()
                                .frame(height: 30)
                            //聯絡我們
//                            HStack {
//                                Spacer()
//                                    .frame(width: 20)
//                                Text("ContactUs".localized())
//                                    .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255))
//                                    .font(.callout)
//                                Spacer()
//                            }
//                            HStack {
//                                Spacer()
//                                    .frame(width: 20)
//                                Text("服務時間：週一至週五 08:30 ~ 12:30, 13:30 ~ 17:30")
//                                    .foregroundStyle(Color.white)
//                                    .font(.caption)
//                                Spacer()
//                            }
//                            Spacer()
//                                .frame(height: 20)
//                            VStack {
//                                ZStack {
//                                    RoundedRectangle(cornerRadius: 20)
//                                        .fill(grayColorHalfOpacity)
//                                        .frame(height: 60)
//                                    HStack {
//                                        Spacer()
//                                            .frame(width: 30)
//                                        VStack (alignment: .leading){
//                                            Spacer()
//                                                .frame(height: 15)
//                                            Text("02-7742-0333")
//                                                .foregroundStyle(Color.white)
//                                                .font(.title3)
//                                            Spacer()
//                                                .frame(height: 15)
//                                        }
//                                        Spacer()
//                                        Button(action: {
//                                            withAnimation {
//                                                if let url = URL(string: "telprompt://0277420333") {
//                                                    openURL(url)
//                                                }
//                                            }
//                                        }) {
//                                            Image("PhoneOutgoing")
//                                        }
//                                        
//                                        Spacer()
//                                            .frame(width: 30)
//                                    }
//                                    
//                                }
//                                .padding(EdgeInsets(top: 0, leading: 12, bottom: 5, trailing: 12))
//                                .onTapGesture {
//                                    
//                                }
                                //加入官方LINE帳號
//                                ZStack {
//                                    RoundedRectangle(cornerRadius: 20)
//                                        .fill(grayColorHalfOpacity)
//                                        .frame(height: 60)
//                                    HStack {
//                                        Spacer()
//                                            .frame(width: 30)
//                                        VStack (alignment: .leading){
//                                            Spacer()
//                                                .frame(height: 15)
//                                            Text("JoinOfficialLINE")
//                                                .foregroundStyle(Color.white)
//                                                .font(.title3)
//                                            Spacer()
//                                                .frame(height: 15)
//                                        }
//                                        Spacer()
//                                        Button(action: {
//                                            withAnimation {
//                                                if let url = URL(string: "https://line.me/R/ti/p/@hxf3482n") {
//                                                    openURL(url)
//                                                }
//                                            }
//                                        }) {
//                                            Image("UserCirclePlus")
//                                        }
//                                        Spacer()
//                                            .frame(width: 30)
//                                    }
//                                }
//                                .padding(EdgeInsets(top: 0, leading: 5, bottom: 5, trailing: 5))
//                                .onTapGesture {
//                                    
//                                }
//                            }
//                            Spacer()
//                                .frame(height: 60)
                        }
                    }
                }
            }
            .navigationDestination(isPresented: $goNextDevicePage) {
                DeviceManagementView(dismissAction: {
                    showTabBar(true) //顯示TabBar
                })
            }
            .navigationDestination(isPresented: $goNextSettingPage) {
                SettingView(dismissAction: {
                    showTabBar(true) //顯示TabBar
                }, onLogout: {
                    onLogout?()
                })
            }
            .navigationDestination(isPresented: $goNextCreditPage) {
                CreditDeciceListView(dismissAction: {
                    showTabBar(true) //顯示TabBar
                })
            }
        }
        
    }
}

#Preview {
    FunctionInfoView{ value in
        
    }
}
