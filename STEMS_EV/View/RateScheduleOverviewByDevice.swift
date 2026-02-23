//
//  RateScheduleOverviewByDevice.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/2/11.
//

import SwiftUI

struct RateScheduleOverviewByDevice: View {
    
    @Environment(\.dismiss) private var dismiss
    var dismissAction: () -> Void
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
                    Text("B1-1111")
                        .foregroundStyle(.white)
                        .font(.title2)
                        .bold()
                    Image("CaretDown")
                    Spacer()
                }
                .onTapGesture {
                    
                }

                Spacer()
                    .frame(height: 30)
                
                HStack {
                    Spacer()
                        .frame(width:20)
                    Rectangle()
                        .fill(Color(red: 192/255, green: 50/255, blue: 50/255))
                        .frame(width: 10, height: 10)
                        .cornerRadius(2)
                    Text("尖峰$6.0")
                        .font(.callout)
                        .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255).opacity(1))
                    Spacer()
                        .frame(width:20)
                    
                    Rectangle()
                        .fill(Color(red: 254/255, green: 211/255, blue: 95/255))
                        .frame(width: 10, height: 10)
                        .cornerRadius(2)
                    Text("半尖峰$5.5")
                        .font(.callout)
                        .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255).opacity(1))
                    Spacer()
                        .frame(width:20)
                    
                    Rectangle()
                        .fill(Color(red: 62/255, green: 162/255, blue: 192/255))
                        .frame(width: 10, height: 10)
                        .cornerRadius(2)
                    Text("離峰$4.1")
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
                    ForEach(0..<25 , id: \.self) { index in
                        HStack {
                            
                            Spacer()
                                .frame(width: 40)
                            Text("\(index)")
                                .foregroundStyle(Color.white)
                                .font(.body)
                                .frame(width: 60)
                                
                            Spacer()
                                
                            Rectangle()
                                .fill(Color(red: 62/255, green: 162/255, blue: 192/255))
                                .frame(width: 10, height: 10)
                                .cornerRadius(2)
                                .frame(width: 60)
                            Spacer()
                            Rectangle()
                                .fill(Color(red: 62/255, green: 162/255, blue: 192/255))
                                .frame(width: 10, height: 10)
                                .cornerRadius(2)
                                .frame(width: 60)
                            Spacer()
                            Rectangle()
                                .fill(Color(red: 62/255, green: 162/255, blue: 192/255))
                                .frame(width: 10, height: 10)
                                .cornerRadius(2)
                                .frame(width: 60)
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
                Spacer()
                    .frame(height: 20)
                
                
                Spacer()
            }
        }
        .toolbar(.hidden, for: .navigationBar) // 隱藏 NavigationBar
    }
}

#Preview {
    RateScheduleOverviewByDevice(dismissAction: {})
}
