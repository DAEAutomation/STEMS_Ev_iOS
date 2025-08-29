//
//  ChangeMailView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/8/6.
//

import SwiftUI

struct ChangeMailView: View {
    @Binding var showSelfPage: Bool
    @State private var text: String = ""
    @FocusState var isInputActive: Bool
    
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
                    Text("ChangeEmail")
                        .foregroundStyle(.white)
                        .font(.title3)
                        .bold()
                    HStack {
                        Button(action: {
                            withAnimation {
                                showSelfPage = false
                            }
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
                    if text.isEmpty{
                        Text("Email")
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
                    .frame(height: 50)
                Button(action: {
                    
                }, label: {
                    Text("ConfirmChanges")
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
                    .frame(height: 30)
                Button(action: {
                    withAnimation {
                        showSelfPage = false
                    }
                }, label: {
                    Text("Cancel")
                        .frame(maxWidth: .infinity)
                        .foregroundStyle(Color.white)
                        .underline()
                        
                })
                Spacer()
                
            }
        }
    }
}

#Preview {
    ChangeMailView(showSelfPage: .constant(true))
}
