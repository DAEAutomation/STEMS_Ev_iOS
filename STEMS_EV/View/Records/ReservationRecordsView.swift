//
//  ReservationRecordsView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/2/5.
//

import SwiftUI

struct ReservationRecordsView: View {
    @State private var isReservationRuleBottomSheet = false
    @State private var goNextReservationRecordsPage = false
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
                
                ZStack {
                    RoundedRectangle(cornerRadius: 30)
                        .fill(grayColorHalfOpacity)
                        .frame(height: 120)
                        .overlay(alignment: .topLeading) {
                            VStack (alignment: .leading){
                                HStack {
                                    Text("本次扣款金額")
                                        .font(.callout)
                                        .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                                    Spacer()
                                }
                                .padding(.top,25)
                                .padding(.leading,30)
                                HStack (alignment: .lastTextBaseline){
                                    Text("1")
                                        .font(.largeTitle)
                                        .foregroundStyle(Color(red: 245/255, green: 84/255, blue: 84/255))
                                    Text("/5次")
                                        .font(.title3)
                                        .foregroundStyle(Color.white)
                                    Spacer()
                                }
                                .padding(.top,5)
                                .padding(.leading,30)
                            }
                        }
                        .overlay(alignment: .bottomTrailing) {
                            // 右下角的「預約規範」按鈕
                            HStack {
                                Text("預約規範")
                                    .font(.callout)
                                    .foregroundStyle(Color.white)
                                    .underline()
                                Image("CaretRight")
                            }
                            .padding(.trailing, 30)
                            .padding(.bottom, 10)  // 距離底部的間距
                            .onTapGesture {
                                isReservationRuleBottomSheet = true
                            }
                        }
                }
                .padding(EdgeInsets(top: 0, leading: 12, bottom: 40, trailing: 12))
                
                ScrollView {
                    ForEach (0..<15, id: \.self) { index in
                        HStack {
                            Spacer()
                                .frame(width: 20)
                            Text("2024-02-16 14:24:41")
                                .foregroundStyle(.white)
                                .font(.callout)
                            Spacer()
                        }
                        ZStack {
                            RoundedRectangle(cornerRadius: 6)
                                .fill(grayColorHalfOpacity)
                                .frame(height: 80)
                            HStack {
                                Spacer()
                                    .frame(width: 30)
                                Image("CheckCircle")
                                Spacer()
                                    .frame(width : 10)
                                Text("自動儲值機")
                                    .foregroundStyle(Color.white)
                                    .font(.title3)
                                Spacer()
                                
                                Text("1h20m")
                                    .foregroundStyle(Color.white)
                                    .font(.title3)
                                
                                Spacer()
                                    .frame(width : 20)
                                Image("CaretRight")
                                Spacer()
                                    .frame(width : 20)
                            }
                        }
                        .onTapGesture {
                            goNextReservationRecordsPage = true
                        }
                        .padding(EdgeInsets(top: 0, leading: 20, bottom: 5, trailing: 20))
                    }
                }
                Spacer()
            }
            .navigationDestination(isPresented: $goNextReservationRecordsPage) {
                ReservationRecordsDetailView(dismissAction: {})
            }
            BottomSheet(isShowing: $isReservationRuleBottomSheet, content: AnyView(ReservationPolicyBottomSheet(oneBtnAction: {
                isReservationRuleBottomSheet = false
            })), onDismiss: {
                isReservationRuleBottomSheet = false
            })
        }
        .toolbar(.hidden, for: .navigationBar) // 隱藏 NavigationBar
    }
}

#Preview {
    ReservationRecordsView(dismissAction: {})
}
