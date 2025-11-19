//
//  BindingView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/8/8.
//

import SwiftUI

struct BindingView: View {

    @StateObject private var bModel = BindingViewModel()
    @State private var qrOrInput: Bool = true //true:QR false:Input
    @State private var isShowingBottomSheet = false
    @FocusState var isInputActive: Bool
    @Environment(\.dismiss) private var dismiss
    var dismissAction: () -> Void
    @State private var showAlertView: Bool = false
    @State private var showAlertViewMsg: String = ""
    @State private var isScanning = true   // 控制是否掃描中
    @State private var fieldName:String = ""
    @State private var chargerName:String = ""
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
            
            if qrOrInput {
                // 系統內建掃描器
                DataScannerRepresentable(onRecognize: { value in
                    if let value = value {
                        bModel.deviceCode = value
                        
                        Task {
                            let result = await bModel.fetchChargerInfo()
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
                                    if result.chargerData?.pair_enable == true {
                                        //有配對碼
                                        isShowingBottomSheet = true
                                        self.fieldName = result.chargerData?.field_name ?? ""
                                        self.chargerName = result.chargerData?.charger_name ?? ""
                                    }else{
                                        //無配對碼
                                        Task {
                                            let bindResult = await bModel.bindDevice()
                                            if bindResult.isLogout {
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
                                                if bindResult.isSuccess {
                                                    showAlertView = true
                                                    showAlertViewMsg = "BindSuccess".localized()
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
                                                    showAlertViewMsg = bindResult.message
                                                    // 1.5秒後自動關閉
                                                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                                        withAnimation {
                                                            showAlertView = false
                                                            isScanning = true //再次啟動掃描
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }else{
                                    showAlertView = true
                                    showAlertViewMsg = result.message
                                    // 1.5秒後自動關閉
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                        withAnimation {
                                            showAlertView = false
                                            isScanning = true //再次啟動掃描
                                        }
                                    }
                                }
                            }
                        }
                    }
                    
                }, isScanning: $isScanning)
                .ignoresSafeArea()
                
            }
       
            VStack {
                // <-----QR掃描頁面----->
                if qrOrInput {
                    Spacer()
                        .frame(height: 10)
                    ZStack {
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
                    
                    VStack {
                        Spacer()
                            .frame(height: 100)
            
                        Text("ScanChargerQRCode")
                            .foregroundStyle(.white)
                            .font(.callout)
                        Spacer()
                            .frame(height: 50)
                        HStack {
                            Spacer()
                                .frame(width: 50)
                            CornerOverlay(color: Color(red: 255/255, green: 255/255, blue: 255/255))
                            Spacer()
                                .frame(width: 50)
                        }
                    }
                    
                    Spacer()
                    
                    //tab頁面切換
                    HStack (spacing: 0){
                        Button(action: {
                            withAnimation {
                                qrOrInput = true
                            }
                        }, label: {
                            Text("ScanToBind")
                                .foregroundStyle(.black)
                                .font(.title3)
                                .bold()
                                .frame(maxWidth: .infinity, maxHeight: 100)
                                
                        })
                        .background(Color(red: 217/255, green: 217/255, blue: 217/255))
                        
                        Button(action: {
                            withAnimation {
                                qrOrInput = false
                                bModel.deviceCode = ""
                            }
                        }, label: {
                            Text("BindWithNumber")
                                .foregroundStyle(.white)
                                .font(.title3)
                                .bold()
                                .frame(maxWidth: .infinity, maxHeight: 100)
                        })
                        .background(Color(red: 62/255, green: 62/255, blue: 62/255))
                    }
                    
                    
                }else{
                    
                    // <-----輸入號碼頁面----->
                    Spacer()
                        .frame(height: 10)
                    ZStack {
                        Text("ChargerBinding")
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
                    Spacer()
                        .frame(height: 100)
                    
                    ZStack (alignment: .leading){
                        if bModel.deviceCode.isEmpty{
                            Text("EnterChargerNumber")
                                .font(.callout)
                                .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                .padding(.leading,20)
                        }
                        TextField("",text:$bModel.deviceCode)
                            .focused($isInputActive)
                            .foregroundColor(.white)
                            .submitLabel(.done)
                            .padding(.leading,20)
                    }
                    Spacer()
                        .frame(height: 10)
                    Rectangle()
                        .frame(height: 1)
                        .foregroundColor(.white)
                        .padding(.leading, 16)
                        .padding(.trailing, 16)
                    Spacer()
                        .frame(height: 60)
                    
                    Button(action: {
                        Task {
                            let result = await bModel.fetchChargerInfo()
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
                                    if result.chargerData?.pair_enable == true {
                                        //有配對碼
                                        isShowingBottomSheet = true
                                        self.fieldName = result.chargerData?.field_name ?? ""
                                        self.chargerName = result.chargerData?.charger_name ?? ""
                                    }else{
                                        //無配對碼
                                        Task {
                                            let bindResult = await bModel.bindDevice()
                                            if bindResult.isLogout {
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
                                                if bindResult.isSuccess {
                                                    showAlertView = true
                                                    showAlertViewMsg = "BindSuccess".localized()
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
                                                    showAlertViewMsg = bindResult.message
                                                    // 1.5秒後自動關閉
                                                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                                        withAnimation {
                                                            showAlertView = false
                                                            isScanning = true //再次啟動掃描
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }else{
                                    showAlertView = true
                                    showAlertViewMsg = result.message
                                    // 1.5秒後自動關閉
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                        withAnimation {
                                            showAlertView = false
                                            isScanning = true //再次啟動掃描
                                        }
                                    }
                                }
                            }
                            
                        }
                    }, label: {
                        Text("BindConnection")
                            .frame(maxWidth: .infinity, maxHeight: 40)
                            .foregroundStyle(Color.white)
                            .background(
                                Gradient(colors: [Color(red: 96/255, green: 188/255, blue: 229/255), Color(red: 114/255, green: 83/255, blue: 199/255)]),
                                in: RoundedRectangle(
                                    cornerRadius: 7,
                                    style: .continuous
                                )
                            )
                            .padding(.leading,30)
                            .padding(.trailing,30)
                    })
                    
                    Spacer()
                    //tab頁面切換
                    HStack (spacing: 0){
                        Button(action: {
                            withAnimation {
                                qrOrInput = true
                            }
                        }, label: {
                            Text("ScanToBind")
                                .foregroundStyle(.white)
                                .font(.title3)
                                .bold()
                                .frame(maxWidth: .infinity, maxHeight: 100)
                                
                        })
                        .background(Color(red: 62/255, green: 62/255, blue: 62/255))
                        
                        
                        Button(action: {
                            withAnimation {
                                qrOrInput = false
                                bModel.deviceCode = ""
                            }
                        }, label: {
                            Text("BindWithNumber")
                                .foregroundStyle(.black)
                                .font(.title3)
                                .bold()
                                .frame(maxWidth: .infinity, maxHeight: 100)
                        })
                        .background(Color(red: 217/255, green: 217/255, blue: 217/255))
                    }
                }

            }
            .ignoresSafeArea(edges: .bottom)

            BottomSheet(isShowing: $isShowingBottomSheet, content: AnyView(ScannerSheetWithInputView(projectName: fieldName, deviceName: chargerName, oneBtnAction: { inputCode in
                Task {
                    let result = await bModel.bindDevice(pairingCode: inputCode)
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
                            showAlertViewMsg = "BindSuccess".localized()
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
                isShowingBottomSheet = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    isScanning = true
                }
                
            })), onDismiss: {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    isScanning = true
                }
            })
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
    BindingView(dismissAction: {})
}
