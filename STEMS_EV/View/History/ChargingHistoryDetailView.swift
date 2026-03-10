//
//  ChargingHistoryDetailView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/3/4.
//

import SwiftUI

struct ChargingHistoryDetailView: View {
    
    @State private var isDetailBottomSheet = false
    @State var content: SessionsData?
    @Environment(\.dismiss) private var dismiss
    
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
                    Text("充電紀錄")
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
                    Text(content?.channel_name ?? "")
                        .foregroundStyle(.white)
                        .font(.title2)
                        .bold()
                    Spacer()
                }
                .onTapGesture {
                    
                    
                }
                Spacer()
                    .frame(height: 30)
                
                ZStack {
                    RoundedRectangle(cornerRadius: 30)
                        .fill(grayColorHalfOpacity)
                        .frame(height: 150)
                    VStack {
                        Text("ChargingCompleted")
                            .foregroundStyle(Color.white)
                        Spacer()
                            .frame(height: 15)
                        Text("\(processkWh(valueString: content?.total_kwh ?? ""))kWh")
                            .font(.title)
                            .foregroundStyle(Color.white)
                        Spacer()
                            .frame(height: 15)
                        Text("\("AveragePower".localized())\(content?.avg_power_kw ?? "")kW")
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
                        .frame(height: 280)
                        .overlay(alignment: .topLeading) {
                            VStack {
                                HStack {
                                    Text("充電時間")
                                        .font(.callout)
                                        .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                                    Spacer()
                                }
                                .padding(.top,25)
                                .padding(.leading,20)
                                HStack {
                                    Text("\(formatISODate(content?.start_time ?? "")) - \(formatISODate(content?.end_time ?? ""))")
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
                                    Text("充電時長")
                                        .font(.callout)
                                        .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                                    Spacer()
                                }
                                .padding(.top,5)
                                .padding(.leading,20)
                                HStack {
                                    Text(computeDate(startDate: content?.start_time ?? "", endDate: content?.end_time ?? ""))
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
                                    Text("本次扣款金額")
                                        .font(.callout)
                                        .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                                    Spacer()
                                }
                                .padding(.top,5)
                                .padding(.leading,20)
                                HStack {
                                    Text("$\(processAmount(valueString: content?.charging_fee ?? ""))")
                                        .font(.title3)
                                        .foregroundStyle(Color.white)
                                    Spacer()
                                }
                                .padding(.top,5)
                                .padding(.leading,20)
                            
                            }
                        }
                        .overlay(alignment: .bottomTrailing) {
                            HStack {
                                Spacer()
                                Text("詳情")
                                    .font(.callout)
                                    .foregroundStyle(Color.white)
                                    .underline()
                                Image("CaretRight")
                            }
                            .padding(.trailing,30)
                            .padding(.bottom, 20)  // 距離底部的間距
                            .onTapGesture {
                                isDetailBottomSheet = true
                            }
                        }
                    
                }
                .padding(EdgeInsets(top: 0, leading: 12, bottom: 5, trailing: 12))
                
               
                Spacer()
            }
            
            BottomSheet(isShowing: $isDetailBottomSheet, content: AnyView(DeductionDetailsBottomSheet(averageAmount: content?.avg_rate ?? "", additionalAmount: processAmount(valueString: content?.extra_fee ?? ""), oneBtnAction: {
                isDetailBottomSheet = false
            })), onDismiss: {
                isDetailBottomSheet = false
            })
        }
        .toolbar(.hidden, for: .navigationBar) // 隱藏 NavigationBar
    }
    
    //處理金額顯示 (四捨五入，但小於1時無需四捨五入直接小數點兩位顯示即可)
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
    
    //處理度數顯示 小數點一位，無條件捨去
    fileprivate func processkWh(valueString:String) -> String {
        guard let value = Double(valueString) else {
            return "0"
        }
        let result = floor(value * 10) / 10
        
        return String(result)
    }
    
    //處理日期顯示
    fileprivate func formatISODate(_ isoString: String) -> String {
        let isoFormatter = ISO8601DateFormatter()
        isoFormatter.formatOptions = [.withInternetDateTime]
        
        guard let date = isoFormatter.date(from: isoString) else {
            return ""
        }
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "MM/dd HH:mm:ss"
        dateFormatter.timeZone = .current
        
        return dateFormatter.string(from: date)
    }
    
    fileprivate func computeDate(startDate: String, endDate: String) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]

        guard let startTime = formatter.date(from: startDate) else {
            return ""
        }
        guard let endTime = formatter.date(from: endDate) else {
            return ""
        }
        let components = Calendar.current.dateComponents([.hour, .minute], from: startTime, to: endTime)
        let hours = components.hour ?? 0
        let minutes = components.minute ?? 0

        let result = "\(hours)小時\(minutes)分鐘"
        return result
    }
}

#Preview {
    ChargingHistoryDetailView()
}
