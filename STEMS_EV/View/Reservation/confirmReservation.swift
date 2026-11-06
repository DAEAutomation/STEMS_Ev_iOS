//
//  ConfirmReservation.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/1/21.
//

import SwiftUI

struct ConfirmReservation: View {
    @StateObject private var rModel = ReservationViewModel()
    @State var startDate: String = ""
    @State var startTime: String = ""
    @State var endDate: String = ""
    @State var endTime: String = ""
    @State var totalTime: String = ""
    @State var spaceID: Int = 0
    @State var groupName: String = ""
    @State private var isDetailBottomSheet = false
    
    @State private var showAlertView: Bool = false
    @State private var showAlertViewMsg: String = ""
    
    @State private var spaceName: String = ""
    @State private var peakTotal: String = "0"
    @State private var halfPeakTotal: String = "0"
    @State private var offPeakTotal: String = "0"
    @State private var estimatedTotal: String = ""
    
    @State private var cancelGraceMinutes: Int = 0
    @State private var noShowWaitMinutes: Int = 0
    
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var session: SessionManager
    private let authManager = AuthenticationManager.shared
    @Binding var path: [reservationPage]
    
    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [.black, Color(red: 29/255, green: 29/255, blue: 29/255)]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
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
                    Text("ConfirmReservationDetails")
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
                ZStack {
                    RoundedRectangle(cornerRadius: 30)
                        .fill(grayColorHalfOpacity)
                        .frame(height: 150)
                    VStack {
                        Text(startDate)
                            .foregroundStyle(Color.white)
                        Spacer()
                            .frame(height: 15)
                        Text("\(startTime) - \(endTime)")
                            .font(.title)
                            .foregroundStyle(Color.white)
                        Spacer()
                            .frame(height: 15)
                        Text("共\(totalTime)")
                            .font(.callout)
                            .foregroundStyle(Color(red: 114/255, green: 198/255, blue: 235/255))
                    }
                }
                .padding(EdgeInsets(top: 0, leading: 12, bottom: 15, trailing: 12))
                .onTapGesture {
                    withAnimation {
                       
                       
                    }
                }
                
                ZStack {
                    RoundedRectangle(cornerRadius: 30)
                        .fill(grayColorHalfOpacity)
                        .frame(height: 210)
                    VStack {
                        HStack {
                            Text("充電位置")
                                .font(.callout)
                                .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                            Spacer()
                        }
                        .padding(.top,5)
                        .padding(.leading,20)
                        HStack {
                            Text("\(groupName) \(spaceName)")
                                .font(.title3)
                                .foregroundStyle(Color.white)
                            Spacer()
                        }
                        .padding(.top,5)
                        .padding(.leading,20)
                        
                        Rectangle()
                            .frame(height: 1)
                            .foregroundColor(Color(red: 58/255, green: 58/255, blue: 58/255))
                        
                        HStack {
                            Text("預估充電費用")
                                .font(.callout)
                                .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                            Spacer()
                        }
                        .padding(.top,5)
                        .padding(.leading,20)
                        HStack {
                            Text("$\(processAmount(valueString: estimatedTotal))")
                                .font(.title3)
                                .foregroundStyle(Color.white)
                            Spacer()
                        }
                        .padding(.top,5)
                        .padding(.leading,20)
                        
                        HStack {
                            Spacer()
                            Text("詳情")
                                .font(.callout)
                                .foregroundStyle(Color.white)
                                .underline()
                            Image("CaretRight")
                        }
                        .padding(.trailing,30)
                        .onTapGesture {
                            isDetailBottomSheet = true
                        }
                        
                    }
                }
                .padding(EdgeInsets(top: 0, leading: 12, bottom: 5, trailing: 12))
                .onTapGesture {
                    withAnimation {
                       
                       
                    }
                }
                
                HStack {
                    Text("充電規則")
                        .font(.callout)
                        .foregroundStyle(Color.white)
                    Spacer()
                }
                .padding(.leading,20)
                .padding(.bottom,3)
                
                HStack {
                    Text("·開始前 \(cancelGraceMinutes) 分鐘內可免費取消")
                        .font(.caption)
                        .foregroundStyle(Color.white)
                    Spacer()
                }
                .padding(.leading,20)
                .padding(.bottom,2)
                
                HStack {
                    Text("·請在預約開始後 \(noShowWaitMinutes) 分鐘內開始充電，否則預約將自動失效")
                        .font(.caption)
                        .foregroundStyle(Color.white)
                    Spacer()
                }
                .padding(.leading,20)
                .padding(.bottom,2)
                
                HStack {
                    Text("·未報到將計入每月違規次數")
                        .font(.caption)
                        .foregroundStyle(Color.white)
                    Spacer()
                }
                .padding(.leading,20)
                
