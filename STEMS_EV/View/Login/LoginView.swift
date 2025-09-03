//
//  LoginView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/7/23.
//

import SwiftUI

struct LoginView: View {
    @State var isShowingBottomSheet = false
    @State private var showSignInFullScreenPage = false
    @State private var showRegisterFullScreenPage = false
    @State private var presentingModal_login = false
    
    var body: some View {
        
        ZStack {
            Color.black
                .ignoresSafeArea()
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
                        showRegisterFullScreenPage = true
                        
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
            
            BottomSheet(isShowing: $isShowingBottomSheet, content: AnyView(TwoBtnBottomSheet(background: {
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
                presentingModal_login = true
                isShowingBottomSheet = false
            }, twoBtnAction: {
                showSignInFullScreenPage = true
            })), onDismiss: {})
            .fullScreenCover(isPresented: $presentingModal_login, content: {
                
                MainTabView()
            })
            
            if showSignInFullScreenPage {
                SignInView(loginOrRegister: false)
                    .transition(.move(edge: .trailing))
                    .zIndex(1) // 確保在上層
            }
            if showRegisterFullScreenPage {
                SignInView(loginOrRegister: true)
                    .transition(.move(edge: .trailing))
                    .zIndex(1) // 確保在上層
            }
        }
    }
    
}

#Preview {
    LoginView()
}
