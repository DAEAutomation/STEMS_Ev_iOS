//
//  FunctionInfoView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/7/25.
//

import SwiftUI

struct FunctionInfoView: View {
    
    @State private var showSettingFullScreenPage = false
    @State private var showDeviceFullScreenPage = false
    @State private var showCreditFullScreenPage = false
    
    let showTabBar: (Bool) -> Void
    
    
    // 設定兩欄的 GridItem 配置
    let columns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible())
    ]
    
    var body: some View {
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
                                .foregroundStyle(Color.white)
                            Spacer()
                        }
                        
                        LazyVGrid(columns: columns, spacing: 20) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 30)
                                    .fill(Color(red: 44/255, green: 44/255, blue: 44/255).opacity(0.5))
                                    .frame(height: 110)
                                VStack {
                                    Image("PiggyBank")
                                    Spacer()
                                        .frame(height: 10)
                                    Text("Credit")
                                        .foregroundColor(.white)
                                        .bold()
                                }
                                
                            }
                            .onTapGesture {
                                withAnimation {
                                    showCreditFullScreenPage = true
                                    showTabBar(false)
                                }
                            }
                            ZStack {
                                RoundedRectangle(cornerRadius: 30)
                                    .fill(Color(red: 44/255, green: 44/255, blue: 44/255).opacity(0.5))
                                    .frame(height: 110)
                                VStack {
                                    Image("ChargingStation")
                                    Spacer()
                                        .frame(height: 10)
                                    Text("DeviceManagement")
                                        .foregroundColor(.white)
                                }
                                
                            }
                            .onTapGesture {
                                withAnimation {
                                    showDeviceFullScreenPage = true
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
                                .foregroundStyle(Color.white)
                            Spacer()
                        }
                        LazyVGrid(columns: columns, spacing: 20) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 30)
                                    .fill(grayColorHalfOpacity)
                                    .frame(height: 110)
                                VStack {
                                    Image("GearSix")
                                    
                                    Spacer()
                                        .frame(height: 10)
                                    Text("SystemConfig")
                                        .foregroundColor(.white)
                                        .bold()
                                }
                            }
                            .onTapGesture {
                                withAnimation {
                                    showSettingFullScreenPage = true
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
                            Text("ContactUs".localized())
                                .foregroundStyle(Color.white)
                                .font(.callout)
                            Spacer()
                        }
                        HStack {
                            Spacer()
                                .frame(width: 20)
                            Text("服務時間：週一至週五 08:30 ~ 12:30, 13:30 ~ 17:30")
                                .foregroundStyle(Color.white)
                                .font(.caption)
                            Spacer()
                        }
                        Spacer()
                            .frame(height: 20)
                        VStack {
                            ZStack {
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(grayColorHalfOpacity)
                                    .frame(height: 60)
                                HStack {
                                    Spacer()
                                        .frame(width: 30)
                                    VStack (alignment: .leading){
                                        Spacer()
                                            .frame(height: 15)
                                        Text("02-7742-0333")
                                            .foregroundStyle(Color.white)
                                            .font(.title3)
                                        Spacer()
                                            .frame(height: 15)
                                    }
                                    Spacer()
                                    Image("PhoneOutgoing")
                                    Spacer()
                                        .frame(width: 30)
                                }
                                
                            }
                            .padding(EdgeInsets(top: 0, leading: 5, bottom: 5, trailing: 5))
                            .onTapGesture {
                                
                            }
                            ZStack {
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(grayColorHalfOpacity)
                                    .frame(height: 60)
                                HStack {
                                    Spacer()
                                        .frame(width: 30)
                                    VStack (alignment: .leading){
                                        Spacer()
                                            .frame(height: 15)
                                        Text("JoinOfficialLINE")
                                            .foregroundStyle(Color.white)
                                            .font(.title3)
                                        Spacer()
                                            .frame(height: 15)
                                    }
                                    Spacer()
                                    Image("UserCirclePlus")
                                    Spacer()
                                        .frame(width: 30)
                                }
                            }
                            .padding(EdgeInsets(top: 0, leading: 5, bottom: 5, trailing: 5))
                            .onTapGesture {
                                
                            }
                        }
                        Spacer()
                            .frame(height: 60)
                    }
                }
                .padding(.bottom)
            }
            
            if showDeviceFullScreenPage {
                DeviceManagementView(showSelfPage: $showDeviceFullScreenPage, dismissAction: {
                    showTabBar(true) //顯示TabBar
                })
                .transition(.move(edge: .trailing))
                .zIndex(1) // 確保在上層
            }
            if showSettingFullScreenPage {
                SettingView(showSelfPage: $showSettingFullScreenPage, dismissAction: {
                    showTabBar(true) //顯示TabBar
                })
                .transition(.move(edge: .trailing))
                .zIndex(1) // 確保在上層
            }
            if showCreditFullScreenPage {
                CreditInfoView(showSelfPage: $showCreditFullScreenPage, dismissAction: {
                    showTabBar(true) //顯示TabBar
                })
                .transition(.move(edge: .trailing))
                .zIndex(1) // 確保在上層
            }
            
        }
        
    }
}

#Preview {
    FunctionInfoView{ value in
        
    }
}
