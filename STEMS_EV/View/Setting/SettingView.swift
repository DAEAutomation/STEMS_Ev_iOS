//
//  SettingView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/7/24.
//

import SwiftUI

struct SettingView: View {
    @StateObject private var sModel = SettingViewModel()
    @State var isShowingBottomSheet = false
    @State private var goNextPageByName = false
    @State private var goNextPageByAuthentication = false
    @State private var goNextPageByLanguage = false
    @State private var goNextPageOther = false
    @State private var accountName:String = ""
    @State private var isOn = UserDefaults.EvInfo.boolValue(for: .E10) ?? false
    @State private var languageCode: String = ""
    @State private var languageName: String = ""
    @State private var isPasswordFaceIDOpenShowingBottomSheet = false
    @State private var isPasswordFaceIDCloseShowingBottomSheet = false
    @State private var isPasswordCloseShowingBottomSheet = false
    @State private var showAlertView: Bool = false
    @State private var showAlertViewMsg: String = ""
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var session: SessionManager
    private let authManager = AuthenticationManager.shared
    var dismissAction: () -> Void
    var onLogout: (() -> Void)?   // callback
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
                    Text("SystemConfig")
                        .foregroundStyle(.white)
                        .font(.title3)
                        .bold()
                    HStack {
                        Button(action: {
                            dismiss()
                            dismissAction()
                        },
                        label: {
                            Image("ArrowBendUpLeft")
                        })
                        Spacer()
                    }
                    .padding(.leading,10)
                }
                

                
                ScrollView {
                    LazyVStack {
                        // Section Header
                        HStack {
                            Text("ProfileSettings")
                                .foregroundColor(.white)
                                .padding()
                                .background(Color.black)
                            Spacer()
                        }
                        
                        // Section Rows
                        
                        // <-----名稱----->
                        ZStack {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(grayColorHalfOpacity)
                                .frame(height: 80)
                            HStack {
                                Spacer()
                                    .frame(width: 30)
                                VStack (alignment: .leading){
                                    Spacer()
                                        .frame(height: 15)
                                    Text("Name")
                                        .font(.subheadline)
                                        .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255))
                                    Spacer()
                                        .frame(height: 10)
                                    Text(accountName)
                                        .foregroundStyle(Color.white)
                                        .font(.title3)
                                    Spacer()
                                        .frame(height: 15)
                                }
                                Spacer()
                                Image("CaretRight")
                                Spacer()
                                    .frame(width : 20)
                            }
                            
                        }
                        .padding(EdgeInsets(top: 0, leading: 5, bottom: 5, trailing: 5))
                        .onTapGesture {
                            withAnimation {
                                goNextPageByName = true
                            }
                        }
                        //<-----E-mail----->
                        ZStack {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(grayColorHalfOpacity)
                                .frame(height: 80)
                            HStack {
                                Spacer()
                                    .frame(width: 30)
                                VStack (alignment: .leading){
                                    Spacer()
                                        .frame(height: 15)
                                    Text("E-mail")
                                        .font(.subheadline)
                                        .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255))
                                    Spacer()
                                        .frame(height: 10)
                                    Text(sModel.getEmail())
                                        .foregroundStyle(Color.white)
                                        .font(.title3)
                                    Spacer()
                                        .frame(height: 15)
                                }
                                Spacer()
                            }
                        }
                        .padding(EdgeInsets(top: 0, leading: 5, bottom: 5, trailing: 5))
                        
                        //<-----變更密碼----->
                        ZStack {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(grayColorHalfOpacity)
                                .frame(height: 80)
                            HStack {
                                Spacer()
                                    .frame(width: 30)
                                VStack (alignment: .leading){
                                    Spacer()
                                        .frame(height: 15)
                                    Text("ChangePassword")
                                        .font(.subheadline)
                                        .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255))
                                    Spacer()
                                        .frame(height: 10)
                                    Image("LockKey")
                                    Spacer()
                                        .frame(height: 15)
                                }
                                Spacer()
                                Image("CaretRight")
                                Spacer()
                                    .frame(width : 20)
                            }
                        }
                        .padding(EdgeInsets(top: 0, leading: 5, bottom: 5, trailing: 5))
                        .onTapGesture {
                            withAnimation {
                                goNextPageByAuthentication = true
                            }
                        }
                        // Section Header
                        HStack {
                            Text("PreferenceSettings")
                                .foregroundColor(.white)
                                .padding()
                                .background(Color.black)
                            Spacer()
                        }
                        
                        //<-----Face ID----->
                        ZStack {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(grayColorHalfOpacity)
                                .frame(height: 80)
                            HStack {
                                Spacer()
                                    .frame(width: 30)
                                VStack (alignment: .leading){
                                    Spacer()
                                        .frame(height: 15)
                                    Text("EnableTouchFaceIDLogin")
                                        .font(.title3)
                                        .foregroundStyle(Color.white)
                                    Spacer()
                                        .frame(height: 10)
                                    HStack {
                                        Text("AgreeTouchFaceIDLogin")
                                            .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255))
                                            .font(.footnote)
                                        Text("TermsOfUse")
                                            .foregroundStyle(Color.white)
                                            .font(.footnote)
                                            .underline()
                                    }
                                    
                                    Spacer()
                                        .frame(height: 15)
                                }
 
                                
                                Spacer()
                            }
                            Toggle("", isOn: Binding(
                                get: { isOn },
                                set: { newValue in
                                    isOn = newValue
                                    handleToggleChange(newValue)
                                }
                            ))
                            .padding(.trailing,15)
                        }
                        .padding(EdgeInsets(top: 0, leading: 5, bottom: 5, trailing: 5))

                        //<-----語言設定----->
                        ZStack {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(grayColorHalfOpacity)
                                .frame(height: 80)
                            HStack {
                                Spacer()
                                    .frame(width: 30)
                                VStack (alignment: .leading){
                                    Spacer()
                                        .frame(height: 15)
                                    Text("LanguageSettings")
                                        .font(.subheadline)
                                        .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255))
                                    Spacer()
                                        .frame(height: 10)
                                    Text(languageName)
                                        .foregroundStyle(Color.white)
                                        .font(.title3)
                                    Spacer()
                                        .frame(height: 15)
                                }
                                Spacer()
                                Image("CaretRight")
                                Spacer()
                                    .frame(width : 20)
                            }
                        }
                        .padding(EdgeInsets(top: 0, leading: 5, bottom: 5, trailing: 5))
                        .onTapGesture {
                            withAnimation {
                                goNextPageByLanguage = true
                            }
                        }

                        //<-----推播----->
