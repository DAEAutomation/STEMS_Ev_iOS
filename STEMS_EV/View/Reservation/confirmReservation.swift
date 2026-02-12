//
//  ConfirmReservation.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/1/21.
//

import SwiftUI

struct ConfirmReservation: View {
    @State private var isDetailBottomSheet = false
    @Environment(\.dismiss) private var dismiss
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
                            Text("2025-12-13")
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
                            Text("充電位置")
                                .font(.callout)
                                .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                            Spacer()
                        }
                        .padding(.top,5)
                        .padding(.leading,20)
                        HStack {
                            Text("2025-12-13")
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
                    Text("·開始前 60 分鐘內可免費取消")
                        .font(.caption)
                        .foregroundStyle(Color.white)
                    Spacer()
                }
                .padding(.leading,20)
                .padding(.bottom,2)
                
                HStack {
                    Text("·請在預約開始後 15 分鐘內開始充電，否則預約將自動失效")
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
                    path.removeAll()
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
            
            BottomSheet(isShowing: $isDetailBottomSheet, content: AnyView(RateScheduleBottomSheet(peakAmount: "0", midPeakAmount: "200", offPeakAmount: "0", oneBtnAction: {
                isDetailBottomSheet = false
            })), onDismiss: {
                isDetailBottomSheet = false
            })
        }
        .toolbar(.hidden, for: .navigationBar) // 隱藏 NavigationBar
    }
}

#Preview {
    ConfirmReservation(path: .constant([]))
}
