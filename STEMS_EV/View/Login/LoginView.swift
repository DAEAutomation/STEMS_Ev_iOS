//
//  LoginView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/7/23.
//

import SwiftUI

enum registerPage: Hashable {
    case second
    case third
}

struct LoginView: View {
    @State var showSignIn = false
    @State var isShowingBottomSheet = false
    @State private var goNextRegisterVerificationPage = false
    @EnvironmentObject var session: SessionManager
    @Environment(\.horizontalSizeClass) var horizontalSizeClass
    @StateObject private var lModel = LoginViewModel()
    @StateObject private var suModel = SignUpViewModel()
    @FocusState private var isInputActive: Bool
    @State private var presentingModal_forgot = false
    @State private var isOn = false
    @State private var rememberMeTag:Bool = false
    @State private var isLogin = false
    @State private var isShowingPassword: Bool = false
    @State private var loginOrRegister = false
    @State private var path: [registerPage] = []
    @State private var isEmailInputError: Bool = false
    @State private var isEmailInputErrorMsg: String = ""
    @State private var showAlertView: Bool = false
    @State private var showAlertViewMsg: String = ""
    @State private var registerDoneTag: Bool = false
    @State private var showPushNotificationSettingAlert: Bool = false
    @State private var screenHeight: CGFloat = UIScreen.main.bounds.height
    
    
    var body: some View {
        Group {
            if horizontalSizeClass == .regular {
                // iPad 佈局
                iPadLayout
                    .onAppear {
                        session.checkNotificationPermission()
                    }
                    .onChange(of: path) { newValue in
                        if newValue.isEmpty && registerDoneTag {
                            // 回到首頁了！可以在這裡觸發 action
                            loginOrRegister = false
                            suModel.registerEmailTf = ""
                        }
                    }
                    .onChange(of: session.authorizationStatus) { status in
                        if status == .denied {
                            showPushNotificationSettingAlert = true
                        } else if status == .notDetermined {
                            session.requestPermission()
                        }
                    }
                    .alert("需要通知權限", isPresented: $showPushNotificationSettingAlert) {
                        Button("前往設定") {
                            if let url = URL(string: UIApplication.openSettingsURLString) {
                                UIApplication.shared.open(url)
                            }
                            showPushNotificationSettingAlert = false
                        }
                        Button("稍後", role: .cancel) {
                            showPushNotificationSettingAlert = false
                        }
                    } message: {
                        Text("請在設定中開啟通知權限以接收重要訊息")
                    }
                
            } else {
                // iPhone 佈局
                iPhoneLayout
                    .onAppear {
                        session.checkNotificationPermission()
                    }
                    .onChange(of: path) { newValue in
                        if newValue.isEmpty && registerDoneTag {
                            // 回到首頁了！可以在這裡觸發 action
                            loginOrRegister = false
                            suModel.registerEmailTf = ""
                        }
                    }
                    .onChange(of: session.authorizationStatus) { status in
                        if status == .denied {
                            showPushNotificationSettingAlert = true
                        } else if status == .notDetermined {
                            session.requestPermission()
                        }
                    }
                    .alert("需要通知權限", isPresented: $showPushNotificationSettingAlert) {
                        Button("前往設定") {
                            if let url = URL(string: UIApplication.openSettingsURLString) {
                                UIApplication.shared.open(url)
                            }
                            showPushNotificationSettingAlert = false
                        }
                        Button("稍後", role: .cancel) {
                            showPushNotificationSettingAlert = false
                        }
                    } message: {
                        Text("請在設定中開啟通知權限以接收重要訊息")
                    }
            }
        }
    }
    