//                        ZStack {
//                            RoundedRectangle(cornerRadius: 20)
//                                .fill(grayColorHalfOpacity)
//                                .frame(height: 80)
//                            HStack {
//                                Spacer()
//                                    .frame(width: 30)
//                                VStack (alignment: .leading){
//                                    Spacer()
//                                        .frame(height: 15)
//                                    Text("PushNotificationToggle")
//                                        .font(.subheadline)
//                                        .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255))
//                                    Spacer()
//                                        .frame(height: 10)
//                                    Text("")
//                                        .foregroundStyle(Color.white)
//                                        .font(.title3)
//                                    Spacer()
//                                        .frame(height: 15)
//                                }
//                                Spacer()
//                                Image("CaretRight")
//                                Spacer()
//                                    .frame(width : 20)
//                            }
//                        }
//                        .padding(EdgeInsets(top: 0, leading: 5, bottom: 5, trailing: 5))

                        
                        
                        // Section Header
                        HStack {
                            Text("SystemSettings")
                                .foregroundColor(.white)
                                .padding()
                                .background(Color.black)
                            Spacer()
                        }
                        //<-----版本----->
                        ZStack {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(grayColorHalfOpacity)
                                .frame(height: 80)
                            HStack {
                                Spacer()
                                    .frame(width: 30)
                                VStack (alignment: .leading){
                                    Spacer()
                                        .frame(height: 15)
                                    Text("Version")
                                        .font(.subheadline)
                                        .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255))
                                    Spacer()
                                        .frame(height: 10)
                                    Text("DAE 1.0.0")
                                        .foregroundStyle(.white)
                                    Spacer()
                                        .frame(height: 15)
                                }
                                Spacer()
                                
                            }
                        }
                        .padding(EdgeInsets(top: 0, leading: 5, bottom: 0, trailing: 5))
                        
                        //<-----其它----->
                        ZStack {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(grayColorHalfOpacity)
                                .frame(height: 80)
                            HStack {
                                Spacer()
                                    .frame(width: 30)
                                Text("Other")
                                    .foregroundStyle(Color.white)
                                    .font(.title3)
                                Spacer()
                                Image("CaretRight")
                                Spacer()
                                    .frame(width : 20)
                                
                            }
                        }
                        .padding(EdgeInsets(top: 0, leading: 5, bottom: 0, trailing: 5))
                        .onTapGesture {
                            goNextPageOther = true
                        }

                        //<-----登出----->
                        ZStack {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(grayColorHalfOpacity)
                                .frame(height: 80)
                            HStack {
                                Spacer()
                                    .frame(width: 30)
                                Image("SignOut")
                                Text("Logout")
                                    .foregroundStyle(Color(red: 245/255, green: 84/255, blue: 84/255))
                                    .font(.title3)
                                Spacer()
                                
                            }
                        }
                        .padding(EdgeInsets(top: 0, leading: 5, bottom: 0, trailing: 5))
                        .onTapGesture {
                            isShowingBottomSheet = true
                        }
                    }
                }
                .padding(.bottom)
            }
            .navigationDestination(isPresented: $goNextPageByName) {
                ChangeNameView(accountName: sModel.getAccountName()) // 跳轉至『變更名稱』頁面
            }
            .navigationDestination(isPresented: $goNextPageByAuthentication) {
//                ChangePwView() // 跳轉至『變更密碼』頁面
                ChangePwAuthenticationView()
            }
            .navigationDestination(isPresented: $goNextPageByLanguage) {
                LanguageView() // 跳轉至『變更密碼』頁面
            }
            .navigationDestination(isPresented: $goNextPageOther) {
                OtherView() // 跳轉至『其它』頁面
            }
            .onAppear {
                accountName = sModel.getAccountName()
                loadFromUserDefaults()
            }
           
            BottomSheet(isShowing: $isShowingBottomSheet, content: AnyView(TextAndTwoBtnBottomSheet(titleContent: "ConfirmLogout".localized(), oneBtnText: "Logout", twoBtnText: "Cancel", oneBtnColor: Color(red: 245/255, green: 84/255, blue: 84/255), oneBtnAction: {
                session.logout()
                Task {
                    await sModel.logout()
                }
                onLogout?()
            }, twoBtnAction: {
                isShowingBottomSheet.toggle()
            })), onDismiss: {})
            
            //開啟FaceID密碼驗證
            BottomSheet(isShowing: $isPasswordFaceIDOpenShowingBottomSheet, content: AnyView(oneTextFieldGradientBottomSheetContentView(titleContent: "EnableTouchFaceIDLogin".localized(), oneBtnText: "Confirm".localized(), twoBtnText: "Cancel".localized(), placeholder: "EnterPassword".localized(), isPassword: true, oneBtnAction: { input in
                if input.isEmpty {
                    showAlertView = true
                    showAlertViewMsg = "PasswordNotEntered".localized()
                    // 1.5秒後自動關閉
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        withAnimation {
                            showAlertView = false
                        }
                    }
                }else{
                    sModel.checkPwTf = input
                    Task {
                        //密碼驗證
                        let result = await sModel.pwAuthentication()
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
                                // 設定開啟
                                sModel.saveFaceIDLoginFlag(value: true)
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
                                        showAlertViewMsg = "ExecuteSuccess".localized()
                                        // 1.5秒後自動關閉
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                            withAnimation {
                                                showAlertView = false
                                                
                                                isPasswordFaceIDOpenShowingBottomSheet = false
                                            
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
                }
                
                
            }, twoBtnAction: {
                isPasswordFaceIDOpenShowingBottomSheet = false
                isOn = false
                sModel.saveFaceIDLoginFlag(value: false)
            })), onDismiss: {
                isPasswordFaceIDOpenShowingBottomSheet = false
                isOn = false
                sModel.saveFaceIDLoginFlag(value: false)
            })
            
            
            //關閉FaceID密碼驗證
            BottomSheet(isShowing: $isPasswordFaceIDCloseShowingBottomSheet, content: AnyView(oneTextFieldGradientBottomSheetContentView(titleContent: "DisableTouchFaceIDLogin".localized(), oneBtnText: "Confirm".localized(), twoBtnText: "Cancel".localized(), placeholder: "EnterPassword".localized(), isPassword: true, oneBtnAction: { input in
                if input.isEmpty {
                    showAlertView = true
                    showAlertViewMsg = "PasswordNotEntered".localized()
                    // 1.5秒後自動關閉
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        withAnimation {
                            showAlertView = false
                        }
                    }
                }else{
                    sModel.checkPwTf = input
                    Task {
                        //密碼驗證
                        let result = await sModel.pwAuthentication()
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
                                // 設定開啟
                                sModel.saveFaceIDLoginFlag(value: false)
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
                                        showAlertViewMsg = "ExecuteSuccess".localized()
                                        // 1.5秒後自動關閉
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                            withAnimation {
                                                showAlertView = false
                                                
                                                isPasswordFaceIDCloseShowingBottomSheet = false
                                            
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
                }
                
                
            }, twoBtnAction: {
                isPasswordFaceIDCloseShowingBottomSheet = false
                isOn = true
                sModel.saveFaceIDLoginFlag(value: true)
            })), onDismiss: {
                isPasswordFaceIDCloseShowingBottomSheet = false
                isOn = true
                sModel.saveFaceIDLoginFlag(value: true)
                
            })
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
    
    
    
    fileprivate func handleToggleChange(_ value: Bool) {
        print("Toggle 變更為: \(value)")
        
        let message = sModel.checkFaceIDLogin(value: value)
        if message == "EnableTouchFaceIDLogin" {
            isPasswordFaceIDOpenShowingBottomSheet = true
        }else if message == "DisableTouchFaceIDLogin" {
            isPasswordFaceIDCloseShowingBottomSheet = true
        }else if message == "BiometricNotSupportedOrDisabled" {
            showAlertView = true
            showAlertViewMsg = "BiometricNotSupportedOrDisabled".localized()
            // 1.5秒後自動關閉
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                withAnimation {
                    showAlertView = false
                    sModel.saveFaceIDLoginFlag(value: false)
                    isOn = false
                }
            }
        }else if message == "DisableTouchFaceIDLogin" {
            isPasswordFaceIDCloseShowingBottomSheet = true
            
        }
    }
    fileprivate func loadFromUserDefaults() {
        isOn = UserDefaults.EvInfo.boolValue(for: .E10) ?? false
        languageCode = UserDefaults.EvInfo.string(forKey: .E13) ?? ""
        if languageCode == "" {
            if (Locale.current.language.languageCode?.identifier) != nil {
                languageCode = Locale.current.identifier
            }
        }
        getLanguageText(code: languageCode)
    }
    
    fileprivate func getLanguageText(code: String) {
        if code == "zh_TW" {
            languageName = "LanguageChineseTraditional".localized()
        }else if code == "en_US" {
            languageName = "LanguageEnglish".localized()
        }
        print("Full Identifier: \(Locale.preferredLanguages)")
    }
}




#Preview {
    SettingView(dismissAction: {})
}
