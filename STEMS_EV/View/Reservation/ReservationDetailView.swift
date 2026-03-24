//
//  ReservationDetailView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/1/19.
//

import SwiftUI

struct ReservationDetailView: View {
    @StateObject private var rModel = ReservationViewModel()
    @State var detail: ReservationListDetail?
    @State private var showAlertView: Bool = false
    @State private var showAlertViewMsg: String = ""
    
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var session: SessionManager
    private let authManager = AuthenticationManager.shared
    
    var dismissAction: () -> Void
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
                    Text("ReserveDetail")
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
                ZStack {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(grayColorHalfOpacity)
                        .frame(height: 250)
                    VStack {
                        HStack {
                            Spacer()
                                .frame(width: 20)
                            Text("Location")
                                .font(.title3)
                                .foregroundStyle(Color.white)
                                .frame(width: 105,alignment: .leading)
                            Spacer()
                            Text(detail?.group_name ?? "")
                                .foregroundStyle(Color.white)
                                .font(.title3)
                                .frame(width: 125,alignment: .leading)
                            Spacer()
                        }
                        .padding(.bottom,10)
                        
                        HStack {
                            Spacer()
                                .frame(width: 20)
                            Text("ParkingSpace")
                                .font(.title3)
                                .foregroundStyle(Color.white)
                                .frame(width: 105,alignment: .leading)
                            Spacer()
                            Text(detail?.space_name ?? "")
                                .foregroundStyle(Color.white)
                                .font(.title3)
                                .frame(width: 125,alignment: .leading)
                            Spacer()
                        }
                        .padding(.bottom,10)
                        HStack {
                            Spacer()
                                .frame(width: 20)
                            Text("ReservationDate")
                                .font(.title3)
                                .foregroundStyle(Color.white)
                                .frame(width: 105,alignment: .leading)
                            Spacer()
                            Text(detail?.date ?? "")
                                .foregroundStyle(Color.white)
                                .font(.title3)
                                .frame(width: 125,alignment: .leading)
                            Spacer()
                        }
                        .padding(.bottom,10)
                        HStack {
                            Spacer()
                                .frame(width: 20)
                            Text("ReservationTime")
                                .font(.title3)
                                .foregroundStyle(Color.white)
                                .frame(width: 105,alignment: .leading)
                            Spacer()
                            Text("\(detail?.start_time ?? "")-\(detail?.end_time ?? "")")
                                .foregroundStyle(Color.white)
                                .font(.title3)
                                .frame(width: 125,alignment: .leading)
                            Spacer()
                        }
                        .padding(.bottom,10)
                        HStack {
                            Spacer()
                                .frame(width: 20)
                            Text("ReservationDuration")
                                .font(.callout)
                                .foregroundStyle(Color.white)
                                .frame(width: 105,alignment: .leading)
                            Spacer()
                            Text("\(calculateDuration(start: detail?.start_time ?? "", end: detail?.end_time ?? "") ?? "")")
                                .foregroundStyle(Color.white)
                                .font(.title3)
                                .frame(width: 125,alignment: .leading)
                            Spacer()
                        }
                        .padding(.bottom,10)
                    }
                }
                .padding(EdgeInsets(top: 0, leading: 12, bottom: 5, trailing: 12))
                .onTapGesture {
                    withAnimation {
                       
                       
                    }
                }
                
                Button(action: {
                    Task {
                        let cancelResult = await rModel.fetchCancelReservation(aReservationId: detail?.reservation_id ?? 0)
                        if cancelResult.isLogout {
                            // true -> Refresh Token 過期 -> 重新登入
                            let aRtoken = authManager.getRefreshToken() ?? ""
                            let aEmail = authManager.getUserName() ?? ""
                            _ = await TokenManager.shared.performLogout(rToken: aRtoken, aEmail: aEmail)
                            showAlertView = true
                            showAlertViewMsg = cancelResult.message
                            // 1.5秒後自動關閉
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                withAnimation {
                                    showAlertView = false
                                    session.logout()
                                }
                            }
                        }else{
                            if cancelResult.isSuccess == true {
                                showAlertView = true
                                showAlertViewMsg = cancelResult.cancelReservationData?.message ?? ""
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
                                showAlertViewMsg = cancelResult.message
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
                    Text("ReserveCancel")
                        .frame(maxWidth: .infinity)
                        .frame(height: 40)
                        .foregroundStyle(Color.white)
                    
                        .background(
                            Gradient(colors: [Color(red: 238/255, green: 103/255, blue: 103/255), Color(red: 228/255, green: 83/255, blue: 83/255)]),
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
        .toolbar(.hidden, for: .navigationBar) // 隱藏 NavigationBar
    }
    
    //計算時間
    fileprivate func calculateDuration(start: String, end: String) -> String? {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        
        guard let startDate = formatter.date(from: start),
              let endDate = formatter.date(from: end) else { return nil }
        
        var diff = endDate.timeIntervalSince(startDate)
        if diff < 0 { diff += 86400 } // 跨午夜處理
        
        let hours = Int(diff) / 3600
        let minutes = (Int(diff) % 3600) / 60
        
        return "\(hours) 小時 \(minutes) 分鐘"
    }
}

#Preview {
    ReservationDetailView(dismissAction: {})
}
