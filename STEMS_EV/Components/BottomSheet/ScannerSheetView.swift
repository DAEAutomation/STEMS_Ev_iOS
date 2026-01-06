//
//  ScannerSheetView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/9/9.
//

import SwiftUI

struct ScannerSheetView: View {
    @State private var text: String = ""
    @ObservedObject private var keyboard = KeyboardObserver()
    
    var projectName: String
    var deviceName: String
    var oneBtnAction: (() -> ())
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
    
            Spacer()
                .frame(height: 30)
            
            Button(action: {
                oneBtnAction()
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
    }
}

#Preview {
    ScannerSheetView(projectName: "台科電", deviceName: "B1-1111", oneBtnAction: {}, twoBtnAction: {})
}
