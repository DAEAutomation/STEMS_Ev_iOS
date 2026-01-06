//
//  ScannerSheetWithInputView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/9/9.
//

import SwiftUI

struct ScannerSheetWithInputView: View {
    @State private var text: String = ""
    @State private var hasError: Bool = false  // 新增：追蹤是否有錯誤
    @State private var errorMessage: String = ""
    @ObservedObject private var keyboard = KeyboardObserver()
    @FocusState private var isInputActive: Bool
    var projectName: String
    var deviceName: String
    var oneBtnAction: ((_ inputCode: String, _ setError: @escaping (Bool) -> Void, _ setErrorMsg: @escaping (String) -> Void) -> ())
    var twoBtnAction: (() -> ())
    var body: some View {
        VStack {
            HStack {
                Text("連線成功")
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
            
            HStack {
                Spacer()
                    .frame(width: 30)
                Text(projectName.localized())
                    .foregroundStyle(Color.white)
                    .font(.title3)
                Text("|充電樁")
                    .foregroundStyle(Color.white)
                    .font(.title3)
                Text(deviceName.localized())
                    .foregroundStyle(Color.white)
                    .font(.title3)
                Spacer()
            }
            Spacer()
                .frame(height: 30)
            HStack {
                Spacer()
                    .frame(width: 20)
                
                TextField("", text: $text, prompt: Text("請輸入充電樁配對碼").foregroundColor(Color(red: 170/255, green: 170/255, blue: 170/255)))
                    .padding()
                    .submitLabel(.done)
                    .focused($isInputActive)
                    .foregroundStyle(Color.white)
                    .keyboardType(.numberPad)
                // 四角圓弧 背景色
                    .background(
                        RoundedRectangle(cornerRadius: 7)
                            .fill(Color(red: 81/255, green: 81/255, blue: 81/255))
                    )
                // 四角圓弧 邊框
                    .overlay(
                        RoundedRectangle(cornerRadius: 7)
                            .stroke(hasError ? Color(red: 245/255, green: 84/255, blue: 84/255) : Color.white, lineWidth: 2)  // 修改：根據錯誤狀態改變顏色
                    )
                    .onChange(of: text) { _ in
                        hasError = false  // 當用戶重新輸入時，清除錯誤狀態
                        errorMessage = ""
                    }
                   
                
                Spacer()
                    .frame(width: 20)
            }
            
            Spacer()
                .frame(height: 10)
            HStack {
                Spacer()
                    .frame(width: 20)
                Text(errorMessage)
                    .foregroundStyle(Color(red: 245/255, green: 84/255, blue: 84/255))
                    .font(.callout)
                Spacer()
            }
            Spacer()
                .frame(height: 30)
            
            Button(action: {
                oneBtnAction(text, { error in  // 傳入 setError callback
                    hasError = error
                }, { errorMsg in
                    errorMessage = errorMsg
                })
            }, label: {
                Text("Bind")
                    .frame(maxWidth: .infinity, maxHeight: 40)
                    .foregroundStyle(Color.white)
                    .background(
                        Gradient(colors: [Color(red: 96/255, green: 188/255, blue: 229/255), Color(red: 114/255, green: 83/255, blue: 199/255)]),
                        in: RoundedRectangle(
                            cornerRadius: 7,
                            style: .continuous
                        )
                    )
                    .padding(.leading,20)
                    .padding(.trailing,20)
            })
            Spacer()
                .frame(height: 30)
            Button(action: {
                twoBtnAction()
            }, label: {
                Text("Cancel".localized())
                    .frame(maxWidth: 100, maxHeight: 40)
                    .foregroundStyle(Color.white)
                    .underline()
                    
            })
//            Spacer()
//                .frame(height: 10)
        }
        .background(grayColor)
        .padding(.bottom, keyboard.keyboardHeight > 0 ? keyboard.keyboardHeight : 42)
        .animation(.easeOut(duration: 0.3), value: keyboard.keyboardHeight)
        .cornerRadius(16, corners: [.topLeft, .topRight])
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") {
                    isInputActive = false
                }
            }
        }
    }
}

#Preview {
    ScannerSheetWithInputView(projectName: "台科電", deviceName: "B1-1111", oneBtnAction: {inputCode,error,errorMsg in }, twoBtnAction: {})
}
