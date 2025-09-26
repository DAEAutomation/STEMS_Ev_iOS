//
//  ResetPasswordView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/8/7.
//

import SwiftUI

struct ResetPasswordView: View {

    @State var email:String
    @StateObject private var fpModel = ForgotPwViewModel()
    @FocusState private var isInputActive: Bool
    @State private var isShowingNewPw: Bool = false
    @State private var isShowingConfirmNewPw: Bool = false
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var session: SessionManager
    @State private var showAlertView: Bool = false
    @State private var showAlertViewMsg: String = ""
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
                    Text("ResetPassword")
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
                        ZStack(alignment: .trailing) {
                            Group {
                                if isShowingNewPw {
                                    VStack {
                                        ZStack (alignment: .leading){
                                            if fpModel.newPwTf.isEmpty{
                                                Text("NewPassword")
                                                    .font(.callout)
                                                    .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                                    .padding(.leading,20)
                                            }
                                            TextField("".localized(),text:$fpModel.newPwTf)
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
                                    
                                }else{
                                    VStack {
                                        ZStack (alignment: .leading){
                                            if fpModel.newPwTf.isEmpty{
                                                Text("NewPassword")
                                                    .font(.callout)
                                                    .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                                    .padding(.leading,20)
                                            }
                                            SecureField("".localized(),text:$fpModel.newPwTf)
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
                                }
                            }
                            
                            Button(action: {
                                isShowingNewPw.toggle()
                            }) {
                                Image(systemName: self.isShowingNewPw ? "eye" : "eye.slash")
                                    .accentColor(.gray)
                            }
                            .padding(.trailing, 25)
                        }
                        HStack {
                            Spacer()
                                .frame(width: 20)
                            Text("PasswordRule")
                                .foregroundStyle(Color(red: 151/255, green: 151/255, blue: 151/255))
                                .font(.caption)
                            Spacer()
                        }
                        
                    }
                    
                    
                    ZStack(alignment: .trailing) {
                        Group {
                            if isShowingConfirmNewPw {
                                VStack {
                                    ZStack (alignment: .leading){
                                        if fpModel.confirmNewPwTf.isEmpty{
                                            Text("ReenterNewPassword")
                                                .font(.callout)
                                                .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                                .padding(.leading,20)
                                        }
                                        TextField("".localized(),text:$fpModel.confirmNewPwTf)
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
                                
                            }else{
                                VStack {
                                    ZStack (alignment: .leading){
                                        if fpModel.confirmNewPwTf.isEmpty{
                                            Text("ReenterNewPassword")
                                                .font(.callout)
                                                .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                                .padding(.leading,20)
                                        }
                                        SecureField("".localized(),text:$fpModel.confirmNewPwTf)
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
                            }
                        }
                        
                        Button(action: {
                            isShowingConfirmNewPw.toggle()
                        }) {
                            Image(systemName: self.isShowingConfirmNewPw ? "eye" : "eye.slash")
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
                            Task {
                                let result = await fpModel.resetPasswordInfo(aEmail: email)
                                if result.isSuccess {
                                    showAlertView = true
                                    showAlertViewMsg = "ChangeSuccess".localized()
                                    // 三秒後自動關閉
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                                        withAnimation {
                                            showAlertView = false
                                            session.forgotBack()
                                        }
                                    }
                                }else{
                                    showAlertView = true
                                    showAlertViewMsg = result.message
                                    // 三秒後自動關閉
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                                        withAnimation {
                                            showAlertView = false
                                        }
                                    }
                                }
                            }
                        }, label: {
                            Text("Confirm")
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
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        isInputActive = false
                    }
                }
            }
            
            HStack {
                Circle()
                    .frame(width: 10, height: 10)
                    .foregroundColor(Color(red: 110/255, green: 114/255, blue: 227/255))
                Circle()
                    .frame(width: 10, height: 10)
                    .foregroundColor(Color(red: 110/255, green: 114/255, blue: 227/255))
                Circle()
                    .frame(width: 10, height: 10)
                    .foregroundColor(Color(red: 78/255, green: 53/255, blue: 169/255))
            }.frame(maxHeight: .infinity, alignment: .bottom)
        }
        .toolbar(.hidden, for: .navigationBar) // 隱藏 NavigationBar
        // 用 overlay 蓋在最上層
        .overlay {
            if showAlertView {
                // Alert 本體
                AlertView(alertMessage: showAlertViewMsg)
                    .transition(.scale) // 動畫效果
                    .zIndex(1) // 確保在最上層
            }
        }
        .animation(.easeInOut, value: showAlertView)
    }
}

#Preview {
    ResetPasswordView(email: "")
}
