//
//  ReservationHistoryDetailView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/3/19.
//

import SwiftUI

struct ReservationHistoryDetailView: View {
    
    @State var detail: ReservationsData?
    @Environment(\.dismiss) private var dismiss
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
                    Text("ReservationRecord")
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
                        .frame(width: 20)
                    Text(detail?.space_name ?? "")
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
                        Text(detail?.date ?? "")
                            .foregroundStyle(Color.white)
                        Spacer()
                            .frame(height: 15)
                        Text("\(detail?.start_time ?? "") - \(detail?.end_time ?? "")")
                            .font(.title)
                            .foregroundStyle(Color.white)
                        Spacer()
                            .frame(height: 15)
                        Text("共\(calculateDuration(start: detail?.start_time ?? "", end: detail?.end_time ?? "") ?? "")")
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
                            Text("RateSchedule")
                                .font(.callout)
                                .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                            Spacer()
                        }
                        .padding(.top,5)
                        .padding(.leading,20)
                        HStack {
                            Text(detail?.rate_period_name ?? "")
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
                            Text("Status")
                                .font(.callout)
                                .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                            Spacer()
                        }
                        .padding(.top,5)
                        .padding(.leading,20)
                        HStack {
                            switch detail?.status ?? 0 {
                            case 2:
                                Image("XCircle")
                            case 3:
                                Image("MinusCircle")
                            case 4:
                                Image("CheckCircle")
                            default:
                                Image("CheckCircle")
                            }
                            Spacer()
                                .frame(width : 10)
                            Text(detail?.status_name ?? "")
                                .foregroundStyle(detail?.status == 2 ? Color(red: 245/255, green: 84/255, blue: 84/255) : Color(red: 196/255, green: 196/255, blue: 196/255))
                                .font(.title3)
                            Spacer()
                        }
                        .padding(.top,5)
                        .padding(.leading,20)
                    }
                }
                .padding(EdgeInsets(top: 0, leading: 12, bottom: 5, trailing: 12))
                .onTapGesture {
                    withAnimation {
                       
                       
                    }
                }
               
                Spacer()
            }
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
    ReservationHistoryDetailView(dismissAction: {})
}
