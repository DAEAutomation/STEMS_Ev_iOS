//
//  CreditMethodTypeView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/1/8.
//

import SwiftUI

struct CreditMethodTypeView: View {
    
    @Environment(\.dismiss) private var dismiss
    var dismissAction: () -> Void
    @State private var showAlertView: Bool = false
    @State private var showAlertViewMsg: String = ""
    @State var chargerName: String = ""
    @State private var selectDeviceCode: String = ""
    @State private var selectChargerID: Int = 0
    @State private var selectChargerName: String = ""
    @State private var goNextCreditPage = false
    @State private var goNextMobilePaymentPage = false
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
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
                    Text("Credit")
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
                
                HStack {
                    Spacer()
                        .frame(width: 20)
                    Text(chargerName)
                        .foregroundStyle(.white)
                        .font(.title3)
                        .bold()
                    Spacer()
                }
                .padding(.top,20)
                
                ScrollView {
                    Spacer()
                        .frame(height: 20)
                    
                    HStack {
                        Spacer()
                            .frame(width: 10)
                        Text("選擇儲值方式")
                            .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255))
                            .font(.body)
                        Spacer()
                    }
                    .padding(.bottom,20)
                    
                    HStack {
                        // 儲值機
                        ZStack {
                            RoundedRectangle(cornerRadius: 30)
                                .fill(grayColorHalfOpacity)
                                .frame(height: 95)
                            HStack {
                                Text("自動儲值機")
                                    .foregroundStyle(.white)
                                    .font(.title3)
                            }
                            
                        }
                        .padding(EdgeInsets(top: 0, leading: 12, bottom: 5, trailing: 5))
                        .onTapGesture {
                            
                        }
                        
                        // 行動支付
                        ZStack {
                            RoundedRectangle(cornerRadius: 30)
                                .fill(grayColorHalfOpacity)
                                .frame(height: 95)
                            HStack {
                                Text("行動支付")
                                    .foregroundStyle(.white)
                                    .font(.title3)
                            }
                            
                        }
                        .padding(EdgeInsets(top: 0, leading: 5, bottom: 5, trailing: 12))
                        .onTapGesture {
                            withAnimation {
                                goNextMobilePaymentPage = true
                            }
                        }
                    }
                    .padding(.bottom,30)
                    
                    HStack {
                        Spacer()
                            .frame(width: 10)
                        Text("儲值紀錄")
                            .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255))
                            .font(.body)
                        Spacer()
                    }
                    .padding(.bottom,20)
                    
                    HStack {
                        Spacer()
                            .frame(width: 10)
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
                            Text("自動儲值機")
                                .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255))
                                .font(.title3)
                            Spacer()
                                
                            Text("$1000")
                                .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255))
                                .font(.title3)
                            
                            Spacer()
                                .frame(width : 20)
                            Image("CaretRight")
                            Spacer()
                                .frame(width : 20)
                        }
                    }
                    .padding(EdgeInsets(top: 0, leading: 10, bottom: 5, trailing: 10))
                }
            }
            .onAppear {
                
            }
            .navigationDestination(isPresented: $goNextCreditPage) {
                CreditBindingView(goToCreditBindingPage: $goNextCreditPage, chargerName: selectChargerName, currentDeviceCode: selectDeviceCode , dismissAction: {
                    
                })
            }
            .navigationDestination(isPresented: $goNextMobilePaymentPage) {
                MobilePaymentView(chargerName: chargerName)
            }
        }
        .toolbar(.hidden, for: .navigationBar) // 隱藏 NavigationBar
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
}

#Preview {
    CreditMethodTypeView(dismissAction: {})
}
