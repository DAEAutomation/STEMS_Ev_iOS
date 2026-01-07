//
//  ChangeNameView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/8/6.
//

import SwiftUI

struct ChangeNameView: View {
    @State var accountName:String
    @StateObject private var sModel = SettingViewModel()
    @FocusState var isInputActive: Bool
    @Environment(\.dismiss) private var dismiss
    @State private var isNameInputError: Bool = false
    @State private var isNameInputErrorMsg: String = ""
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
                    Text("ChangeName")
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
                    .frame(height: 100)
                ZStack (alignment: .leading){
                    if sModel.accountNameTf.isEmpty{
                        Text("Name")
                            .font(.callout)
                            .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                            .padding(.leading,20)
                    }
                    TextField(accountName,text:$sModel.accountNameTf)
                        .focused($isInputActive)
                        .foregroundColor(.white)
                        .padding(.leading,20)
                        .onChange(of: isInputActive) { newValue in
                            // 當鍵盤出現時 (TextField 獲得焦點)
                            if newValue {
                                isNameInputError = false  // 改變你的布林值
                            }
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
                Spacer()
                    .frame(height: 10)
                if isNameInputError {
                    Rectangle()
                        .frame(height: 1)
                        .foregroundColor(Color(red: 245/255, green: 84/255, blue: 84/255))
                        .padding(.leading, 16)
                        .padding(.trailing, 16)
                    
                    HStack {
                        Spacer()
                            .frame(width: 20)
                        Text(isNameInputErrorMsg)
                            .font(.body)
                            .bold()
                            .foregroundStyle(Color(red: 245/255, green: 84/255, blue: 84/255))
                        Spacer()
                    }
                }else{
                    Rectangle()
                        .frame(height: 1)
                        .foregroundColor(.white)
                        .padding(.leading, 16)
                        .padding(.trailing, 16)
                }
                Spacer()
                    .frame(height: 50)
                Button(action: {
                    Task {
                        let result = await sModel.changeName()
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
                                sModel.saveAccountName(aName: sModel.accountNameTf)
                                showAlertView = true
                                showAlertViewMsg = "ChangeSuccess".localized()
                                // 1.5秒後自動關閉
                                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                    withAnimation {
                                        showAlertView = false
                                        dismiss()
                                    }
                                }
                            }else{
                                self.displayErrorText(tag: result.errorTag, errorMsg: result.message)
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
        }
        .onAppear {
            sModel.accountNameTf = accountName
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
    
    fileprivate func displayErrorText(tag:Int, errorMsg:String) {
        switch tag {
        case 0:
            isNameInputError = false
            showAlertView = true
            showAlertViewMsg = errorMsg
            // 1.5秒後自動關閉
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                withAnimation {
                    showAlertView = false
                }
            }
            break
        case 1:
            isNameInputError = true
            isNameInputErrorMsg = errorMsg
            break
        
        default:
            break
        }
    }
}

#Preview {
    ChangeNameView(accountName: "")
}
