//
//  WaitingListView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/1/22.
//

import SwiftUI

struct WaitingListView: View {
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
                        Text("10:03 開始候補")
                            .font(.title)
                            .foregroundStyle(Color.white)
                        Spacer()
                            .frame(height: 15)
                        Text("2小時20分鐘")
                            .font(.callout)
                            .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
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
                            Text("您前方的候補人數")
                                .font(.callout)
                                .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                            Spacer()
                        }
                        .padding(.top,5)
                        .padding(.leading,20)
                        HStack {
                            Text("5")
                                .font(.title3)
                                .foregroundStyle(Color.white)
                            Text("人")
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
                        
                    }
                }
                .padding(EdgeInsets(top: 0, leading: 12, bottom: 5, trailing: 12))
                .onTapGesture {
                    withAnimation {
                       
                       
                    }
                }
                
                HStack {
                    Text("候補規則")
                        .font(.callout)
                        .foregroundStyle(Color.white)
                    Spacer()
                }
                .padding(.leading,20)
                .padding(.bottom,3)
                
                HStack {
                    Text("·加入候補後，需先將充電槍插入車輛，方具備資格")
                        .font(.caption)
                        .foregroundStyle(Color.white)
                    Spacer()
                }
                .padding(.leading,20)
                .padding(.bottom,2)
                
                HStack {
                    Text("·輪到您時起算 1 分鐘內仍未完成插槍，系統將自動過號並讓位給下一位候補用戶")
                        .font(.caption)
                        .foregroundStyle(Color.white)
                    Spacer()
                }
                .padding(.leading,20)
                .padding(.bottom,2)
                
                HStack {
                    Text("·候補期間可隨時取消")
                        .font(.caption)
                        .foregroundStyle(Color.white)
                    Spacer()
                }
                .padding(.leading,20)
                
                Button(action: {
                    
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
                
                Button(action: {
                    
                }, label: {
                    Text("取消候補")
                        .frame(maxWidth: 100, maxHeight: 40)
                        .foregroundStyle(Color(red: 245/255, green: 84/255, blue: 84/255))
                        .underline()
                        
                })
                Spacer()
            }
        }
    }
}

#Preview {
    WaitingListView()
}
