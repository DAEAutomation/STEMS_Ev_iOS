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
    var oneBtnColor: Color
    var oneBtnAction: (() -> ())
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
            
            TextField("請輸入...", text: $text)
                .textFieldStyle(.roundedBorder)
                .padding(.horizontal)
            
            Spacer()
                .frame(height: 30)
            
            Button(action: {
                oneBtnAction()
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
