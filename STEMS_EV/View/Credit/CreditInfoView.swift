//
//  CreditInfoView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/7/24.
//

import SwiftUI

struct CreditInfoView: View {

    @StateObject private var cModel = CreditInfoViewModel()
    @State private var qrOrInput: Bool = true //true:QR false:Input
    @State private var isShowingBottomSheet = false
    @FocusState var isInputActive: Bool
    @Environment(\.dismiss) private var dismiss
    var dismissAction: () -> Void
    @State private var isScanning = true   // 控制是否掃描中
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
            
            if qrOrInput {
                // 系統內建掃描器
                DataScannerRepresentable(onRecognize: { value in
                    if let value = value {
                        if value != "" {
                            isShowingBottomSheet = true
                        }
                    }
                    
                }, isScanning: $isScanning) 
                .ignoresSafeArea()
            }
            VStack {
                // <-----QR掃描頁面----->
                if qrOrInput {
                    
                    Spacer()
                        .frame(height: 10)
                    ZStack {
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
                            .foregroundStyle(Color.white)
                    
                        Spacer()
                    }
                    
                    VStack {
                        Spacer()
                            .frame(height: 50)
            
                        Text("ScanTopUpQRCode")
                            .foregroundStyle(.white)
                            .font(.callout)
                        Spacer()
                            .frame(height: 50)
                        HStack {
                            Spacer()
                                .frame(width: 50)
                            CornerOverlay(color: Color(red: 255/255, green: 255/255, blue: 255/255))
                            Spacer()
                                .frame(width: 50)
                        }
                    }
                    Spacer()
                    
                    //tab頁面切換
                    HStack (spacing: 0){
                        Button(action: {
                            withAnimation {
                                qrOrInput = true
                            }
                        }, label: {
                            Text("ScanTopUp")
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
                            Text("BindWithNumber")
                                .foregroundStyle(.white)
                                .font(.title3)
                                .bold()
                                .frame(maxWidth: .infinity, maxHeight: 100)
                        })
                        .background(Color(red: 62/255, green: 62/255, blue: 62/255))
                    }
                    
                }else {
                    // <-----輸入號碼頁面----->
                    Spacer()
                        .frame(height: 10)
                    ZStack {
                        Text("TopUpMachineTopUp")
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
                            .foregroundStyle(Color.white)
                    
                        Spacer()
                    }
                    Spacer()
                        .frame(height: 50)
                    VStack {
                        ZStack (alignment: .leading){
                            if cModel.deviceCode.isEmpty{
                                Text("EnterTopUpMachineNumber")
                                    .font(.callout)
                                    .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                    .padding(.leading,20)
                            }
                            TextField("",text:$cModel.deviceCode)
                                .focused($isInputActive)
                                .foregroundColor(.white)
                                .submitLabel(.done)
                                .padding(.leading,20)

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
                            cModel.credit()
                            isShowingBottomSheet = true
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
                        
                        Spacer()
                        //tab頁面切換
                        HStack (spacing: 0){
                            Button(action: {
                                withAnimation {
                                    qrOrInput = true
                                }
                            }, label: {
                                Text("ScanTopUp")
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
                                Text("BindWithNumber")
                                    .foregroundStyle(.black)
                                    .font(.title3)
                                    .bold()
                                    .frame(maxWidth: .infinity, maxHeight: 100)
                            })
                            .background(Color(red: 217/255, green: 217/255, blue: 217/255))
                        }
                    }
                }
            }
            .ignoresSafeArea(edges: .bottom)
            
            BottomSheet(isShowing: $isShowingBottomSheet, content: AnyView(ScannerSheetWithInputView(projectName: "台科電", deviceName: "B1-1111", oneBtnAction: { inputCode in
               
            }, twoBtnAction: {
                isShowingBottomSheet = false
            })), onDismiss: {})
        }
        .toolbar(.hidden, for: .navigationBar) // 隱藏 NavigationBar
    }
}

#Preview {
    CreditInfoView(dismissAction: {})
}
