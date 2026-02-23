//
//  SetUsernamePasswordView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/8/7.
//

import SwiftUI

struct SetUsernamePasswordView: View {
    
    @State var email:String
    @StateObject private var suModel = SignUpViewModel()
    @FocusState private var isInputActive: Bool
    @State private var text: String = ""
    @State private var isShowingPw: Bool = false
    @State private var isShowingConfirmPw: Bool = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.horizontalSizeClass) var horizontalSizeClass
    @Binding var path: [registerPage]
    @Binding var registerDoneTag: Bool
    @State private var showAlertView: Bool = false
    @State private var showAlertViewMsg: String = ""
    @State private var isUserNameInputError: Bool = false
    @State private var isUserNameInputErrorMsg: String = ""
    @State private var isPwInputError: Bool = false
    @State private var isPwInputErrorMsg: String = ""
    @State private var isConfirmPwInputError: Bool = false
    @State private var isConfirmPwInputErrorMsg: String = ""
    
    var body: some View {
        Group {
            if horizontalSizeClass == .regular {
                // iPad 佈局
                iPadLayout
            } else {
                // iPhone 佈局
                iPhoneLayout
            }
        }
    }
    
    // MARK: - iPhone 佈局
    fileprivate var iPhoneLayout: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()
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
                    Text("SetUsernameAndPassword")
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
                            if suModel.userNameTf.isEmpty{
                                Text("PleaseEnterUsername")
                                    .font(.callout)
                                    .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                    .padding(.leading,20)
                            }
                            TextField("",text:$suModel.userNameTf)
                                .focused($isInputActive)
                                .foregroundColor(.white)
                                .padding(.leading,20)
                                
                        }
                        Spacer()
                            .frame(height: 10)
                        if isUserNameInputError {
                            Rectangle()
                                .frame(height: 1)
                                .foregroundColor(Color(red: 245/255, green: 84/255, blue: 84/255))
                                .padding(.leading, 16)
                                .padding(.trailing, 16)
                            
                            HStack {
                                Spacer()
                                    .frame(width: 20)
                                Text(isUserNameInputErrorMsg)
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
                        
                    }
                    
                    Spacer()
                        .frame(height: 30)
                    
                    VStack {
                        ZStack(alignment: .trailing) {
                            Group {
                                if isShowingPw {
                                    VStack {
                                        ZStack (alignment: .leading){
                                            if suModel.pwTf.isEmpty{
                                                Text("Password")
                                                    .font(.callout)
                                                    .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                                    .padding(.leading,20)
                                            }
                                            TextField("".localized(),text:$suModel.pwTf)
                                                .focused($isInputActive)
                                                .foregroundColor(.white)
                                                .padding(.leading,20)
                                        }
                                        
                                        Spacer()
                                            .frame(height: 10)
                                    }
                                }else{
                                    VStack {
                                        ZStack (alignment: .leading){
                                            if suModel.pwTf.isEmpty{
                                                Text("Password")
                                                    .font(.callout)
                                                    .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                                    .padding(.leading,20)
                                            }
                                            SecureField("".localized(),text:$suModel.pwTf)
                                                .focused($isInputActive)
                                                .foregroundColor(.white)
                                                .padding(.leading,20)
                                                
                                        }
                                        
                                        Spacer()
                                            .frame(height: 10)
                                    }
                                }
                            }
                            
                            Button(action: {
                                isShowingPw.toggle()
                            }) {
                                Image(systemName: self.isShowingPw ? "eye" : "eye.slash")
                                    .accentColor(.gray)
                            }
                            .padding(.trailing, 25)
                        }
                        if isPwInputError {
                            Rectangle()
                                .frame(height: 1)
                                .foregroundColor(Color(red: 245/255, green: 84/255, blue: 84/255))
                                .padding(.leading, 16)
                                .padding(.trailing, 16)
                            
                            HStack {
                                Spacer()
                                    .frame(width: 20)
                                Text("PasswordRule")
                                    .foregroundStyle(Color(red: 245/255, green: 84/255, blue: 84/255))
                                    .font(.body)
                                    .bold()
                                Spacer()
                            }
                        }else{
                            Rectangle()
                                .frame(height: 1)
                                .foregroundColor(.white)
                                .padding(.leading, 16)
                                .padding(.trailing, 16)
                            
                            HStack {
                                Spacer()
                                    .frame(width: 20)
                                Text("PasswordRule")
                                    .foregroundStyle(Color(red: 151/255, green: 151/255, blue: 151/255))
                                    .font(.caption)
                                Spacer()
                            }
                        }
                    }
                    
                    Spacer()
                        .frame(height: 30)
                    
                    VStack {
                        ZStack(alignment: .trailing) {
                            Group {
                                if isShowingConfirmPw {
                                    VStack {
                                        ZStack (alignment: .leading){
                                            if suModel.confirmPwTf.isEmpty{
                                                Text("ReenterPassword")
                                                    .font(.callout)
                                                    .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                                    .padding(.leading,20)
                                            }
                                            TextField("".localized(),text:$suModel.confirmPwTf)
                                                .focused($isInputActive)
                                                .foregroundColor(.white)
                                                .padding(.leading,20)
                                        }
                                        
                                        Spacer()
                                            .frame(height: 10)
                                    }
                                    
                                }else{
                                    VStack {
                                        ZStack (alignment: .leading){
                                            if suModel.confirmPwTf.isEmpty{
                                                Text("ReenterPassword")
                                                    .font(.callout)
                                                    .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                                    .padding(.leading,20)
                                            }
                                            SecureField("".localized(),text:$suModel.confirmPwTf)
                                                .focused($isInputActive)
                                                .foregroundColor(.white)
                                                .padding(.leading,20)
                                        }
                                        
                                        Spacer()
                                            .frame(height: 10)
                                    }
                                }
                            }
                            
                            Button(action: {
                                isShowingConfirmPw.toggle()
                            }) {
                                Image(systemName: self.isShowingConfirmPw ? "eye" : "eye.slash")
                                    .accentColor(.gray)
                            }
                            .padding(.trailing, 25)
                        }
                        if isConfirmPwInputError {
                            Rectangle()
                                .frame(height: 1)
                                .foregroundColor(Color(red: 245/255, green: 84/255, blue: 84/255))
                                .padding(.leading, 16)
                                .padding(.trailing, 16)
                            
                            HStack {
                                Spacer()
                                    .frame(width: 20)
                                Text(isConfirmPwInputErrorMsg)
                                    .foregroundStyle(Color(red: 245/255, green: 84/255, blue: 84/255))
                                    .font(.body)
                                    .bold()
                                Spacer()
                            }
                        }else{
                            Rectangle()
                                .frame(height: 1)
                                .foregroundColor(.white)
                                .padding(.leading, 16)
                                .padding(.trailing, 16)
                            
                            HStack {
                                Spacer()
                                    .frame(width: 20)
                                Text("")
                                    .foregroundStyle(Color(red: 151/255, green: 151/255, blue: 151/255))
                                    .font(.caption)
                                Spacer()
                            }
                        }
                    }
                    
                    
                    Spacer()
                        .frame(height: 50)
                    HStack {
                        Spacer()
                            .frame(width: 25)
                        Button(action: {
                            Task {
                                let result = await suModel.registerInfo(aEmail: email)
                                if result.isSuccess {
                                    showAlertView = true
                                    showAlertViewMsg = "RegisterSuccess".localized()
                                    // 1.5秒後自動關閉
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                        withAnimation {
                                            showAlertView = false
                                            registerDoneTag = true
                                            path.removeAll()
                                        }
                                    }
                                }else{
                                    self.displayErrorText(tag: result.errorTag, errorMsg: result.message)
                                }
                            }
                            
                        }, label: {
                            Text("StartGreenLife")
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
                    .transition(.opacity) // 動畫效果
                    .zIndex(1) // 確保在最上層
            }
        }
        .animation(.easeInOut, value: showAlertView)
    }
    
    // MARK: - iPad 佈局
    private var iPadLayout: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()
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
                    .frame(height: 150)
                HStack {
                    Spacer()
                        .frame(width: 180)
                    Text("SetUsernameAndPassword")
                        .font(.title)
                        .bold()
                        .foregroundStyle(.white)
                    Spacer()
                }.padding(.bottom,5)
         
                Spacer()
                    .frame(height: 20)
                VStack {
                    Spacer()
                        .frame(height: 60)
                    VStack {
                        ZStack (alignment: .leading){
                            if suModel.userNameTf.isEmpty{
                                Text("PleaseEnterUsername")
                                    .font(.callout)
                                    .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                    .padding(.leading,20)
                            }
                            TextField("",text:$suModel.userNameTf)
                                .focused($isInputActive)
                                .foregroundColor(.white)
                                .padding(.leading,20)
                                
                        }
                        Spacer()
                            .frame(height: 10)
                        if isUserNameInputError {
                            Rectangle()
                                .frame(height: 1)
                                .foregroundColor(Color(red: 245/255, green: 84/255, blue: 84/255))
                                .padding(.leading, 16)
                                .padding(.trailing, 16)
                            
                            HStack {
                                Spacer()
                                    .frame(width: 20)
                                Text(isUserNameInputErrorMsg)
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
                        
                    }
                    
                    Spacer()
                        .frame(height: 30)
                    
                    VStack {
                        ZStack(alignment: .trailing) {
                            Group {
                                if isShowingPw {
                                    VStack {
                                        ZStack (alignment: .leading){
                                            if suModel.pwTf.isEmpty{
                                                Text("Password")
                                                    .font(.callout)
                                                    .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                                    .padding(.leading,20)
                                            }
                                            TextField("".localized(),text:$suModel.pwTf)
                                                .focused($isInputActive)
                                                .foregroundColor(.white)
                                                .padding(.leading,20)
                                        }
                                        
                                        Spacer()
                                            .frame(height: 10)
                                    }
                                }else{
                                    VStack {
                                        ZStack (alignment: .leading){
                                            if suModel.pwTf.isEmpty{
                                                Text("Password")
                                                    .font(.callout)
                                                    .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                                    .padding(.leading,20)
                                            }
                                            SecureField("".localized(),text:$suModel.pwTf)
                                                .focused($isInputActive)
                                                .foregroundColor(.white)
                                                .padding(.leading,20)
                                                
                                        }
                                        
                                        Spacer()
                                            .frame(height: 10)
                                    }
                                }
                            }
                            
                            Button(action: {
                                isShowingPw.toggle()
                            }) {
                                Image(systemName: self.isShowingPw ? "eye" : "eye.slash")
                                    .accentColor(.gray)
                            }
                            .padding(.trailing, 25)
                        }
                        if isPwInputError {
                            Rectangle()
                                .frame(height: 1)
                                .foregroundColor(Color(red: 245/255, green: 84/255, blue: 84/255))
                                .padding(.leading, 16)
                                .padding(.trailing, 16)
                            
                            HStack {
                                Spacer()
                                    .frame(width: 20)
                                Text("PasswordRule")
                                    .foregroundStyle(Color(red: 245/255, green: 84/255, blue: 84/255))
                                    .font(.body)
                                    .bold()
                                Spacer()
                            }
                        }else{
                            Rectangle()
                                .frame(height: 1)
                                .foregroundColor(.white)
                                .padding(.leading, 16)
                                .padding(.trailing, 16)
                            
                            HStack {
                                Spacer()
                                    .frame(width: 20)
                                Text("PasswordRule")
                                    .foregroundStyle(Color(red: 151/255, green: 151/255, blue: 151/255))
                                    .font(.caption)
                                Spacer()
                            }
                        }
                    }
                    
                    Spacer()
                        .frame(height: 30)
                    
                    VStack {
                        ZStack(alignment: .trailing) {
                            Group {
                                if isShowingConfirmPw {
                                    VStack {
                                        ZStack (alignment: .leading){
                                            if suModel.confirmPwTf.isEmpty{
                                                Text("ReenterPassword")
                                                    .font(.callout)
                                                    .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                                    .padding(.leading,20)
                                            }
                                            TextField("".localized(),text:$suModel.confirmPwTf)
                                                .focused($isInputActive)
                                                .foregroundColor(.white)
                                                .padding(.leading,20)
                                        }
                                        
                                        Spacer()
                                            .frame(height: 10)
                                    }
                                    
                                }else{
                                    VStack {
                                        ZStack (alignment: .leading){
                                            if suModel.confirmPwTf.isEmpty{
                                                Text("ReenterPassword")
                                                    .font(.callout)
                                                    .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                                    .padding(.leading,20)
                                            }
                                            SecureField("".localized(),text:$suModel.confirmPwTf)
                                                .focused($isInputActive)
                                                .foregroundColor(.white)
                                                .padding(.leading,20)
                                        }
                                        
                                        Spacer()
                                            .frame(height: 10)
                                    }
                                }
                            }
                            
                            Button(action: {
                                isShowingConfirmPw.toggle()
                            }) {
                                Image(systemName: self.isShowingConfirmPw ? "eye" : "eye.slash")
                                    .accentColor(.gray)
                            }
                            .padding(.trailing, 25)
                        }
                        if isConfirmPwInputError {
                            Rectangle()
                                .frame(height: 1)
                                .foregroundColor(Color(red: 245/255, green: 84/255, blue: 84/255))
                                .padding(.leading, 16)
                                .padding(.trailing, 16)
                            
                            HStack {
                                Spacer()
                                    .frame(width: 20)
                                Text(isConfirmPwInputErrorMsg)
                                    .foregroundStyle(Color(red: 245/255, green: 84/255, blue: 84/255))
                                    .font(.body)
                                    .bold()
                                Spacer()
                            }
                        }else{
                            Rectangle()
                                .frame(height: 1)
                                .foregroundColor(.white)
                                .padding(.leading, 16)
                                .padding(.trailing, 16)
                            
                            HStack {
                                Spacer()
                                    .frame(width: 20)
                                Text("")
                                    .foregroundStyle(Color(red: 151/255, green: 151/255, blue: 151/255))
                                    .font(.caption)
                                Spacer()
                            }
                        }
                    }
                    
                    
                    Spacer()
                        .frame(height: 50)
                    HStack {
                        Spacer()
                            .frame(width: 25)
                        Button(action: {
                            Task {
                                let result = await suModel.registerInfo(aEmail: email)
                                if result.isSuccess {
                                    showAlertView = true
                                    showAlertViewMsg = "RegisterSuccess".localized()
                                    // 1.5秒後自動關閉
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                        withAnimation {
                                            showAlertView = false
                                            registerDoneTag = true
                                            path.removeAll()
                                        }
                                    }
                                }else{
                                    self.displayErrorText(tag: result.errorTag, errorMsg: result.message)
                                }
                            }
                            
                        }, label: {
                            Text("StartGreenLife")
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
                AlertView_iPad(alertMessage: showAlertViewMsg)
                    .transition(.opacity) // 動畫效果
                    .zIndex(1) // 確保在最上層
            }
        }
        .animation(.easeInOut, value: showAlertView)
    }
    
    // MARK: -
    
    fileprivate func displayErrorText(tag:Int, errorMsg:String) {
        switch tag {
        case 0:
            isUserNameInputError = false
            isPwInputError = false
            isConfirmPwInputError = false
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
            isUserNameInputError = true
            isPwInputError = false
            isConfirmPwInputError = false
            isUserNameInputErrorMsg = errorMsg
            break
        case 2:
            isUserNameInputError = false
            isPwInputError = true
            isConfirmPwInputError = false
            isPwInputErrorMsg = errorMsg
            break
        case 3:
            isUserNameInputError = false
            isPwInputError = false
            isConfirmPwInputError = true
            isConfirmPwInputErrorMsg = errorMsg
            break
        default:
            break
        }
        
    }
}

#Preview {
    SetUsernamePasswordView(email: "", path: .constant([]), registerDoneTag: .constant(false))
}
