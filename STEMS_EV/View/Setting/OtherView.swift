//
//  OtherView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/10/16.
//

import SwiftUI

struct OtherView: View {
    @StateObject private var sModel = SettingViewModel()
    @State private var isShowingBottomSheet = false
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
                    Text("Other")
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
                ScrollView {
                    Spacer()
                        .frame(height: 20)
                    LazyVStack {
                        ZStack {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(grayColorHalfOpacity)
                                .frame(height: 80)
                            HStack {
                                Spacer()
                                    .frame(width: 30)
                                Text("DeleteAccount")
                                    .foregroundStyle(Color(red: 245/255, green: 84/255, blue: 84/255))
                                    .font(.title3)
                                Spacer()

                            }
                            
                        }
                        .padding(EdgeInsets(top: 0, leading: 12, bottom: 0, trailing: 12))
                        .onTapGesture {
                            isShowingBottomSheet = true
                        }
                    }
                }
                
            }
            .onAppear {
                
                
            }
            BottomSheet(isShowing: $isShowingBottomSheet, content: AnyView(TextAndTwoBtnBottomSheet(titleContent: "ConfirmDeleteAccount".localized(), oneBtnText: "DeleteAccount", twoBtnText: "Cancel", oneBtnColor: Color(red: 245/255, green: 84/255, blue: 84/255), oneBtnAction: {
                Task {
                    let result = await sModel.deleteAccount()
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
                            showAlertViewMsg = "DeleteSuccess".localized()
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
                
            }, twoBtnAction: {
                isShowingBottomSheet.toggle()
            })), onDismiss: {})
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
    OtherView()
}
