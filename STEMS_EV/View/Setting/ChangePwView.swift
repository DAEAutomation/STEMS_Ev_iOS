//
//  ChangePwView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/8/6.
//

import SwiftUI

struct ChangePwView: View {

    @StateObject private var sModel = SettingViewModel()
    @FocusState var isInputActive: Bool
    @State private var isShowingNewPw: Bool = false
    @State private var isShowingConfirmNewPw: Bool = false
    @Environment(\.dismiss) private var dismiss
    @State private var showAlertView: Bool = false
    @State private var showAlertViewMsg: String = ""
    @EnvironmentObject var session: SessionManager
    private let authManager = AuthenticationManager.shared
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
                    Text("ChangePassword")
                        .foregroundStyle(.white)
                        .font(.title3)
                        .bold()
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
                }
                Spacer()
                    .frame(height:  50)
    
                HStack {
                    Spacer()
                        .frame(width: 20)
                    Text("SetNewPassword")
                        .foregroundStyle(.white)
                        .font(.subheadline)
                    Spacer()
                }
                Spacer()
                    .frame(height: 30)
                VStack {
                    ZStack(alignment: .trailing) {
                        Group {
                            if isShowingNewPw {
                                VStack {
                                    ZStack (alignment: .leading){
                                        if sModel.newPwTf.isEmpty{
                                            Text("NewPassword")
                                                .font(.title3)
                                                .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                                .padding(.leading,20)
                                        }
                                        TextField("".localized(),text:$sModel.newPwTf)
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
                                        if sModel.newPwTf.isEmpty{
                                            Text("NewPassword")
                                                .font(.title3)
                                                .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                                .padding(.leading,20)
                                        }
                                        SecureField("".localized(),text:$sModel.newPwTf)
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
                
                Spacer()
                    .frame(height: 20)
                ZStack(alignment: .trailing) {
                    Group {
                        if isShowingConfirmNewPw {
                            VStack {
                                ZStack (alignment: .leading){
                                    if sModel.confirmNewPwTf.isEmpty{
                                        Text("ReenterNewPassword")
                                            .font(.title3)
                                            .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                            .padding(.leading,20)
                                    }
                                    TextField("".localized(),text:$sModel.confirmNewPwTf)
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
                                    if sModel.confirmNewPwTf.isEmpty{
                                        Text("ReenterNewPassword")
                                            .font(.title3)
                                            .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                            .padding(.leading,20)
                                    }
                                    SecureField("".localized(),text:$sModel.confirmNewPwTf)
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
                Button(action: {
                    Task {
                        let result = await sModel.changePassword()
                        if result.isLogout {
                            // true -> Refresh Token 過期 -> 重新登入
                            let aRtoken = authManager.getRefreshToken() ?? ""
                            let aEmail = authManager.getUserName() ?? ""
                            _ = await TokenManager.shared.performLogout(rToken: aRtoken, aEmail: aEmail)
                            showAlertView = true
                            showAlertViewMsg = result.message
                            // 1.5秒後自動關閉
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                withAnimation {
                                    showAlertView = false
                                    session.logout()
                                }
                            }
                        }else{
                            if result.isSuccess {
                                showAlertView = true
                                showAlertViewMsg = "ChangeSuccess".localized()
                                // 1.5秒後自動關閉
                                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                    withAnimation {
                                        showAlertView = false
                                        session.logout()
                                    }
                                }
                            }else{
                                showAlertView = true
                                showAlertViewMsg = result.message
                                // 1.5秒後自動關閉
                                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                    withAnimation {
                                        showAlertView = false
                                    }
                                }
                            }
                        }
                    }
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
                    dismiss()
                }, label: {
                    Text("Cancel")
                        .frame(maxWidth: .infinity)
                        .foregroundStyle(Color.white)
                        .underline()
                        
                })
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
        }
        .toolbar(.hidden, for: .navigationBar) // 隱藏 NavigationBar
        // 用 overlay 蓋在最上層
        .overlay {
            if showAlertView {
                // Alert 本體
                AlertView(alertMessage: showAlertViewMsg)
                    .transition(.opacity) // 動畫效果
                    .zIndex(1) // 確保在最上層
            }
        }
        .animation(.easeInOut, value: showAlertView)
    }
}

#Preview {
    ChangePwView()
}
