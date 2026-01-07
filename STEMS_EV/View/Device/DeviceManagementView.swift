//
//  DeviceManagementView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/8/1.
//

import SwiftUI

struct DeviceManagementView: View {
    @StateObject private var dModel = DeviceViewModel()
    @StateObject private var bModel = BindingViewModel()
    @State private var isShowingBottomSheet = false
    @State private var isHaveDevice = false
    @State private var devices:[MultipleChargerData] = []
    @State private var selectDeviceCode: String = ""
    @State private var selectChargerID: Int = 0
    @State private var selectChargerName: String = ""
    @State private var goNextBindingPage = false
    @Environment(\.dismiss) private var dismiss
    var dismissAction: () -> Void
    @State private var showAlertView: Bool = false
    @State private var showAlertViewMsg: String = ""
    @EnvironmentObject var session: SessionManager
    private let authManager = AuthenticationManager.shared
    
    var body: some View {
        ZStack {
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
                Spacer()
                    .frame(height: 10)
                
                ZStack {
                    Text("DeviceManagement")
                        .foregroundStyle(.white)
                        .font(.title3)
                        .bold()
                    HStack {
                        Button(action: {
                            dismiss()
                            dismissAction()
                        },
                        label: {
                            Image("ArrowBendUpLeft")
                        })
                        Spacer()
                        Button(action: {
                            goNextBindingPage = true
                        },
                        label: {
                            Image("Plus")
                        })
                        Spacer()
                            .frame(width: 20)
                    }
                    .padding(.leading,10)
                }
                if isHaveDevice {
                    ScrollView {
                        Spacer()
                            .frame(height: 20)
                        LazyVStack {
                            ForEach(0..<devices.count, id: \.self) { index in
                                ZStack {
                                    RoundedRectangle(cornerRadius: 20)
                                        .fill(grayColorHalfOpacity)
                                        .frame(height: 80)
                                    HStack {
                                        Spacer()
                                            .frame(width: 30)
                                        VStack (alignment: .leading){
                                            Spacer()
                                                .frame(height: 15)
                                            Text("\(devices[index].field_name ?? "") - \(devices[index].charger_name ?? "")")
                                                .foregroundStyle(Color.white)
                                                .font(.title3)
                                            Spacer()
                                                .frame(height: 10)
                                            Text("\("ElectricMeterNumber".localized())：\(devices[index].device_code ?? "")")
                                                .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255))
                                                .font(.subheadline)
                                            Spacer()
                                                .frame(height: 15)
                                        }
                                        Spacer()
                                        Button(action: {
                                            isShowingBottomSheet.toggle()
                                            selectDeviceCode = devices[index].device_code ?? ""
                                            selectChargerID = devices[index].charger_id ?? 0
                                            selectChargerName = devices[index].charger_name ?? ""
                                        }, label: {
                                            Text("Unbind")
                                                .frame(maxWidth: 100, maxHeight: 40)
                                                .foregroundStyle(.white)
                                                .font(.headline)
                                                .background(Color(red: 245/255, green: 84/255, blue: 84/255),
                                                            in: RoundedRectangle(
                                                                cornerRadius: 16,
                                                                style: .continuous
                                                            ))
                                        })
                                        Spacer()
                                            .frame(width: 20)
                                    }
                                    
                                }
                                .padding(EdgeInsets(top: 0, leading: 12, bottom: 5, trailing: 12))
                                .onTapGesture {
                                    
                                }
                            }
                        }
                    }
                }else{
                    Spacer()
                        .frame(height: 30)
                    HStack {
                        Spacer()
                            .frame(width: 15)
                        Text("NotBound")
                            .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                            .font(.title3)
                        Spacer()
                    }
                    Spacer()
                }
                
            }
            .onAppear {
                Task {
                    let result = await dModel.fetchMultipleDevice()
                    if result.isLogout {
                        // true -> Refresh Token 過期 -> 重新登入
                        let aRtoken = authManager.getRefreshToken() ?? ""
                        let aEmail = authManager.getUserName() ?? ""
                        _ = await TokenManager.shared.performLogout(rToken: aRtoken, aEmail: aEmail)
                        showAlertView = true
                        showAlertViewMsg = result.message
                        // 1.5秒後自動關閉
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            withAnimation {
                                showAlertView = false
                                session.logout()
                            }
                        }
                    }else{
                        if result.isSuccess {
                            let count = result.multipleDeviceData?.chargers?.count ?? 0
                            if count > 0 {
                                isHaveDevice = true
                                let chargers:[MultipleChargerData] = result.multipleDeviceData?.chargers ?? []
                                devices = chargers
                            }
                        }else{
                            //暫時解法
                            if result.message != "使用者未綁定電表!" {
                                showAlertView = true
                                showAlertViewMsg = result.message
                                // 1.5秒後自動關閉
                                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                    withAnimation {
                                        showAlertView = false
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .navigationDestination(isPresented: $goNextBindingPage) {
                BindingView(dismissAction: {})
            }

            BottomSheet(isShowing: $isShowingBottomSheet, content: AnyView(TextAndTwoBtnBottomSheet(titleContent: "\("ConfirmActionPrefix".localized()) \(selectChargerName) \("Unbind".localized())?", oneBtnText: "Unbind", twoBtnText: "Cancel", oneBtnColor: Color(red: 245/255, green: 84/255, blue: 84/255), oneBtnAction: {
                Task {
                    let result = await bModel.unBindDevice(deviceCode: selectDeviceCode, chargerID: selectChargerID)
                    if result.isLogout {
                        // true -> Refresh Token 過期 -> 重新登入
                        let aRtoken = authManager.getRefreshToken() ?? ""
                        let aEmail = authManager.getUserName() ?? ""
                        _ = await TokenManager.shared.performLogout(rToken: aRtoken, aEmail: aEmail)
                        showAlertView = true
                        showAlertViewMsg = result.message
                        // 1.5秒後自動關閉
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            withAnimation {
                                showAlertView = false
                                session.logout()
                            }
                        }
                    }else{
                        if result.isSuccess {
                            showAlertView = true
                            showAlertViewMsg = "UnbindSuccess".localized()
                            // 1.5秒後自動關閉
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                withAnimation {
                                    showAlertView = false
                                    dismiss()
                                    dismissAction()
                                }
                            }
                        }else{
                            showAlertView = true
                            showAlertViewMsg = result.message
                            // 1.5秒後自動關閉
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                withAnimation {
                                    showAlertView = false
                                }
                            }
                        }
                    }
                }
            }, twoBtnAction: {
                isShowingBottomSheet.toggle()
            })), onDismiss: {})
        }
        .toolbar(.hidden, for: .navigationBar) // 隱藏 NavigationBar
        // 用 overlay 蓋在最上層
        .overlay {
            if showAlertView {
                // Alert 本體
                AlertView(alertMessage: showAlertViewMsg)
                    .transition(.opacity) // 動畫效果
                    .zIndex(1) // 確保在最上層
            }
        }
        .animation(.easeInOut, value: showAlertView)
    }
}

#Preview {
    DeviceManagementView(dismissAction: {})
}
