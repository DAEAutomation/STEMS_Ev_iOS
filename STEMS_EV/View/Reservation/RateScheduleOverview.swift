//
//  RateScheduleOverview.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/1/21.
//

import SwiftUI

struct RateScheduleOverview: View {
    @State var deviceCode: String = ""
    @StateObject private var rModel = RateViewModel()
    @State private var rateData: RateData? = RateData()
    @State private var showAlertView: Bool = false
    @State private var showAlertViewMsg: String = ""

    @EnvironmentObject var session: SessionManager
    private let authManager = AuthenticationManager.shared

    @Environment(\.dismiss) private var dismiss
    
    // 設定兩欄的 GridItem 配置
    let columns = [
        GridItem(.flexible(), spacing: 5),
        GridItem(.flexible(), spacing: 5),
        GridItem(.flexible(), spacing: 5),
        GridItem(.flexible())
    ]
    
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
                    Text("費率時段總覽")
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
                
                if rateData?.rate_type == "tou" {
                    touRateView(aRateData: rateData ?? RateData())
                }else{
                    flatRateView(aRateData: rateData ?? RateData())
                }
                
                Spacer()
                    .frame(height: 20)
                
                
                Spacer()
            }
            .onAppear {
                Task {
                    let rateResult = await rModel.fetchRateInfo(aDeviceCode: deviceCode)
                    if rateResult.isLogout {
                        // true -> Refresh Token 過期 -> 重新登入
                        let aRtoken = authManager.getRefreshToken() ?? ""
                        let aEmail = authManager.getUserName() ?? ""
                        _ = await TokenManager.shared.performLogout(rToken: aRtoken, aEmail: aEmail)
                        showAlertView = true
                        showAlertViewMsg = rateResult.message
                        // 1.5秒後自動關閉
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            withAnimation {
                                showAlertView = false
                                    session.logout()
                            }
                        }
                    }else{
                        if rateResult.isSuccess {
                            rateData = rateResult.rateData
                            
                        }else{
                            showAlertView = true
                            showAlertViewMsg = rateResult.message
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
        .toolbar(.hidden, for: .navigationBar) // 隱藏 NavigationBar
    }
    
    //MARK: - Subviews
    
    //時間電價
    fileprivate func touRateView(aRateData: RateData) -> some View  {
        let rateCount: Int = aRateData.schedule?.weekday?.count ?? 0
        return VStack {
            HStack {
                Spacer()
                    .frame(width:20)
                Rectangle()
                    .fill(Color(red: 192/255, green: 50/255, blue: 50/255))
                    .frame(width: 10, height: 10)
                    .cornerRadius(2)
                Text("\("PeakPeriod".localized())$\(aRateData.display_rates?.peak_rate?.removingTrailingZeros ?? "")")
                    .font(.callout)
                    .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255).opacity(1))
                Spacer()
                    .frame(width:20)
                
                Rectangle()
                    .fill(Color(red: 254/255, green: 211/255, blue: 95/255))
                    .frame(width: 10, height: 10)
                    .cornerRadius(2)
                Text("\("SemiPeakPeriod".localized())$\(aRateData.display_rates?.half_peak_rate?.removingTrailingZeros ?? "")")
                    .font(.callout)
                    .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255).opacity(1))
                Spacer()
                    .frame(width:20)
                
                Rectangle()
                    .fill(Color(red: 62/255, green: 162/255, blue: 192/255))
                    .frame(width: 10, height: 10)
                    .cornerRadius(2)
                Text("\("OffPeakPeriod".localized())$\(aRateData.display_rates?.off_peak_rate?.removingTrailingZeros ?? "")")
                    .font(.callout)
                    .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255).opacity(1))
                Spacer()
                
            }
            
            Spacer()
                .frame(height: 30)
            
            HStack {
                Spacer()
                    .frame(width: 40)
                Text("時")
                    .foregroundStyle(Color.white)
                    .frame(width: 60)
                    .font(.body)
                Spacer()
                Text("平日")
                    .foregroundStyle(Color.white)
                    .font(.body)
                    .frame(width: 60)
                Spacer()
                Text("週六")
                    .foregroundStyle(Color.white)
                    .font(.body)
                    .frame(width: 60)
                Spacer()
                Text("週日")
                    .foregroundStyle(Color.white)
                    .font(.body)
                    .frame(width: 60)
                Spacer()
                    .frame(width: 40)
            }
            ScrollView {
                ForEach(Array(0..<rateCount), id: \.self) { index in
                    HStack {
                        
                        Spacer()
                            .frame(width: 40)
                        Text(String(format: "%02d", index))
                            .foregroundStyle(Color.white)
                            .font(.body)
                            .frame(width: 60)
                            
                        Spacer()
                        // 平日
                        Group {
                            switch aRateData.schedule?.weekday?[index] {
                            case 0:
                                Rectangle()
                                    .fill(Color(red: 62/255, green: 162/255, blue: 192/255))
                                    .frame(width: 10, height: 10)
                                    .cornerRadius(2)
                                    .frame(width: 60)
                                
                            case 1:
                                Rectangle()
                                    .fill(Color(red: 254/255, green: 211/255, blue: 95/255))
                                    .frame(width: 10, height: 10)
                                    .cornerRadius(2)
                                    .frame(width: 60)
                                
                            case 2:
                                Rectangle()
                                    .fill(Color(red: 192/255, green: 50/255, blue: 50/255))
                                    .frame(width: 10, height: 10)
                                    .cornerRadius(2)
                                    .frame(width: 60)
                                
                            default:
                                EmptyView()
                            }
                        }

                        Spacer()
                        
                        //週六
                        Group {
                            switch aRateData.schedule?.saturday?[index] {
                            case 0:
                                Rectangle()
                                    .fill(Color(red: 62/255, green: 162/255, blue: 192/255))
                                    .frame(width: 10, height: 10)
                                    .cornerRadius(2)
                                    .frame(width: 60)
                                
                            case 1:
                                Rectangle()
                                    .fill(Color(red: 254/255, green: 211/255, blue: 95/255))
                                    .frame(width: 10, height: 10)
                                    .cornerRadius(2)
                                    .frame(width: 60)
                                
                            case 2:
                                Rectangle()
                                    .fill(Color(red: 192/255, green: 50/255, blue: 50/255))
                                    .frame(width: 10, height: 10)
                                    .cornerRadius(2)
                                    .frame(width: 60)
                                
                            default:
                                EmptyView()
                            }
                        }
                        Spacer()
                        
                        //週日
                        Group {
                            switch aRateData.schedule?.sunday?[index] {
                            case 0:
                                Rectangle()
                                    .fill(Color(red: 62/255, green: 162/255, blue: 192/255))
                                    .frame(width: 10, height: 10)
                                    .cornerRadius(2)
                                    .frame(width: 60)
                                
                            case 1:
                                Rectangle()
                                    .fill(Color(red: 254/255, green: 211/255, blue: 95/255))
                                    .frame(width: 10, height: 10)
                                    .cornerRadius(2)
                                    .frame(width: 60)
                                
                            case 2:
                                Rectangle()
                                    .fill(Color(red: 192/255, green: 50/255, blue: 50/255))
                                    .frame(width: 10, height: 10)
                                    .cornerRadius(2)
                                    .frame(width: 60)
                                
                            default:
                                EmptyView()
                            }
                        }
                        Spacer()
                            .frame(width: 40)
                           
                    }
                    Rectangle()
                        .frame(height: 1)
                        .foregroundColor(Color(red: 65/255, green: 65/255, blue: 65/255))
                        .padding(.leading, 16)
                        .padding(.trailing, 16)
                }
            }
        }
    }
    
    //單一費率
    fileprivate func flatRateView(aRateData: RateData) -> some View  {
        VStack {
            ZStack {
                RoundedRectangle(cornerRadius: 30)
                    .fill(grayColorHalfOpacity)
                    .frame(height: 150)
                VStack {
                    Text("FlatRate")
                        .foregroundStyle(Color.white)
                    Spacer()
                        .frame(height: 15)
                    Text("$\(aRateData.flat_rate?.current_rate?.removingTrailingZeros ?? "")")
                        .font(.title)
                        .foregroundStyle(Color.white)
                }
            }
            .padding(EdgeInsets(top: 0, leading: 12, bottom: 15, trailing: 12))
        }
    }
}

#Preview {
    RateScheduleOverview()
}
