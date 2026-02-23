//
//  ReservationSelectTimeView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/1/21.
//

import SwiftUI

struct ReservationSelectTimeView: View {
    @State private var goNextRateScheduleOverviewPage = false
    @Binding var path: [reservationPage]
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
                    Text("XXXX")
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
                    .frame(height: 20)
                HStack {
                    Text("請選擇預約時段")
                        .font(.body)
                        .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255).opacity(1))
                    Spacer()
                }
                .padding(.leading,20)
                .padding(.top,30)
                .padding(.bottom,15)
                
                HStack {
                    Spacer()
                        .frame(width:20)
                    Rectangle()
                        .fill(Color(red: 192/255, green: 50/255, blue: 50/255))
                        .frame(width: 10, height: 10)
                        .cornerRadius(2)
                    Text("額滿")
                        .font(.callout)
                        .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255).opacity(1))
                    
                    Rectangle()
                        .fill(Color(red: 44/255, green: 44/255, blue: 44/255))
                        .frame(width: 10, height: 10)
                        .cornerRadius(2)
                    Text("不可選")
                        .font(.callout)
                        .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255).opacity(1))
                    
                    Rectangle()
                        .fill(LinearGradient(
                            gradient: Gradient(colors: [
                                Color(red:  123/255, green: 88/255, blue: 219/255),
                                Color(red: 123/255, green: 53/255, blue: 127/255)
                            ]),
                            startPoint: .top,
                            endPoint: .bottom
                        ))
                        .frame(width: 10, height: 10)
                        .cornerRadius(2)
                    Text("已選")
                        .font(.callout)
                        .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255).opacity(1))
                    Spacer()
                    Text("費率時段")
                        .font(.callout)
                        .foregroundStyle(Color.white)
                        .underline()
                        .onTapGesture {
                            goNextRateScheduleOverviewPage = true
                        }
                    Spacer()
                        .frame(width:20)
                }
                
                Spacer()
                    .frame(height: 20)
                
                LazyVGrid(columns: columns, spacing: 5) {
                    
                    ForEach(0..<6, id: \.self) { index in
                        ZStack {
                            RoundedRectangle(cornerRadius: 13)
                                .fill(Color(red: 44/255, green: 44/255, blue: 44/255).opacity(0.5))
                                .frame(height: 40)
                            VStack {
                                Text("Credit")
                                    .foregroundColor(.white)
                                    .bold()
                            }
                            
                        }
                        .onTapGesture {
                            withAnimation {
                                
                            }
                        }
                    }
                    
                }
                
                Spacer()
                    .frame(height: 20)
                
                HStack {
                    Text("選擇時長")
                        .font(.body)
                        .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255).opacity(1))
                    Spacer()
                    
                     Text("1小時30分鐘")
                        .font(.title2)
                }
                .padding(.leading,20)
                .padding(.trailing,20)
                .padding(.top,30)
                .padding(.bottom,5)
                
                HStack {
                    Spacer()
                    Text("*時長需介於 1 到 4 小時之間")
                        .font(.caption)
                        .foregroundStyle(Color(red: 245/255, green: 84/255, blue: 84/255))
                    
                }
                .padding(.trailing,20)
                
                
                
                Button(action: {
                    path.append(.confirm)
                }, label: {
                    Text("NextStep")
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
                .padding(.top,35)
                Spacer()
            }
            .navigationDestination(isPresented: $goNextRateScheduleOverviewPage) {
                RateScheduleOverview()
            }
        }
        .toolbar(.hidden, for: .navigationBar) // 隱藏 NavigationBar
    }
}

#Preview {
    ReservationSelectTimeView(path: .constant([]))
}
