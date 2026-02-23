//
//  ForgotPasswordView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/8/7.
//

import SwiftUI

struct ForgotPasswordView: View {
    
    @StateObject private var fpModel = ForgotPwViewModel()
    @FocusState private var isInputActive: Bool
    @State private var text: String = ""
    @State private var goNextPage = false   // 控制是否跳頁
    @State private var isEmailInputError: Bool = false
    @State private var isEmailInputErrorMsg: String = ""
    @Environment(\.dismiss) private var dismiss
    @Environment(\.horizontalSizeClass) var horizontalSizeClass
    @State private var showAlertView: Bool = false
    @State private var showAlertViewMsg: String = ""
    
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
        NavigationStack {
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
                        .frame(height: 150)
                    HStack {
                        Spacer()
                            .frame(width: 180)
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
                                if fpModel.emailTf.isEmpty{
                                    Text("PleaseEnterEmail")
                                        .font(.callout)
                                        .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                        .padding(.leading,20)
                                }
                                TextField("",text:$fpModel.emailTf)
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
                        }
                        Spacer()
                            .frame(height: 70)
                        HStack {
                            Spacer()
                                .frame(width: 25)
                            Button(action: {
                                Task {
                                    let result = await fpModel.forgotPassword()
                                    if result.isSuccess {
                                        goNextPage = true
                                    }else{
                                        self.displayErrorText(tag: result.errorTag, errorMsg: result.message)
                                    }
                                }
                                
                            }, label: {
                                Text("SendVerificationCode")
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
                    .navigationDestination(isPresented: $goNextPage) {
                        ForgotPwVerificationCodeView(email: fpModel.emailTf)
                    }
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
            }
            .toolbar(.hidden, for: .navigationBar) // 隱藏 NavigationBar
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
        NavigationStack {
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
                        .frame(height: 150)
                    HStack {
                        Spacer()
                            .frame(width: 180)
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
                            .frame(height: 60)
                        VStack {
                            ZStack (alignment: .leading){
                                if fpModel.emailTf.isEmpty{
                                    Text("PleaseEnterEmail")
                                        .font(.callout)
                                        .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                        .padding(.leading,20)
                                }
                                TextField("",text:$fpModel.emailTf)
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
                        }
                        Spacer()
                            .frame(height: 70)
                        HStack {
                            Spacer()
                                .frame(width: 25)
                            Button(action: {
                                Task {
                                    let result = await fpModel.forgotPassword()
                                    if result.isSuccess {
                                        goNextPage = true
                                    }else{
                                        self.displayErrorText(tag: result.errorTag, errorMsg: result.message)
                                    }
                                }
                                
                            }, label: {
                                Text("SendVerificationCode")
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
                    .navigationDestination(isPresented: $goNextPage) {
                        ForgotPwVerificationCodeView(email: fpModel.emailTf)
                    }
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
            }
            .toolbar(.hidden, for: .navigationBar) // 隱藏 NavigationBar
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
    
    // MARK: - 
    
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
    ForgotPasswordView()
}
