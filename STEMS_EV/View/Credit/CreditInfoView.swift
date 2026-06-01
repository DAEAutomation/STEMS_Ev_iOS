//
//  CreditInfoView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/7/24.
//

import SwiftUI

struct CreditInfoView: View {

    @StateObject private var cModel = CreditInfoViewModel()
    @StateObject private var cbModel = CreditBindingViewModel()
    @State var connectedSuccessMsg: String = ""
    @State var creditValue: String = ""
    @State var depositName: String = ""
    @State var chargerName: String = ""
    @State var currentDeviceCode: String = ""
    @State var maxCreditValue: String = ""
    @State var topUpAmount: String = "0"
    @FocusState var isInputActive: Bool
    @Environment(\.dismiss) private var dismiss
    @State private var showAlertView: Bool = false
    @State private var showAlertViewMsg: String = ""
    let dismissToHomePage: () -> Void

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
                    Text("TopUpMachineTopUp")
                        .foregroundStyle(.white)
                        .font(.title3)
                        .bold()
                    HStack {
                        Button(action: {
                            dismiss()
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
                        .frame(width: 20)
                    Text(depositName)
                        .font(.title)
                        .bold()
                        .foregroundStyle(.white)
                    Spacer()
                }
                Spacer()
                    .frame(height: 20)
                HStack {
                    Spacer()
                        .frame(width: 20)
                    Text(chargerName)
                        .font(.title3)
                        .foregroundStyle(Color.white)
                
                    Spacer()
                }
                Spacer()
                    .frame(height: 10)
                HStack () {
                    Spacer()
                        .frame(width: 20)
                    ZStack {
                        RoundedRectangle(cornerRadius: 30)
                            .fill(grayColorHalfOpacity)
                            .frame(height: 60)
                        HStack {
                            Spacer()
                                .frame(width: 25)
                            Image("MainPiggyBank")
                                .foregroundStyle(Color.white)
                            Text("$")
                                .foregroundStyle(.white)
                                .font(.title3)
                            Text(processAmount(valueString: creditValue))
                                .foregroundStyle(.white)
                                .font(.title3)
                            Spacer()
                                .frame(width: 30)
                            
                            Spacer()
                        }
                    }
                    Spacer()
                        .frame(width: 30)
                    Image("SCK400")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 120) // 調整大小

                    Spacer()
                        .frame(width: 20)
                }
                Spacer()
                    .frame(height: 5)
                
                HStack {
                    Spacer()
                        .frame(width: 20)
                    Text("FollowTopUpMachineInstructions")
                        .foregroundStyle(.white)
                        .font(.title3)
                    Spacer()
                }
                HStack {
                    Spacer()
                        .frame(width: 20)
                    Text("VerifyAmountBelow")
                        .foregroundStyle(.white)
                        .font(.title3)
                    Spacer()
                }
                Spacer()
                    .frame(height: 30)
                ZStack {
                    RoundedRectangle(cornerRadius: 30)
                        .fill(grayColorHalfOpacity)
                        .frame(height: 150)
                    
                    HStack {
                        Spacer()
                            .frame(width: 30)
                        VStack (alignment: .leading){
                            Text("CurrentTopUpAmount")
                                .foregroundStyle(.white)
                            Spacer()
                                .frame(height: 30)
                            HStack (alignment: .lastTextBaseline){
                                Text("$")
                                    .foregroundStyle(.white)
                                    .font(.callout)
                                Text(processAmount(valueString: String(cModel.topUpAmount)))
                                    .foregroundStyle(.white)
                                    .font(.largeTitle)
                                Text("/")
                                    .foregroundStyle(.white)
                                    .font(.callout)
                                Text("$")
                                    .foregroundStyle(.white)
                                    .font(.callout)
                                Text(maxCreditValue)
                                    .foregroundStyle(.white)
                                    .font(.callout)
                            }
                        }
                        Spacer()
                           
                    }
                }.padding(EdgeInsets(top: 0, leading: 15, bottom: 0, trailing: 15))
                
                Spacer()
            }
            .ignoresSafeArea(edges: .bottom)
        }
        .onAppear {
            showAlertView = true
            showAlertViewMsg = connectedSuccessMsg
            // 1.5秒後自動關閉
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                withAnimation {
                    showAlertView = false
                    
                }
            }

        }
        // 監聽 ViewModel 的錯誤狀態
        .onChange(of: cModel.shouldShowAlert) { newValue in
            if newValue {
                showAlertView = true
                showAlertViewMsg = cModel.alertMessage
                cbModel.shouldShowError = false // 重置狀態
                // 1.5秒後自動關閉
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    withAnimation {
                        showAlertView = false
                        if cModel.alertMessage == "TransactionCancellation".localized() {
                            dismiss()
                        }else if cModel.alertMessage == "TransactionSuccessful".localized() {
                            dismissToHomePage()
                        }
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
    
    //處理金額顯示 (四捨五入，但小於1時無需四捨五入直接小數點兩位顯示即可)
    fileprivate func processAmount(valueString:String) -> String {
        guard let value = Double(valueString) else {
            return "0"
        }
        
        let formatter = NumberFormatter()
        formatter.usesGroupingSeparator = true
        formatter.groupingSeparator = ","
        formatter.decimalSeparator = "."
        formatter.locale = Locale(identifier: "en")
        
        if value >= 1 {
            // 大於等於 1：四捨五入到整數
            // 顯示整數，帶千分位
            formatter.minimumFractionDigits = 0
            formatter.maximumFractionDigits = 0
            return formatter.string(from: NSNumber(value: value)) ?? "0"
        } else if value > 0 {
            // 大於 0 但小於 1：顯示小數點後兩位
            // 顯示小數點後兩位，帶千分位
            formatter.minimumFractionDigits = 0
            formatter.maximumFractionDigits = 2
            return formatter.string(from: NSNumber(value: value)) ?? "0"
        } else {
            // 等於 0
            return "0"
        }
    }
}

#Preview {
    CreditInfoView( dismissToHomePage: {})
}
