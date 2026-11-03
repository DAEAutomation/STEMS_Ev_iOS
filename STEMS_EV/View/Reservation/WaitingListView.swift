//
//  WaitingListView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/1/22.
//

import SwiftUI

struct WaitingListView: View {
    @StateObject private var rModel = ReservationViewModel()
    @State private var isWaitCancelBottomSheet = false
    
    @State private var showAlertView: Bool = false
    @State private var showAlertViewMsg: String = ""
    
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var session: SessionManager
    private let authManager = AuthenticationManager.shared
    var waitlistData: WaitlistData?
    var dismissAction: () -> Void
    
    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [.black, Color(red: 29/255, green: 29/255, blue: 29/255)]),
                startPoint: .top,
                endPoint: .bottom
            )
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
                
                ZStack {
                    Text("候補隊伍")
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
                Spacer()
                    .frame(height: 30)
                ZStack {
                    RoundedRectangle(cornerRadius: 30)
                        .fill(grayColorHalfOpacity)
                        .frame(height: 150)
                    VStack {
                        Text(waitlistData?.date ?? "")
                            .foregroundStyle(Color.white)
                        Spacer()
                            .frame(height: 15)
                        Text("\(waitlistData?.start_time ?? "") 開始候補")
                            .font(.title)
                            .foregroundStyle(Color.white)
                        Spacer()
                            .frame(height: 15)
                        Text("候補結束時間：\(waitlistData?.end_time ?? "")")
                            .font(.callout)
                            .foregroundStyle(Color(red: 114/255, green: 198/255, blue: 235/255))
                    }
                }
                .padding(EdgeInsets(top: 0, leading: 12, bottom: 15, trailing: 12))
                .onTapGesture {
                    withAnimation {
                       
                       
                    }
                }
                
                ZStack {
                    RoundedRectangle(cornerRadius: 30)
                        .fill(grayColorHalfOpacity)
                        .frame(height: 210)
                    VStack {
                        HStack {
                            Text("充電位置")
                                .font(.callout)
                                .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                            Spacer()
                        }
                        .padding(.top,5)
                        .padding(.leading,20)
                        HStack {
                            Text("\(waitlistData?.site_name ?? "") \(waitlistData?.space_name ?? "")")
                                .font(.title3)
                                .foregroundStyle(Color.white)
                            Spacer()
                        }
                        .padding(.top,5)
                        .padding(.leading,20)
                        
                        Rectangle()
                            .frame(height: 1)
                            .foregroundColor(Color(red: 58/255, green: 58/255, blue: 58/255))
                        
                        HStack {
                            Text("您前方的候補人數")
                                .font(.callout)
                                .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                            Spacer()
                        }
                        .padding(.top,5)
                        .padding(.leading,20)
                        HStack (alignment: .lastTextBaseline){
                            Text(String(waitlistData?.ahead_count ?? 0))
                                .font(.largeTitle)
                                .foregroundStyle(Color.white)
                            Text("人")
                                .font(.body)
                                .foregroundStyle(Color.white)
                            Spacer()
                        }
                        .padding(.top,5)
                        .padding(.leading,20)
                        
                    }
                }
                .padding(EdgeInsets(top: 0, leading: 12, bottom: 5, trailing: 12))
                .onTapGesture {
                    withAnimation {
                       
                       
                    }
                }
                
                HStack {
                    Text("候補規則")
                        .font(.callout)
                        .foregroundStyle(Color.white)
                    Spacer()
                }
                .padding(.leading,20)
                .padding(.bottom,3)
                
                HStack {
                    Text("·加入候補後，需先將充電槍插入車輛，方具備資格")
                        .font(.caption)
                        .foregroundStyle(Color.white)
                    Spacer()
                }
                .padding(.leading,20)
                .padding(.bottom,2)
                
                HStack {
                    Text("·輪到您時起算 1 分鐘內仍未完成插槍，系統將自動過號並讓位給下一位候補用戶")
                        .font(.caption)
                        .foregroundStyle(Color.white)
                    Spacer()
                }
                .padding(.leading,20)
                .padding(.bottom,2)
                
                HStack {
                    Text("·候補期間可隨時取消")
                        .font(.caption)
                        .foregroundStyle(Color.white)
                    Spacer()
                }
                .padding(.leading,20)
                
                Button(action: {
                    isWaitCancelBottomSheet = true
                }, label: {
                    Text("取消候補")
                        .frame(maxWidth: .infinity)
                        .frame(height: 40)
                        .foregroundStyle(Color.white)
                    
                        .background(
                            Gradient(colors: [Color(red: 238/255, green: 103/255, blue: 103/255), Color(red: 228/255, green: 83/255, blue: 83/255)]),
                            in: RoundedRectangle(
                                cornerRadius: 7,
                                style: .continuous
                            )
                        )
                        .padding(.leading,12)
                        .padding(.trailing,12)
                        .cornerRadius(30)
                })
                .padding(.top,25)
                
                Spacer()
            }
            
            //取消後補
            BottomSheet(isShowing: $isWaitCancelBottomSheet, content: AnyView(TextAndTwoBtnBottomSheet(titleContent: "確認取消以下車位候補？\n\(waitlistData?.space_name ?? "")\n\(waitlistData?.date ?? "") \(waitlistData?.start_time ?? "")-\(waitlistData?.end_time ?? "")", oneBtnText: "取消後補", twoBtnText: "Back", oneBtnColor: Color(red: 245/255, green: 84/255, blue: 84/255), oneBtnAction: {
                waitlistCancelData(waitlistId: waitlistData?.waitlist_id ?? 0)
            }, twoBtnAction: {
                isWaitCancelBottomSheet.toggle()
            })), onDismiss: {})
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
        .toolbar(.hidden, for: .navigationBar) // 隱藏 NavigationBar
    }
    
    //MARK: - Assistant Methods

    fileprivate func waitlistCancelData(waitlistId: Int) {
        Task {
            // <-----候補取消----->
            let waitlistCancelResult = await rModel.fetchWaitlistCancel(aWaitlistId: waitlistId)
            if waitlistCancelResult.isLogout {
                // true -> Refresh Token 過期 -> 重新登入
                let aRtoken = authManager.getRefreshToken() ?? ""
                let aEmail = authManager.getUserName() ?? ""
                _ = await TokenManager.shared.performLogout(rToken: aRtoken, aEmail: aEmail)
                showAlertView = true
                showAlertViewMsg = waitlistCancelResult.message
                // 1.5秒後自動關閉
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    withAnimation {
                        showAlertView = false
                        session.logout()
                    }
                }
            }else{
                if waitlistCancelResult.isSuccess == true {
                    showAlertView = true
                    showAlertViewMsg = waitlistCancelResult.waitlistCancelData?.message ?? ""
                    // 1.5秒後自動關閉
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        withAnimation {
                            isWaitCancelBottomSheet = false
                            showAlertView = false
                            dismiss()
                        }
                    }
                }else{
                    showAlertView = true
                    showAlertViewMsg = waitlistCancelResult.message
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
}

#Preview {
    WaitingListView(dismissAction: {})
}
