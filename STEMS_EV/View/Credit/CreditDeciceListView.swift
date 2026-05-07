//
//  CreditDeciceListView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/10/16.
//

import SwiftUI

struct CreditDeciceListView: View {
    @StateObject private var dModel = DeviceViewModel()
    @State private var isShowingBottomSheet = false
    @State private var isHaveDevice = false
    @State private var devices:[MultipleChargerData] = []
    @State private var selectDeviceCode: String = ""
    @State private var selectChargerID: Int = 0
    @State private var selectChargerName: String = ""
    @State private var goNextCreditPage = false
    @State private var savedDeviceCodeE8: String? = nil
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
                    Text("SelectParkingForTopUp")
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
                        
                    }
                    .padding(.leading,10)
                }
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
                                        HStack {
                                            Text("\(devices[index].field_name ?? "") ")
                                                .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255))
                                                .font(.subheadline)
                                            Spacer()
                                                .frame(width: 25)
                                        }
                                        Spacer()
                                            .frame(height: 10)
                                        HStack {
                                            Text(devices[index].charger_name ?? "")
                                                .foregroundStyle(.white)
                                                .font(.title3)
                                            Spacer()
                                        }
                                        
                                        Spacer()
                                            .frame(height: 15)
                                    }
                                    Spacer()
                                    Image("CaretRight")
                                    Spacer()
                                        .frame(width : 20)
                                }
                                
                            }
                            .padding(EdgeInsets(top: 0, leading: 12, bottom: 5, trailing: 12))
                            .onTapGesture {
                                selectDeviceCode = devices[index].device_code ?? ""
                                selectChargerName = devices[index].charger_name ?? ""
                                let encryptDeviceCode = EvAES.encryptText(value: selectDeviceCode)
                                UserDefaults.EvInfo.save(value: encryptDeviceCode, forKey: .E8)
                                dModel.mqttConnect()
                                MqttManager.shared.onErrorAlert = { massage in
                                    showAlertView = true
                                    showAlertViewMsg = massage
                                    // 1.5秒後自動關閉
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                        withAnimation {
                                            showAlertView = false
                                        }
                                    }
                                }
                                
                                MqttManager.shared.onSuccess = {
                                    goNextCreditPage = true
                                    
                                }
                            }
                        }
                    }
                }
            }
            .onAppear {
                if savedDeviceCodeE8 == nil {
                    savedDeviceCodeE8 = UserDefaults.EvInfo.string(forKey: .E8)
                }
                Task {
                    dModel.mqttDisconnect()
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
                            showAlertView = true
                            showAlertViewMsg = result.message
                            // 1.5秒後自動關閉
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                withAnimation {
                                    showAlertView = false
                                    dismiss()
                                    dismissAction()
                                }
                            }
                        }
                    }
                }
            }
            .navigationDestination(isPresented: $goNextCreditPage) {
                CreditBindingView(goToCreditBindingPage: $goNextCreditPage, chargerName: selectChargerName, currentDeviceCode: selectDeviceCode , dismissAction: {

                })
            }
            .onDisappear {
                // 真的離開(不是往前 push 到 CreditBindingView)時還原 home 的 .E8
                if !goNextCreditPage {
                    restoreHomeDevice()
                }
            }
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

    private func restoreHomeDevice() {
        if let original = savedDeviceCodeE8 {
            UserDefaults.EvInfo.save(value: original, forKey: .E8)
            savedDeviceCodeE8 = nil
        }
        dModel.mqttDisconnect()
    }
}

#Preview {
    CreditDeciceListView(dismissAction: {})
}