                Button(action: {
                    Task {
                        let createResult = await rModel.fetchCreateReservation(aSpaceID: spaceID, aStartDate: startDate, aEndDate: endDate, aStartTime: startTime, aEndTime: endTime)
                        if createResult.isLogout {
                            // true -> Refresh Token 過期 -> 重新登入
                            let aRtoken = authManager.getRefreshToken() ?? ""
                            let aEmail = authManager.getUserName() ?? ""
                            _ = await TokenManager.shared.performLogout(rToken: aRtoken, aEmail: aEmail)
                            showAlertView = true
                            showAlertViewMsg = createResult.message
                            // 1.5秒後自動關閉
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                withAnimation {
                                    showAlertView = false
                                    session.logout()
                                }
                            }
                        }else{
                            if createResult.isSuccess == true {
                                showAlertView = true
                                showAlertViewMsg = createResult.createReservationData?.message ?? ""
                                // 1.5秒後自動關閉
                                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                    withAnimation {
                                        showAlertView = false
                                        path.removeAll()
                                    }
                                }
                                
                            }else{
                                showAlertView = true
                                showAlertViewMsg = createResult.message
                                // 1.5秒後自動關閉
                                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                    withAnimation {
                                        showAlertView = false
                                    }
                                }
                            }
                        }
                    }
                    
                }, label: {
                    Text("SubmitReservation")
                        .frame(maxWidth: .infinity)
                        .frame(height: 40)
                        .foregroundStyle(Color.white)
                    
                        .background(
                            Gradient(colors: [Color(red: 96/255, green: 188/255, blue: 229/255), Color(red: 114/255, green: 83/255, blue: 199/255)]),
                            in: RoundedRectangle(
                                cornerRadius: 7,
                                style: .continuous
                            )
                        )
                        .padding(.leading,12)
                        .padding(.trailing,12)
                        .cornerRadius(30)
                })
                .padding(.top,25)
            
                Spacer()
            }
            .onAppear {
                Task {
                    // <-----費用預估----->
                    let result = await rModel.fetchFeeEstimate(aSpaceID: spaceID, aStartDate: startDate, aStartTime: startTime, aEndTime: endTime)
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
                        if result.isSuccess == true {
                            spaceName = result.feeEstimateData?.space_name ?? ""
                            estimatedTotal = result.feeEstimateData?.estimated_total ?? ""
                            
                            for b in result.feeEstimateData?.breakdown ?? [] {
                                if b.period == "peak" {
                                    peakTotal = b.subtotal ?? "0"
                                }else if b.period == "half_peak" {
                                    halfPeakTotal = b.subtotal ?? "0"
                                }else if b.period == "off_peak" {
                                    offPeakTotal = b.subtotal ?? "0"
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
                    
                    // <-----充電規範----->
                    fetchReservationRoleData()
                }
            }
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
            
            
            BottomSheet(isShowing: $isDetailBottomSheet, content: AnyView(RateScheduleBottomSheet(peakAmount: processAmount(valueString: peakTotal), midPeakAmount: processAmount(valueString: halfPeakTotal), offPeakAmount: processAmount(valueString: offPeakTotal), oneBtnAction: {
                isDetailBottomSheet = false
            })), onDismiss: {
                isDetailBottomSheet = false
            })
            
        }
        .toolbar(.hidden, for: .navigationBar) // 隱藏 NavigationBar
    }
    
    //MARK: - Assistant Methods
    
    fileprivate func fetchReservationRoleData() {
        Task {
            let result = await rModel.fetchAvailableDates(aSpaceID: spaceID)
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
                if result.isSuccess == true {
                    //開始前幾分鐘可取消
                    cancelGraceMinutes = result.availableDatesData?.cancel_grace_minutes ?? 0
                    //未到場等待時間
                    noShowWaitMinutes = result.availableDatesData?.no_show_wait_minutes ?? 0
                    
                    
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
    }
    
    /// 將金額字串格式化為顯示用字串（en 地區格式，千分位 ","、小數點 "."）
    ///
    /// 捨入方式為 NumberFormatter 預設的 halfEven（銀行家捨入，剛好 .5 時取偶數）。
    ///
    /// - value >= 1：捨入到整數，帶千分位（52.5 → "52"、53.5 → "54"、1234.6 → "1,235"）
    /// - 0 < value < 1：最多保留兩位小數，去除尾端 0（0.5 → "0.5"、0.125 → "0.12"、0.004 → "0"）
    /// - value <= 0（含負數）：回傳 "0"
    /// - 無法轉成數字：回傳 ""
    fileprivate func processAmount(valueString:String) -> String {
        guard let value = Double(valueString) else {
            return ""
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
    ConfirmReservation(path: .constant([]))
}
