//
//  TextFieldBottomSheet.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/8/6.
//

import SwiftUI

struct oneTextFieldBottomSheetContentView: View {
    
    @State private var text: String = ""
    @ObservedObject private var keyboard = KeyboardObserver()
    
    var titleContent: String
    var oneBtnText: String
    var twoBtnText: String
    var placeholder: String
    var isPassword: Bool
    var oneBtnColor: Color
    var oneBtnAction: ((_ input: String) -> ())
    var twoBtnAction: (() -> ())
    
    var body: some View {
        VStack {
            HStack {
                Text(titleContent)
                    .foregroundStyle(.white)
                    .font(.title3)
                Spacer()
            }
            .padding(.top,30)
            .padding(.leading,30)
            Spacer()
                .frame(height: 24)
            Rectangle()
                .frame(height: 1)
                .foregroundColor(.black)
                .padding(.leading, 16)
                .padding(.trailing, 16)
            Spacer()
                .frame(height: 30)
            
            //判斷是否是用於輸入密碼 TextField
            if isPassword {
                HStack {
                    Spacer()
                        .frame(width: 20)
                    
                    SecureField("", text: $text, prompt: Text(placeholder).foregroundColor(Color(red: 170/255, green: 170/255, blue: 170/255)))
                        .padding()
                        .submitLabel(.done)
                        .foregroundStyle(Color.white)
                    // 四角圓弧 背景色
                        .background(
                            RoundedRectangle(cornerRadius: 7)
                                .fill(Color(red: 81/255, green: 81/255, blue: 81/255))
                        )
                    // 四角圓弧 邊框
                        .overlay(
                            RoundedRectangle(cornerRadius: 7)
                                .stroke(Color.white, lineWidth: 2)
                        )
                       
                    
                    Spacer()
                        .frame(width: 20)
                }
            }else{
                HStack {
                    Spacer()
                        .frame(width: 20)
                    
                    TextField("", text: $text, prompt: Text(placeholder).foregroundColor(Color(red: 170/255, green: 170/255, blue: 170/255)))
                        .padding()
                        .submitLabel(.done)
                        .foregroundStyle(Color.white)
                    // 四角圓弧 背景色
                        .background(
                            RoundedRectangle(cornerRadius: 7)
                                .fill(Color(red: 81/255, green: 81/255, blue: 81/255))
                        )
                    // 四角圓弧 邊框
                        .overlay(
                            RoundedRectangle(cornerRadius: 7)
                                .stroke(Color.white, lineWidth: 2)
                        )
                       
                    
                    Spacer()
                        .frame(width: 20)
                }
            }

            Spacer()
                .frame(height: 30)
            
            Button(action: {
                oneBtnAction(text)
            }, label: {
                Text(oneBtnText.localized())
                    .frame(maxWidth: .infinity, maxHeight: 40)
                    .foregroundStyle(Color.white)
                    .background(
                        oneBtnColor,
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
                twoBtnAction()
            }, label: {
                Text(twoBtnText.localized())
                    .frame(maxWidth: .infinity)
                    .foregroundStyle(Color.white)
                    .underline()
                    
            })
            Spacer()
                .frame(height: 30)
        }
        .background(grayColor)
        .padding(.bottom, keyboard.keyboardHeight > 0 ? keyboard.keyboardHeight : 42)
        .ignoresSafeArea(.keyboard) 
        .animation(.easeOut(duration: 0.3), value: keyboard.keyboardHeight)
        .cornerRadius(16, corners: [.topLeft, .topRight])
    }
}


struct oneTextFieldGradientBottomSheetContentView: View {
    
    @State private var text: String = ""
    @ObservedObject private var keyboard = KeyboardObserver()
    
    var titleContent: String
    var oneBtnText: String
    var twoBtnText: String
    var placeholder: String
    var isPassword: Bool
    var oneBtnAction: ((_ input: String) -> ())
    var twoBtnAction: (() -> ())
    
