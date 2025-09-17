//
//  SettingView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/7/24.
//

import SwiftUI

struct SettingView: View {

    @State var isShowingBottomSheet = false
    @State private var goNextPageByName = false
    @State private var goNextPageByMail = false
    @State private var goNextPageByPw = false
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var session: SessionManager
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
                        
                        // <-----用戶ID----->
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
                                    Text("UserID")
                                        .font(.subheadline)
                                        .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255))
                                    Spacer()
                                        .frame(height: 10)
                                    Text("13093059")
                                        .foregroundStyle(Color.white)
                                        .font(.title3)
                                    Spacer()
                                        .frame(height: 15)
                                }
                                Spacer()
                            }
                        }
                        .padding(EdgeInsets(top: 0, leading: 5, bottom: 5, trailing: 5))

         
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
                                    Text("台科電")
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
                                    Text("dae@gmail.com")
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
                                goNextPageByMail = true
                            }
                        }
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
                                goNextPageByPw = true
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
                                    Text("")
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

                        //<-----推播----->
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
                                    Text("PushNotificationToggle")
                                        .font(.subheadline)
                                        .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255))
                                    Spacer()
                                        .frame(height: 10)
                                    Text("")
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
                                    .foregroundStyle(Color.red)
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
                ChangeNameView() // 跳轉至『變更名稱』頁面
            }
            .navigationDestination(isPresented: $goNextPageByMail) {
                ChangeMailView() // 跳轉至『變更信箱』頁面
            }
            .navigationDestination(isPresented: $goNextPageByPw) {
                ChangePwView() // 跳轉至『變更密碼』頁面
            }
           
            BottomSheet(isShowing: $isShowingBottomSheet, content: AnyView(TextAndTwoBtnBottomSheet(titleContent: "ConfirmLogout".localized(), oneBtnText: "Logout", twoBtnText: "Cancel", oneBtnColor: Color.red, oneBtnAction: {
                session.logout()
                onLogout?()
            }, twoBtnAction: {
                isShowingBottomSheet.toggle()
            })), onDismiss: {})
        }
        .toolbar(.hidden, for: .navigationBar) // 隱藏 NavigationBar
    }
}



#Preview {
    SettingView(dismissAction: {})
}
