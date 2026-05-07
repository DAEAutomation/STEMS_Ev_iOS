//
//  CreditBindingView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/10/13.
//

import SwiftUI

struct CreditBindingView: View {
    
    @StateObject private var cbModel = CreditBindingViewModel()
    @StateObject private var dModel = DeviceViewModel()
//    @StateObject private var hModel = HomeInfoViewModel()
    @Binding var goToCreditBindingPage: Bool
    @State private var qrOrInput: Bool = true //true:QR false:Input
    @State private var isShowingBottomSheet = false
    @State private var goNextCreditInfoPage = false
    @State private var goNextCreditInfoPageAlertMsg: String = ""
    @State private var goNextCreditInfoPageDepositName: String = ""
    @State private var goNextCreditInfoPageDepositAmount: String = ""
    @State private var goNextCreditInfoPageDepositMaxCredit: String = ""
    @State var chargerName: String = ""
    @State var currentDeviceCode: String = ""
    @FocusState var isInputActive: Bool
    @Environment(\.dismiss) private var dismiss
    @Environment(\.horizontalSizeClass) var horizontalSizeClass
    var dismissAction: () -> Void
    @State private var isScanning = true   // 控制是否掃描中
    @State private var showAlertView: Bool = false
    @State private var showAlertViewMsg: String = ""
    var isIPad: Bool {
        horizontalSizeClass == .regular
    }
    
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
                    if dModel.mode == 2 || dModel.mode == 4 {
                        showAlertView = true
                        showAlertViewMsg = dModel.mode == 2 ? "設備異常中，無法進行儲值" : "設備維護中，無法進行儲值"
                        // 1.5秒後自動關閉
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            withAnimation {
                                showAlertView = false
                                dismiss()
                                dismissAction()
                            }
                        }
                    }else{
                        if let value = value {
                            if value != "" {
                                cbModel.creditMethod = 1
                                cbModel.mqttTransaction(depositCode: value, deviceCode: currentDeviceCode)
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
                    Spacer()
                        .frame(height: 30)
                    HStack {
                        Spacer()
                            .frame(width: 30)
                        Text("Balance")
                            .font(.title)
                            .bold()
                            .foregroundStyle(.white)
                        Text("$\(formatAmount(Double(dModel.creditValue) ?? 0.0))")
                            .font(.title)
                            .bold()
                            .foregroundStyle(.white)
                        Spacer()
                    }
                    HStack {
                        Spacer()
                            .frame(width: 30)
                        Text(chargerName)
                            .font(.title3)
                            .foregroundStyle(Color.white)
                    
                        Spacer()
                    }
                    
                    VStack {
                        Spacer()
                            .frame(height: 50)
            
                        Text("ScanTopUpQRCode")
                            .foregroundStyle(.white)
                            .font(.callout)
                        Spacer()
                            .frame(height: 50)
                        if !isIPad {
                            HStack {
                                Spacer()
                                    .frame(width: 50)
                                CornerOverlay(color: Color(red: 255/255, green: 255/255, blue: 255/255))
                                Spacer()
                                    .frame(width: 50)
                            }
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
                            Text("ScanTopUp")
                                .foregroundStyle(.black)
                                .font(.title3)
                                .bold()
                                .frame(maxWidth: .infinity, maxHeight: 100)
                                
                        })
                        .background(Color(red: 217/255, green: 217/255, blue: 217/255))
                        
                        Button(action: {
                            withAnimation {
                                qrOrInput = false
                            }
                        }, label: {
                            Text("NumberTopUp")
                                .foregroundStyle(.white)
                                .font(.title3)
                                .bold()
                                .frame(maxWidth: .infinity, maxHeight: 100)
                        })
                        .background(Color(red: 62/255, green: 62/255, blue: 62/255))
                    }
                    
                }else {
                    // <-----輸入號碼頁面----->
                    Spacer()
                        .frame(height: 10)
                    ZStack {
                        Text("TopUpMachineTopUp")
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
                        .frame(height: 30)
                    HStack {
                        Spacer()
                            .frame(width: 30)
                        Text("Balance")
                            .font(.title)
                            .bold()
                            .foregroundStyle(.white)
                        Text("$\(formatAmount(Double(dModel.creditValue) ?? 0.0))")
                            .font(.title)
                            .bold()
                            .foregroundStyle(.white)
                        Spacer()
                    }
                    HStack {
                        Spacer()
                            .frame(width: 30)
                        Text(chargerName)
                            .font(.title3)
                            .foregroundStyle(Color.white)
                    
                        Spacer()
                    }
                    Spacer()
                        .frame(height: 50)
                    VStack {
                        ZStack (alignment: .leading){
                            if cbModel.depositCode.isEmpty{
                                Text("EnterTopUpMachineNumber")
                                    .font(.callout)
                                    .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                    .padding(.leading,20)
                            }
                            TextField("",text:$cbModel.depositCode)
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
                            if dModel.mode == 2 || dModel.mode == 4 {
                                showAlertView = true
                                showAlertViewMsg = dModel.mode == 2 ? "設備異常中，無法進行儲值" : "設備維護中，無法進行儲值"
                                // 1.5秒後自動關閉
                                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                    withAnimation {
                                        showAlertView = false
                                        dismiss()
                                        dismissAction()
                                    }
                                }
                            }else{
                                cbModel.credit()
                                cbModel.mqttTransaction(depositCode: cbModel.depositCode, deviceCode: currentDeviceCode)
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
                                Text("ScanTopUp")
                                    .foregroundStyle(.white)
                                    .font(.title3)
                                    .bold()
                                    .frame(maxWidth: .infinity, maxHeight: 100)
                                    
                            })
                            .background(Color(red: 62/255, green: 62/255, blue: 62/255))
                            
                            
                            Button(action: {
                                withAnimation {
                                    qrOrInput = false
                                }
                            }, label: {
                                Text("NumberTopUp")
                                    .foregroundStyle(.black)
                                    .font(.title3)
                                    .bold()
                                    .frame(maxWidth: .infinity, maxHeight: 100)
                            })
                            .background(Color(red: 217/255, green: 217/255, blue: 217/255))
                        }
                    }
                }
            }
            .ignoresSafeArea(edges: .bottom)
            
            .navigationDestination(isPresented: $cbModel.shouldNavigateToNextPage) {
                CreditInfoView(connectedSuccessMsg: cbModel.connectedMessage, creditValue: cbModel.depositAmount, depositName: cbModel.depositName, chargerName: chargerName, maxCreditValue: cbModel.maxCreditAmount, dismissToHomePage: {
                    // 這裡執行回到第一頁的邏輯
                    goToCreditBindingPage = false
                })
                
            }
        }
        .onChange(of: dModel.mode) { newMode in
            if newMode == 2 || newMode == 4 {
                showAlertView = true
                showAlertViewMsg = newMode == 2 ? "設備異常中，無法進行儲值" : "設備維護中，無法進行儲值"
                // 1.5秒後自動關閉
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    withAnimation {
                        showAlertView = false
                        dismiss()
                        dismissAction()
                    }
                }
            }else if dModel.mode == 5 || dModel.mode == 6 {
                showAlertView = true
                showAlertViewMsg = "免費模式，無法進行儲值"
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
        // 監聽 ViewModel 的錯誤狀態
        .onChange(of: cbModel.shouldShowError) { newValue in
            if newValue {
                showAlertView = true
                showAlertViewMsg = cbModel.errorMessage
                cbModel.shouldShowError = false // 重置狀態
                // 1.5秒後自動關閉
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    withAnimation {
                        showAlertView = false
                        isScanning = true
                    }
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
    
    fileprivate func formatAmount(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        formatter.maximumFractionDigits = 2
        formatter.minimumFractionDigits = 0
        return formatter.string(from: NSNumber(value: value)) ?? "\(value)"
    }
}

#Preview {
    CreditBindingView(goToCreditBindingPage: .constant(false), dismissAction: {})
}
