//
//  ForgotPasswordView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/8/7.
//

import SwiftUI

struct ForgotPasswordView: View {
    
    @FocusState var isInputActive: Bool
    @State private var text: String = ""
    @State private var nextForgotPwVerificationCodePage = false
    @Environment(\.dismiss) var dismiss

    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()
            
            VStack {
                Spacer()
                    .frame(height: 10)
                HStack {
                    Button(action: {
                        withAnimation {
                            dismiss()
                        }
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
                    Text("ForgotPassword")
                        .font(.title)
                        .bold()
                        .foregroundStyle(.white)
                    Spacer()
                }.padding(.bottom,5)
         
                Spacer()
                    .frame(height: 20)
                VStack {
                    Spacer()
                        .frame(height: 45)
                    VStack {
                        ZStack (alignment: .leading){
                            if text.isEmpty{
                                Text("PleaseEnterEmail")
                                    .font(.callout)
                                    .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                    .padding(.leading,20)
                            }
                            TextField("",text:$text)
                                .focused($isInputActive)
                                .foregroundColor(.white)
                                .padding(.leading,20)
                                
                        }
                        Spacer()
                            .frame(height: 10)
                        Rectangle()
                            .frame(height: 1)
                            .foregroundColor(.white)
                            .padding(.leading, 16)
                            .padding(.trailing, 16)
                    }

                    Spacer()
                        .frame(height: 70)
                    HStack {
                        Spacer()
                            .frame(width: 25)
                        Button(action: {
                            withAnimation {
                                nextForgotPwVerificationCodePage = true
                            }
                            
                        }, label: {
                            Text("SendVerificationCode")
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
                
            }
            
            HStack {
                Circle()
                    .frame(width: 10, height: 10)
                    .foregroundColor(Color(red: 78/255, green: 53/255, blue: 169/255))
                Circle()
                    .frame(width: 10, height: 10)
                    .foregroundColor(Color(red: 182/255, green: 182/255, blue: 182/255))
                Circle()
                    .frame(width: 10, height: 10)
                    .foregroundColor(Color(red: 182/255, green: 182/255, blue: 182/255))
            }.frame(maxHeight: .infinity, alignment: .bottom)
            
            if nextForgotPwVerificationCodePage {
                ForgotPwVerificationCodeView(showSelfPage: $nextForgotPwVerificationCodePage)
                    .transition(.move(edge: .trailing))
                    .zIndex(1) // 確保在上層
            }
        }
        
        
    }
}

#Preview {
    ForgotPasswordView()
}
