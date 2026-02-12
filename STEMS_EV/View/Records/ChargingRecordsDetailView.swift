//
//  ChargingRecordsDetailView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/2/5.
//

import SwiftUI

struct ChargingRecordsDetailView: View {
    
    @State private var isDetailBottomSheet = false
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
                    Text("B1-1111")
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
                        Text("2025-12-13")
                            .foregroundStyle(Color.white)
                        Spacer()
                            .frame(height: 15)
                        Text("12:30 - 14:00")
                            .font(.title)
                            .foregroundStyle(Color.white)
                        Spacer()
                            .frame(height: 15)
                        Text("共2小時20分鐘")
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
                                    Text("12/13 23:30 - 02/17 02:00")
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
                                    Text("3小時30分鐘")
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
                                    Text("$278")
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
            
            BottomSheet(isShowing: $isDetailBottomSheet, content: AnyView(DeductionDetailsBottomSheet(averageAmount: "4.0", additionalAmount: "10", oneBtnAction: {
                isDetailBottomSheet = false
            })), onDismiss: {
                isDetailBottomSheet = false
            })
        }
        .toolbar(.hidden, for: .navigationBar) // 隱藏 NavigationBar
    }
}

#Preview {
    ChargingRecordsDetailView()
}
