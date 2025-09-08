//
//  VerificationCodeView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/8/7.
//

import SwiftUI

struct VerificationCodeView: View {
    
    enum Field: Hashable {
        case field1, field2, field3, field4
    }
    
    @StateObject private var suModel = SignUpViewModel()
    @State private var goNextPage = false   // 控制是否跳頁
    @FocusState private var focusedField: Field?
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()
            
            VStack {
                Spacer()
                    .frame(height: 10)
                HStack {
                    Button(action: {
                        dismiss()
                    },
                           label: {
                        Image("ArrowBendUpLeft")
                    })
                    Spacer()
                }
                .padding(.leading,10)
                Spacer()
                    .frame(height: 70)
                HStack {
                    Spacer()
                        .frame(width: 60)
                    Text("PleaseEnterVerificationCode")
                        .font(.title)
                        .bold()
                        .foregroundStyle(.white)
                    Spacer()
                }.padding(.bottom,5)
                HStack {
                    Spacer()
                        .frame(width: 60)
                    Text("VerificationCodeSent")
                        .font(.callout)
                        .bold()
                        .foregroundStyle(Color(red: 151/255, green: 151/255, blue: 151/255))
                    Spacer()
                }
                Spacer()
                    .frame(height: 30)
                VStack {
                    Spacer()
                        .frame(height: 45)
                    VStack {
                        HStack {
                            Spacer()
                                .frame(width: 35)
                            VStack {
                                // <-----第一碼----->
                                ZStack (alignment: .center){
                                    if suModel.oneNumberTf.isEmpty{
                                        Text("")
                                            .font(.title)
                                            .bold()
                                            .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                    }
                                    TextField("",text:$suModel.oneNumberTf)
                                        .font(.title)
                                        .bold()
                                        .focused($focusedField, equals: .field1)
                                        .foregroundColor(.white)
                                        .keyboardType(.numberPad) // 顯示數字鍵盤
                                        .onChange(of: suModel.oneNumberTf) { newValue in
                                            // 過濾非數字並限制一位數
                                            let filtered = newValue.filter { $0.isNumber }
                                            if filtered.count == 1 {
                                                focusedField = .field2
                                                
                                            }else if filtered.count > 1 {
                                                suModel.oneNumberTf = String(filtered.prefix(1))
                                            }else if filtered.isEmpty {
                                                //清空 → 回到上一個 TextField
                                                focusedField = .field1
                                            }else {
                                                suModel.oneNumberTf = filtered
                                            }
                                        }
                                        .multilineTextAlignment(.center)
                                    
                                }
                                Spacer()
                                    .frame(height: 10)
                                Rectangle()
                                    .frame(height: 1)
                                    .foregroundColor(.white)
                                    .padding(.leading, 5)
                                    .padding(.trailing, 5)
                                
                            }
                            VStack {
                                // <-----第二碼----->
                                ZStack (alignment: .center){
                                    if suModel.twoNumberTf.isEmpty{
                                        Text("")
                                            .font(.title)
                                            .bold()
                                            .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                    }
                                    TextField("",text:$suModel.twoNumberTf)
                                        .font(.title)
                                        .bold()
                                        .focused($focusedField, equals: .field2)
                                        .foregroundColor(.white)
                                        .keyboardType(.numberPad) // 顯示數字鍵盤
                                        .onChange(of: suModel.twoNumberTf) { newValue in
                                            // 過濾非數字並限制一位數
                                            let filtered = newValue.filter { $0.isNumber }
                                            if filtered.count == 1 {
                                                focusedField = .field3
                                                
                                            }else if filtered.count > 1 {
                                                suModel.twoNumberTf = String(filtered.prefix(1))
                                            }else if filtered.isEmpty {
                                                focusedField = .field1
                                            }else {
                                                suModel.twoNumberTf = filtered
                                            }
                                        }
                                        .multilineTextAlignment(.center)
                                    
                                }
                                Spacer()
                                    .frame(height: 10)
                                Rectangle()
                                    .frame(height: 1)
                                    .foregroundColor(.white)
                                    .padding(.leading, 5)
                                    .padding(.trailing, 5)
                                
                            }
                            
                            VStack {
                                // <-----第三碼----->
                                ZStack (alignment: .center){
                                    if suModel.threeNumberTf.isEmpty{
                                        Text("")
                                            .font(.title)
                                            .bold()
                                            .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                    }
                                    TextField("",text:$suModel.threeNumberTf)
                                        .font(.title)
                                        .bold()
                                        .focused($focusedField, equals: .field3)
                                        .foregroundColor(.white)
                                        .keyboardType(.numberPad) // 顯示數字鍵盤
                                        .onChange(of: suModel.threeNumberTf) { newValue in
                                            // 過濾非數字並限制一位數
                                            let filtered = newValue.filter { $0.isNumber }
                                            if filtered.count == 1 {
                                                focusedField = .field4
                                                
                                            }else if filtered.count > 1 {
                                                suModel.threeNumberTf = String(filtered.prefix(1))
                                            }else if filtered.isEmpty {
                                                focusedField = .field2
                                            }else {
                                                suModel.threeNumberTf = filtered
                                            }
                                        }
                                        .multilineTextAlignment(.center)
                                    
                                }
                                Spacer()
                                    .frame(height: 10)
                                Rectangle()
                                    .frame(height: 1)
                                    .foregroundColor(.white)
                                    .padding(.leading, 5)
                                    .padding(.trailing, 5)
                                
                            }
                            
                            VStack {
                                // <-----第四碼----->
                                ZStack (alignment: .center){
                                    if suModel.fourNumberTf.isEmpty{
                                        Text("")
                                            .font(.title)
                                            .bold()
                                            .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                    }
                                    TextField("",text:$suModel.fourNumberTf)
                                        .font(.title)
                                        .bold()
                                        .focused($focusedField, equals: .field4)
                                        .foregroundColor(.white)
                                        .keyboardType(.numberPad) // 顯示數字鍵盤
                                        .onChange(of: suModel.fourNumberTf) { newValue in
                                            // 過濾非數字並限制一位數
                                            let filtered = newValue.filter { $0.isNumber }
                                            if filtered.count > 1 {
                                                suModel.fourNumberTf = String(filtered.prefix(1))
                                            }else if filtered.isEmpty {
                                                focusedField = .field3
                                            }else {
                                                suModel.fourNumberTf = filtered
                                            }
                                        }
                                        .multilineTextAlignment(.center)
                                    
                                }
                                Spacer()
                                    .frame(height: 10)
                                Rectangle()
                                    .frame(height: 1)
                                    .foregroundColor(.white)
                                    .padding(.leading, 5)
                                    .padding(.trailing, 5)
                                
                            }
                            Spacer()
                                .frame(width: 35)
                        }
                    }
                    Spacer()
                        .frame(height: 60)
                    HStack {
                        Spacer()
                            .frame(width: 25)
                        Button(action: {
                            suModel.verifyCode()
                            goNextPage = true
                            
                        }, label: {
                            Text("Verify")
                                .frame(maxWidth: .infinity, maxHeight: 35)
                                .foregroundStyle(.white)
                                .font(.headline)
                                .background(Gradient(colors: [Color(red: 123/255, green: 88/255, blue: 219/255), Color(red: 123/255, green: 53/255, blue: 127/255)]),
                                            in: RoundedRectangle(
                                                cornerRadius: 16,
                                                style: .continuous
                                            ))
                        })
                        
                        Spacer()
                            .frame(width: 25)
                    }
                    
                    Spacer()
                        .frame(height: 30)
                }
                .background(Color(red: 44/255, green: 44/255, blue: 44/255))
                .cornerRadius(30)
                .padding(.leading,30)
                .padding(.trailing,30)
                
                Spacer()
                    .frame(height: 30)
                HStack {
                    Text("ResendVerificationCode")
                        .font(.callout)
                        .bold()
                        .underline()
                        .foregroundStyle(Color.white)
                }
                
                Spacer()
                
            }
            .navigationDestination(isPresented: $goNextPage) {
                SetUsernamePasswordView()
            }
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        focusedField = nil
                    }
                }
            }
            
            HStack {
                Circle()
                    .frame(width: 10, height: 10)
                    .foregroundColor(Color(red: 110/255, green: 114/255, blue: 227/255))
                Circle()
                    .frame(width: 10, height: 10)
                    .foregroundColor(Color(red: 78/255, green: 53/255, blue: 169/255))
                Circle()
                    .frame(width: 10, height: 10)
                    .foregroundColor(Color(red: 182/255, green: 182/255, blue: 182/255))
            }.frame(maxHeight: .infinity, alignment: .bottom)
            
        }
        .toolbar(.hidden, for: .navigationBar) // 隱藏 NavigationBar
    }
}

#Preview {
    VerificationCodeView()
}
