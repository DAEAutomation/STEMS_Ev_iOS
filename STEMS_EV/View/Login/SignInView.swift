//
//  SignInView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/9/2.
//

import SwiftUI

struct SignInView: View {
    @StateObject private var siModel = SignInViewModel()
    @StateObject private var suModel = SignUpViewModel()
    @FocusState private var isInputActive: Bool
    @State private var presentingModal_login = false
    @State private var presentingModal_forgot = false
    @State private var isOn = false
    @State private var isLogin = false
    @State private var isShowingPassword: Bool = false
    @State var loginOrRegister = false
    
    @State private var nextVerificationCodePage = false
    var body: some View {
        NavigationStack {
            ZStack {
                Color.black
                    .ignoresSafeArea()
                VStack {
                    Spacer()
                        .frame(height: 100)
                    Image("STEMSev_logo_2")
                    Spacer()
                        .frame(height: 60)
                    HStack {
                        Spacer()
                        Button(action: {
                            withAnimation {
                                loginOrRegister.toggle()
                            }
                            
                        }, label: {
                            if !loginOrRegister {
                                Image("LoginSwitch_1")
                            }else{
                                Image("LoginSwitch_2")
                            }
                            
                        })
                        Spacer()
                            .frame(width: 50)
                    }
                    Spacer()
                        .frame(height: 10)
                    
                    if !loginOrRegister {
                        loginView()
                    }else {
                        registerView()
                    }
                    
                    Spacer()
                }
                
                if !loginOrRegister {
                    VStack {
                        Image("DAE_logo_3")
                        Text("Copyright© 2025 DAE instrument CO., Ltd. All rights reserved")
                            .foregroundStyle(.white)
                            .font(.caption)
                    }.frame(maxHeight: .infinity, alignment: .bottom)
                }else {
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
                }
            }
            .onTapGesture {
                //點擊空白處關閉鍵盤
                isInputActive = false
            }
        }
    }
    
    //MARK: - Subviews
    
    fileprivate func loginView() -> some View {
        VStack {
            Spacer()
                .frame(height: 45)
            ZStack (alignment: .leading){
                if siModel.accountTf.isEmpty{
                    Text("Account")
                        .font(.callout)
                        .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                        .padding(.leading,20)
                }
                TextField("",text:$siModel.accountTf)
                    .focused($isInputActive)
                    .foregroundColor(.white)
                    .padding(.leading,20)
                    .submitLabel(.done)
            }
            Spacer()
                .frame(height: 10)
            Rectangle()
                .frame(height: 1)
                .foregroundColor(.white)
                .padding(.leading, 16)
                .padding(.trailing, 16)
            
            Spacer()
                .frame(height: 30)
            
            ZStack(alignment: .trailing) {
                Group {
                    if isShowingPassword {
                        VStack {
                            ZStack (alignment: .leading){
                                if siModel.pwTf.isEmpty{
                                    Text("Password")
                                        .font(.callout)
                                        .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                        .padding(.leading,20)
                                }
                                TextField("".localized(),text:$siModel.pwTf)
                                    .focused($isInputActive)
                                    .foregroundColor(.white)
                                    .padding(.leading,20)
                                    .submitLabel(.done)
                            }
                            
                            Spacer()
                                .frame(height: 10)
                            Rectangle()
                                .frame(height: 1)
                                .foregroundColor(.white)
                                .padding(.leading, 16)
                                .padding(.trailing, 16)
                        }
                        
                    }else{
                        VStack {
                            ZStack (alignment: .leading){
                                if siModel.pwTf.isEmpty{
                                    Text("Password")
                                        .font(.callout)
                                        .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                        .padding(.leading,20)
                                }
                                SecureField("".localized(),text:$siModel.pwTf)
                                    .focused($isInputActive)
                                    .foregroundColor(.white)
                                    .padding(.leading,20)
                                    .submitLabel(.done)
                            }
                            
                            Spacer()
                                .frame(height: 10)
                            Rectangle()
                                .frame(height: 1)
                                .foregroundColor(.white)
                                .padding(.leading, 16)
                                .padding(.trailing, 16)
                        }
                    }
                }
                
                Button(action: {
                    isShowingPassword.toggle()
                }) {
                    Image(systemName: self.isShowingPassword ? "eye" : "eye.slash")
                        .accentColor(.gray)
                }
                .padding(25)
            }
            
            Spacer()
                .frame(height: 50)
            HStack {
                Spacer()
                    .frame(width: 25)
                
                Button(action: {
                    siModel.signIn()
                    self.presentingModal_login = true
                }, label: {
                    Text("Login")
                        .frame(maxWidth: .infinity, maxHeight: 35)
                        .foregroundStyle(.white)
                        .font(.headline)
                        .background(Gradient(colors: [Color(red: 123/255, green: 88/255, blue: 219/255), Color(red: 123/255, green: 53/255, blue: 127/255)]),
                                    in: RoundedRectangle(
                                        cornerRadius: 16,
                                        style: .continuous
                                    ))
                })
                
                .fullScreenCover(isPresented: $presentingModal_login, content: {
                    MainTabView()
                })
                
                Spacer()
                    .frame(width: 25)
            }
            
            Spacer()
                .frame(height: 65)
            HStack {
                Spacer()
                    .frame(width: 25)
                Toggle(isOn: $isOn, label: {
                    Text("RememberMe")
                        .font(.subheadline)
                        .foregroundStyle(.white)
                })
                .toggleStyle(iOSCheckboxToggleStyle())
                
                Spacer()
                    .frame(maxWidth: .infinity)
                
                Button(action: {
                    self.presentingModal_forgot = true
                }, label: {
                    Text("ForgotPassword")
                        .font(.subheadline)
                        .foregroundStyle(.white)
                        .underline()
                })
                
                .fullScreenCover(isPresented: $presentingModal_forgot, content: {
                    ForgotPasswordView()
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
    }
    
    fileprivate func registerView() -> some View {
        VStack {
            Spacer()
                .frame(height: 45)
            ZStack (alignment: .leading){
                if suModel.registerEmailTf.isEmpty{
                    Text("PleaseEnterEmail")
                        .font(.callout)
                        .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                        .padding(.leading,20)
                }
                TextField("",text:$suModel.registerEmailTf)
                    .focused($isInputActive)
                    .foregroundColor(.white)
                    .padding(.leading,20)
                    .submitLabel(.done)
                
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
            HStack {
                Spacer()
                    .frame(width: 25)
                NavigationLink(destination: VerificationCodeView(), label: {
                    Text("NextStep")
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
    }
}

#Preview {
    SignInView()
}