    var body: some View {
        VStack {
            HStack {
                Text(titleContent)
                    .foregroundStyle(.white)
                    .font(.title3)
                Spacer()
            }
            .padding(.top,30)
            .padding(.leading,30)
            Spacer()
                .frame(height: 24)
            Rectangle()
                .frame(height: 1)
                .foregroundColor(Color(red: 65/255, green: 65/255, blue: 65/255))
                .padding(.leading, 16)
                .padding(.trailing, 16)
            Spacer()
                .frame(height: 30)
            
            //判斷是否是用於輸入密碼 TextField
            if isPassword {
                HStack {
                    Spacer()
                        .frame(width: 20)
                    
                    SecureField("", text: $text, prompt: Text(placeholder).foregroundColor(Color(red: 170/255, green: 170/255, blue: 170/255)))
                        .padding()
                        .submitLabel(.done)
                        .foregroundStyle(Color.white)
                    // 四角圓弧 背景色
                        .background(
                            RoundedRectangle(cornerRadius: 7)
                                .fill(Color(red: 81/255, green: 81/255, blue: 81/255))
                        )
                    // 四角圓弧 邊框
                        .overlay(
                            RoundedRectangle(cornerRadius: 7)
                                .stroke(Color.white, lineWidth: 2)
                        )
                       
                    
                    Spacer()
                        .frame(width: 20)
                }
            }else{
                HStack {
                    Spacer()
                        .frame(width: 20)
                    
                    TextField("", text: $text, prompt: Text(placeholder).foregroundColor(Color(red: 170/255, green: 170/255, blue: 170/255)))
                        .padding()
                        .submitLabel(.done)
                        .foregroundStyle(Color.white)
                    // 四角圓弧 背景色
                        .background(
                            RoundedRectangle(cornerRadius: 7)
                                .fill(Color(red: 81/255, green: 81/255, blue: 81/255))
                        )
                    // 四角圓弧 邊框
                        .overlay(
                            RoundedRectangle(cornerRadius: 7)
                                .stroke(Color.white, lineWidth: 2)
                        )
                       
                    
                    Spacer()
                        .frame(width: 20)
                }
            }

            Spacer()
                .frame(height: 30)
            
            Button(action: {
                oneBtnAction(text)
            }, label: {
                Text(oneBtnText.localized())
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
                twoBtnAction()
            }, label: {
                Text(twoBtnText.localized())
                    .frame(maxWidth: .infinity)
                    .foregroundStyle(Color.white)
                    .underline()
                    
            })
            Spacer()
                .frame(height: 30)
        }
        .background(grayColor)
        .padding(.bottom, keyboard.keyboardHeight > 0 ? keyboard.keyboardHeight : 42)
        .ignoresSafeArea(.keyboard)
        .animation(.easeOut(duration: 0.3), value: keyboard.keyboardHeight)
        .cornerRadius(16, corners: [.topLeft, .topRight])
    }
}


struct threeTextFieldBottomSheetContentView: View {
    @State private var text: String = ""
    @ObservedObject private var keyboard = KeyboardObserver()
    
    var body: some View {
        VStack(spacing: 20) {
            Text("輸入資料")
                .font(.headline)
            
            TextField("請輸入...", text: $text)
                .textFieldStyle(.roundedBorder)
                .padding(.horizontal)
            Spacer()
                .frame(height: 20)
            TextField("請輸入...", text: $text)
                .textFieldStyle(.roundedBorder)
                .padding(.horizontal)
            Spacer()
                .frame(height: 20)
            TextField("請輸入...", text: $text)
                .textFieldStyle(.roundedBorder)
                .padding(.horizontal)
            
            Button("送出") {
                print("送出：\(text)")
            }
        }
        .padding()
        .padding(.bottom, keyboard.keyboardHeight > 0 ? keyboard.keyboardHeight : 42)
        .animation(.easeOut(duration: 0.3), value: keyboard.keyboardHeight)
        .background(Color.white)
        .cornerRadius(16, corners: [.topLeft, .topRight])
    }
}

#Preview {
    oneTextFieldBottomSheetContentView(titleContent: "ddddd", oneBtnText: "aaa", twoBtnText: "ssss", placeholder: "", isPassword: false, oneBtnColor: Color.blue, oneBtnAction: {input in }, twoBtnAction: {})
}
