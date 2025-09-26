//
//  BindingView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/8/8.
//

import SwiftUI

struct BindingView: View {

    @StateObject private var bModel = BindingViewModel()
    @State private var qrOrInput: Bool = true //true:QR false:Input
    @State private var isShowingBottomSheet = false
    @FocusState var isInputActive: Bool
    @Environment(\.dismiss) private var dismiss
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
            
            if qrOrInput {
                // 系統內建掃描器
                DataScannerRepresentable { value in
                    if let value = value {
                        bModel.deviceCode = value
                        bModel.fetchChargerInfo()
                        bModel.bindDevice(deviceCode: value)
                        if value != "" {
                            isShowingBottomSheet = true
                        }
                    }
                    
                }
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
                    
                    VStack {
                        Spacer()
                            .frame(height: 100)
            
                        Text("ScanChargerQRCode")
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
                            Text("ScanToBind")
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
                    
                    
                }else{
                    
                    // <-----輸入號碼頁面----->
                    Spacer()
                        .frame(height: 10)
                    ZStack {
                        Text("ChargerBinding")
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
                        .frame(height: 100)
                    
                    ZStack (alignment: .leading){
                        if bModel.deviceCode.isEmpty{
                            Text("EnterChargerNumber")
                                .font(.callout)
                                .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                .padding(.leading,20)
                        }
                        TextField("",text:$bModel.deviceCode)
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
                            Text("ScanToBind")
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
            .ignoresSafeArea(edges: .bottom)

            BottomSheet(isShowing: $isShowingBottomSheet, content: AnyView(ScannerSheetWithInputView(projectName: "台科電", deviceName: "B1-1111", oneBtnAction: { inputCode in
                bModel.bindDevice(pairingCode: inputCode)
            }, twoBtnAction: {
                isShowingBottomSheet = false
            })), onDismiss: {})
        }
        .toolbar(.hidden, for: .navigationBar) // 隱藏 NavigationBar
    }
}

#Preview {
    BindingView(dismissAction: {})
}
