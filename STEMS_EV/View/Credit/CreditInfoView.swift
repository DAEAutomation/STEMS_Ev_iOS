//
//  CreditInfoView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/7/24.
//

import SwiftUI

struct CreditInfoView: View {
    @Binding var showSelfPage: Bool
    @State private var text: String = ""
    @State private var qrOrInput: Bool = true //true:QR false:Input
    @FocusState var isInputActive: Bool
    var dismissAction: () -> Void
    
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
                    Text("TopUpMachineTopUp")
                        .foregroundStyle(.white)
                        .font(.title3)
                        .bold()
                    HStack {
                        Button(action: {
                            withAnimation {
                                showSelfPage = false
                            }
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
                        .frame(width: 30)
                    Text("Balance")
                        .font(.title)
                        .bold()
                        .foregroundStyle(.white)
                    Text("$1000")
                        .font(.title)
                        .bold()
                        .foregroundStyle(.white)
                    Spacer()
                }
                HStack {
                    Spacer()
                        .frame(width: 30)
                    Text("B1-1311")
                        .font(.title3)
                        .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                
                    Spacer()
                }
                Spacer()
                    .frame(height: 20)
                
                if qrOrInput {
                    VStack {
                        
                        Spacer()
                            .frame(height: 50)
                        Text("ScanTopUpQRCode")
                            .foregroundStyle(.white)
                            .font(.callout)
                        Spacer()
                            .frame(height: 50)
                        Image("QRcode")
                    }
                    
                }else {
                    Spacer()
                        .frame(height: 30)
                    VStack {
                        ZStack (alignment: .leading){
                            if text.isEmpty{
                                Text("EnterTopUpMachineNumber")
                                    .font(.callout)
                                    .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                    .padding(.leading,20)
                            }
                            TextField("",text:$text)
                                .focused($isInputActive)
                                .foregroundColor(.white)
                                .padding(.leading,20)
                                .toolbar {
                                    ToolbarItemGroup(placement: .keyboard) {
                                        Spacer()
                                        Button("Done") {
                                            isInputActive = false
                                        }
                                    }
                                }
                        }
                        Spacer()
                            .frame(height: 10)
                        Rectangle()
                            .frame(height: 1)
                            .foregroundColor(.white)
                            .padding(.leading, 16)
                            .padding(.trailing, 16)
                        Spacer()
                            .frame(height: 60)
                        
                        Button(action: {
                            
                        }, label: {
                            Text("BindConnection")
                                .frame(maxWidth: .infinity, maxHeight: 40)
                                .foregroundStyle(Color.white)
                                .background(
                                    Gradient(colors: [Color(red: 96/255, green: 188/255, blue: 229/255), Color(red: 114/255, green: 83/255, blue: 199/255)]),
                                    in: RoundedRectangle(
                                        cornerRadius: 7,
                                        style: .continuous
                                    )
                                )
                                .padding(.leading,30)
                                .padding(.trailing,30)
                        })
                    }
                }
                
                
                Spacer()
                
            }
            
            if qrOrInput {
                VStack {
                    Spacer()
                    HStack (spacing: 0){
                        Button(action: {
                            withAnimation {
                                qrOrInput = true
                            }
                        }, label: {
                            Text("QR Code")
                                .foregroundStyle(.black)
                                .font(.title3)
                                .bold()
                                .frame(maxWidth: .infinity, maxHeight: 100)
                                
                        })
                        .background(Color(red: 217/255, green: 217/255, blue: 217/255))
                        
                        Button(action: {
                            withAnimation {
                                qrOrInput = false
                            }
                        }, label: {
                            Text("EnterNumber")
                                .foregroundStyle(.white)
                                .font(.title3)
                                .bold()
                                .frame(maxWidth: .infinity, maxHeight: 100)
                        })
                        .background(Color(red: 62/255, green: 62/255, blue: 62/255))
                    }
                }
                .ignoresSafeArea(edges: .bottom)
                
                
            }else {
                VStack {
                    Spacer()
                    HStack (spacing: 0){
                        Button(action: {
                            withAnimation {
                                qrOrInput = true
                            }
                        }, label: {
                            Text("QR Code")
                                .foregroundStyle(.white)
                                .font(.title3)
                                .bold()
                                .frame(maxWidth: .infinity, maxHeight: 100)
                                
                        })
                        .background(Color(red: 62/255, green: 62/255, blue: 62/255))
                        
                        
                        Button(action: {
                            withAnimation {
                                qrOrInput = false
                            }
                        }, label: {
                            Text("EnterNumber")
                                .foregroundStyle(.black)
                                .font(.title3)
                                .bold()
                                .frame(maxWidth: .infinity, maxHeight: 100)
                        })
                        .background(Color(red: 217/255, green: 217/255, blue: 217/255))
                    }
                }
                .ignoresSafeArea(edges: .bottom)
            }
        }
        .toolbar(.hidden, for: .tabBar)
    }
}

#Preview {
    CreditInfoView(showSelfPage: .constant(false), dismissAction: {})
}