    // MARK: - iPhone 佈局
    fileprivate var iPhoneLayout: some View {
        NavigationStack(path: $path) {
            ZStack {
                Color.black
                    .ignoresSafeArea()
                
                if (!showSignIn) {
                    //<-----Login 主頁----->
                    
                    VStack {
                        Image("STEMSev_logo_2")
                        Spacer()
                            .frame(height: 100)
                        
                        HStack {
                            Spacer()
                                .frame(width: 55)
                            Button(action: {
                                isShowingBottomSheet = true
                            }, label: {
                                Text("Login")
                                    .frame(maxWidth: .infinity, maxHeight: 40)
                                    .foregroundStyle(.white)
                                    .font(.headline)
                                    .background(Gradient(colors: [Color(red: 123/255, green: 88/255, blue: 219/255), Color(red: 123/255, green: 53/255, blue: 127/255)]),
                                                in: RoundedRectangle(
                                                    cornerRadius: 16,
                                                    style: .continuous
                                                ))
                            })
                            Spacer()
                                .frame(width: 55)
                        }
                        
                        Spacer()
                            .frame(height: 30)
                        
                        HStack {
                            Spacer()
                                .frame(width: 55)
                            Button(action: {
                                showSignIn = true
                                loginOrRegister = true
                            }, label: {
                                Text("Register")
                                    .frame(maxWidth: .infinity, maxHeight: 40)
                                    .foregroundStyle(Color(red: 96/255, green: 188/255, blue: 229/255))
                                    .font(.headline)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(Color(red: 96/255, green: 188/255, blue: 229/255), lineWidth: 1)
                                    )
                                    .background(Color.black)
                                
                            })
                            
                            Spacer()
                                .frame(width: 55)
                        }
                        Spacer()
                            .frame(height: 120)
                    }
                    
                    VStack {
                        Image("DAE_logo_3")
                        Text("Copyright© 2025 DAE instrument CO., Ltd. All rights reserved")
                            .foregroundStyle(.white)
                            .font(.caption)
                    }.frame(maxHeight: .infinity, alignment: .bottom)
                    
                    BottomSheet(isShowing: $isShowingBottomSheet, content: AnyView(LoginTwoBtnBottomSheet(showSignIn: $showSignIn,background: {
                        RoundedRectangle(cornerRadius: 7)
                            .fill(LinearGradient(
                                gradient: Gradient(colors: [
                                    Color(red:  96/255, green: 188/255, blue: 229/255),
                                    Color(red: 114/255, green: 83/255, blue: 199/255)
                                ]),
                                startPoint: .top,
                                endPoint: .bottom
                            ))
                        
                    }, oneBtnText: "LoginWithFaceID", twoBtnText: "LoginWithAccountPassword", oneBtnAction: {
//                        session.login()
                        isShowingBottomSheet = false
                        Task {
                            let result = await lModel.checkBiometricsAndAuthentication()
                            if result.isOK {
                                let biometricsResult = await lModel.signInByBiometrics()
                                if biometricsResult.isSuccess {
                                    session.login()
                                }else{
                                    showAlertView = true
                                    showAlertViewMsg = biometricsResult.message
                                    // 1.5秒後自動關閉
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                        withAnimation {
                                            showAlertView = false
                                        }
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
                    }, twoBtnAction: {
                        isShowingBottomSheet = false
                    }, oneBtnSpacing: 30)), onDismiss: {})
                    .fullScreenCover(isPresented: $session.isLoggedIn, content: {
                        MainTabView()
                    })
                }else{
                    //<-----SignIn 主頁----->
                    VStack {
                        Spacer()
                            .frame(height: screenHeight * 0.1)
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
                            signInView_iPhone()
                        }else {
                            registerView_iPhone()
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
            }
            .onTapGesture {
                //點擊空白處關閉鍵盤
                isInputActive = false
            }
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
    
    // MARK: - iPad 佈局
    private var iPadLayout: some View {
        NavigationStack(path: $path) {
            ZStack {
                Color.black
                    .ignoresSafeArea()
                
                if (!showSignIn) {
                    //<-----Login 主頁----->
                    
                    VStack {
                        Image("STEMSev_logo_2")
                        Spacer()
                            .frame(height: 100)
                        
                        HStack {
                            Spacer()
                                .frame(width: 180)
                            Button(action: {
                                isShowingBottomSheet = true
                            }, label: {
                                Text("Login")
                                    .frame(maxWidth: .infinity, maxHeight: 40)
                                    .foregroundStyle(.white)
                                    .font(.headline)
                                    .background(Gradient(colors: [Color(red: 123/255, green: 88/255, blue: 219/255), Color(red: 123/255, green: 53/255, blue: 127/255)]),
                                                in: RoundedRectangle(
                                                    cornerRadius: 16,
                                                    style: .continuous
                                                ))
                            })
                            Spacer()
                                .frame(width: 180)
                        }
                        
                        Spacer()
                            .frame(height: 30)
                        
                        HStack {
                            Spacer()
                                .frame(width: 180)
                            Button(action: {
                                showSignIn = true
                                loginOrRegister = true
                            }, label: {
                                Text("Register")
                                    .frame(maxWidth: .infinity, maxHeight: 40)
                                    .foregroundStyle(Color(red: 96/255, green: 188/255, blue: 229/255))
                                    .font(.headline)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(Color(red: 96/255, green: 188/255, blue: 229/255), lineWidth: 1)
                                    )
                                    .background(Color.black)
                                
                            })
                            
                            Spacer()
                                .frame(width: 180)
                        }
                        Spacer()
                            .frame(height: 120)
                    }
                    
                    VStack {
                        Image("DAE_logo_3")
                        Text("Copyright© 2025 DAE instrument CO., Ltd. All rights reserved")
                            .foregroundStyle(.white)
                            .font(.caption)
                    }.frame(maxHeight: .infinity, alignment: .bottom)
                    
                    BottomSheet(isShowing: $isShowingBottomSheet, content: AnyView(LoginTwoBtnBottomSheet(showSignIn: $showSignIn,background: {
                        RoundedRectangle(cornerRadius: 7)
                            .fill(LinearGradient(
                                gradient: Gradient(colors: [
                                    Color(red:  96/255, green: 188/255, blue: 229/255),
                                    Color(red: 114/255, green: 83/255, blue: 199/255)
                                ]),
                                startPoint: .top,
                                endPoint: .bottom
                            ))
                        
                    }, oneBtnText: "LoginWithFaceID", twoBtnText: "LoginWithAccountPassword", oneBtnAction: {
//                        session.login()
                        isShowingBottomSheet = false
                        Task {
                            let result = await lModel.checkBiometricsAndAuthentication()
                            if result.isOK {
                                let biometricsResult = await lModel.signInByBiometrics()
                                if biometricsResult.isSuccess {
                                    session.login()
                                }else{
                                    showAlertView = true
                                    showAlertViewMsg = biometricsResult.message
                                    // 1.5秒後自動關閉
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                        withAnimation {
                                            showAlertView = false
                                        }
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
                        
                    }, twoBtnAction: {
                        isShowingBottomSheet = false
                    }, oneBtnSpacing: 150)), onDismiss: {})
                    .fullScreenCover(isPresented: $session.isLoggedIn, content: {
                        MainTabView()
                    })
                }else{
                    //<-----SignIn 主頁----->
                    VStack {
                        Spacer()
                            .frame(height: screenHeight * 0.17)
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
                                .frame(width: 180)
                        }
                        Spacer()
                            .frame(height: 20)
                        
                        if !loginOrRegister {
                            signInView_iPad()
                        }else {
                            registerView_iPad()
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
            }
            .onTapGesture {
                //點擊空白處關閉鍵盤
                isInputActive = false
            }
            // 用 overlay 蓋在最上層
            .overlay {
                if showAlertView {
                    // Alert 本體
                    AlertView_iPad(alertMessage: showAlertViewMsg)
                        .transition(.opacity) // 動畫效果
                        .zIndex(1) // 確保在最上層
                }
            }
            .animation(.easeInOut, value: showAlertView)
        }
    }
    
    //MARK: - Subviews
    
    fileprivate func signInView_iPhone() -> some View {
        VStack {
            Spacer()
                .frame(height: 45)
            ZStack (alignment: .leading){
                if lModel.accountTf.isEmpty{
                    Text("Account")
                        .font(.callout)
                        .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                        .padding(.leading,20)
                }
                TextField("",text:$lModel.accountTf)
                    .focused($isInputActive)
                    .foregroundColor(.white)
                    .padding(.leading,20)
                    .submitLabel(.done)
                    .keyboardType(.emailAddress)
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
                                if lModel.pwTf.isEmpty{
                                    Text("Password")
                                        .font(.callout)
                                        .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                        .padding(.leading,20)
                                }
                                TextField("".localized(),text:$lModel.pwTf)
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
                                if lModel.pwTf.isEmpty{
                                    Text("Password")
                                        .font(.callout)
                                        .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                        .padding(.leading,20)
                                }
                                SecureField("".localized(),text:$lModel.pwTf)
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
                    Task {
                        let signInResult = await lModel.signIn()
                        if signInResult.isSuccess {
                            session.login()
                            UserDefaults.EvInfo.save(value: rememberMeTag, forKey: .E9)
                        }else{
                            showAlertView = true
                            showAlertViewMsg = signInResult.message
                            // 1.5秒後自動關閉
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                withAnimation {
                                    showAlertView = false
                                }
                            }
                        }
                    }
                    
                }, label: {
                    Text("Login")
                        .frame(maxWidth: .infinity)
                        .frame(height: 35) // 改用固定高度
                        .foregroundStyle(.white)
                        .font(.headline)
                        .background(Gradient(colors: [Color(red: 123/255, green: 88/255, blue: 219/255), Color(red: 123/255, green: 53/255, blue: 127/255)]),
                                    in: RoundedRectangle(
                                        cornerRadius: 16,
                                        style: .continuous
                                    ))
                })
                
                .fullScreenCover(isPresented: $session.isLoggedIn, content: {
                    MainTabView(onLogout: {
                        //讓登出可以直接秀出login頁面
                        showSignIn = false
                    })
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
                .onChange(of: isOn) { newValue in
                    // 在這裡執行你的動作
                    print("Toggle 狀態改變：\(newValue)")
                    rememberMeTag = newValue
                    // 執行其他邏輯
                    if newValue {
                        // 開啟時的動作
                        
                        
                    } else {
                        // 關閉時的動作
                        
                    }
                }
                Spacer()
                    .frame(maxWidth: .infinity)
                
                Button(action: {
                    session.forgot()
//                    self.presentingModal_forgot = true
                }, label: {
                    Text("ForgotPassword")
                        .font(.subheadline)
                        .foregroundStyle(.white)
                        .underline()
                })
                
                .fullScreenCover(isPresented: $session.isForgot, content: {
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
        .onAppear {
            let rememberMe = UserDefaults.EvInfo.boolValue(for: .E9) ?? false
            if rememberMe == true {
                lModel.setRememberLoginInfo(flag: rememberMe)
                isOn = true
            }else{
                lModel.setRememberLoginInfo(flag: rememberMe)
                isOn = false
            }
        }
    }
    
    fileprivate func signInView_iPad() -> some View {
        VStack {
            Spacer()
                .frame(height: 60)
            ZStack (alignment: .leading){
                if lModel.accountTf.isEmpty{
                    Text("Account")
                        .font(.callout)
                        .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                        .padding(.leading,20)
                }
                TextField("",text:$lModel.accountTf)
                    .focused($isInputActive)
                    .foregroundColor(.white)
                    .padding(.leading,20)
                    .submitLabel(.done)
                    .keyboardType(.emailAddress)
            }
            Spacer()
                .frame(height: 10)
            Rectangle()
                .frame(height: 1)
                .foregroundColor(.white)
                .padding(.leading, 16)
                .padding(.trailing, 16)
            
            Spacer()
                .frame(height: 40)
            
            ZStack(alignment: .trailing) {
                Group {
                    if isShowingPassword {
                        VStack {
                            ZStack (alignment: .leading){
                                if lModel.pwTf.isEmpty{
                                    Text("Password")
                                        .font(.callout)
                                        .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                        .padding(.leading,20)
                                }
                                TextField("".localized(),text:$lModel.pwTf)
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
                                if lModel.pwTf.isEmpty{
                                    Text("Password")
                                        .font(.callout)
                                        .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                        .padding(.leading,20)
                                }
                                SecureField("".localized(),text:$lModel.pwTf)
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
                    Task {
                        let signInResult = await lModel.signIn()
                        if signInResult.isSuccess {
                            session.login()
                            UserDefaults.EvInfo.save(value: rememberMeTag, forKey: .E9)
                        }else{
                            showAlertView = true
                            showAlertViewMsg = signInResult.message
                            // 1.5秒後自動關閉
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                withAnimation {
                                    showAlertView = false
                                }
                            }
                        }
                    }
                    
                }, label: {
                    Text("Login")
                        .frame(maxWidth: .infinity)
                        .frame(height: 35) // 改用固定高度
                        .foregroundStyle(.white)
                        .font(.headline)
                        .background(Gradient(colors: [Color(red: 123/255, green: 88/255, blue: 219/255), Color(red: 123/255, green: 53/255, blue: 127/255)]),
                                    in: RoundedRectangle(
                                        cornerRadius: 16,
                                        style: .continuous
                                    ))
                })
                
                .fullScreenCover(isPresented: $session.isLoggedIn, content: {
                    MainTabView(onLogout: {
                        //讓登出可以直接秀出login頁面
                        showSignIn = false
                    })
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
                .onChange(of: isOn) { newValue in
                    // 在這裡執行你的動作
                    print("Toggle 狀態改變：\(newValue)")
                    rememberMeTag = newValue
                    // 執行其他邏輯
                    if newValue {
                        // 開啟時的動作
                        
                        
                    } else {
                        // 關閉時的動作
                        
                    }
                }
                Spacer()
                    .frame(maxWidth: .infinity)
                
                Button(action: {
                    session.forgot()
//                    self.presentingModal_forgot = true
                }, label: {
                    Text("ForgotPassword")
                        .font(.subheadline)
                        .foregroundStyle(.white)
                        .underline()
                })
                
                .fullScreenCover(isPresented: $session.isForgot, content: {
                    ForgotPasswordView()
                })
                
                Spacer()
                    .frame(width: 25)
            }
            
            Spacer()
                .frame(height: 60)
            
            
        }
        .background(Color(red: 44/255, green: 44/255, blue: 44/255))
        .cornerRadius(30)
        .padding(.leading,180)
        .padding(.trailing,180)
        .onAppear {
            let rememberMe = UserDefaults.EvInfo.boolValue(for: .E9) ?? false
            if rememberMe == true {
                lModel.setRememberLoginInfo(flag: rememberMe)
                isOn = true
            }else{
                lModel.setRememberLoginInfo(flag: rememberMe)
                isOn = false
            }
        }
    }
    
    fileprivate func registerView_iPhone() -> some View {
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
                    .keyboardType(.emailAddress)
                    .onChange(of: isInputActive) { newValue in
                        // 當鍵盤出現時 (TextField 獲得焦點)
                        if newValue {
                            isEmailInputError = false
                        }
                    }
                
            }
            Spacer()
                .frame(height: 10)
            if isEmailInputError {
                Rectangle()
                    .frame(height: 1)
                    .foregroundColor(Color(red: 245/255, green: 84/255, blue: 84/255))
                    .padding(.leading, 16)
                    .padding(.trailing, 16)
                
                HStack {
                    Spacer()
                        .frame(width: 20)
                    Text(isEmailInputErrorMsg)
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
                .frame(height: 60)
            HStack {
                Spacer()
                    .frame(width: 25)
                Button(action: {
                    Task {
                        let result = await suModel.registerAccount()
                        if result.isSuccess {
                            path.append(.second)
                            goNextRegisterVerificationPage = true
                        }else{
                            self.displayErrorText(tag: result.errorTag, errorMsg: result.message)
                        }
                    }
                    
                }, label: {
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
        .navigationDestination(for: registerPage.self) { page in
            switch page {
            case .second:
                VerificationCodeView(email: suModel.registerEmailTf, path: $path, registerDoneTag: $registerDoneTag)
            case .third:
                SetUsernamePasswordView(email: suModel.registerEmailTf, path: $path, registerDoneTag: $registerDoneTag)
            }
        }
    }
    
    fileprivate func registerView_iPad() -> some View {
        VStack {
            Spacer()
                .frame(height: 60)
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
                    .keyboardType(.emailAddress)
                    .onChange(of: isInputActive) { newValue in
                        // 當鍵盤出現時 (TextField 獲得焦點)
                        if newValue {
                            isEmailInputError = false
                        }
                    }
                
            }
            Spacer()
                .frame(height: 10)
            if isEmailInputError {
                Rectangle()
                    .frame(height: 1)
                    .foregroundColor(Color(red: 245/255, green: 84/255, blue: 84/255))
                    .padding(.leading, 16)
                    .padding(.trailing, 16)
                
                HStack {
                    Spacer()
                        .frame(width: 20)
                    Text(isEmailInputErrorMsg)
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
                .frame(height: 60)
            HStack {
                Spacer()
                    .frame(width: 25)
                Button(action: {
                    Task {
                        let result = await suModel.registerAccount()
                        if result.isSuccess {
                            path.append(.second)
                            goNextRegisterVerificationPage = true
                        }else{
                            self.displayErrorText(tag: result.errorTag, errorMsg: result.message)
                        }
                    }
                    
                }, label: {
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
                .frame(height: 60)
        }
        .background(Color(red: 44/255, green: 44/255, blue: 44/255))
        .cornerRadius(30)
        .padding(.leading,180)
        .padding(.trailing,180)
        .navigationDestination(for: registerPage.self) { page in
            switch page {
            case .second:
                VerificationCodeView(email: suModel.registerEmailTf, path: $path, registerDoneTag: $registerDoneTag)
            case .third:
                SetUsernamePasswordView(email: suModel.registerEmailTf, path: $path, registerDoneTag: $registerDoneTag)
            }
        }
    }
    
    fileprivate func displayErrorText(tag:Int, errorMsg:String) {
        switch tag {
        case 0:
            isEmailInputError = false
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
            isEmailInputError = true
            isEmailInputErrorMsg = errorMsg
            break
        
        default:
            break
        }
    }
}

#Preview {
    LoginView()
        .environmentObject(SessionManager()) 
}
