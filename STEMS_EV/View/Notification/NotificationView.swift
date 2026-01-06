//
//  NotificationView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/10/9.
//

import SwiftUI

struct NotificationView: View {
    
    @StateObject private var nModel = NotificationViewModel()
    @State private var goNextDetailPage = false
    @State var isShowingBottomSheet = false
    @State private var notificationArray:[NotificationData] = []
    @State private var showAlertView: Bool = false
    @State private var showAlertViewMsg: String = ""
    @State private var notificationSubject: String = ""
    @State private var notificationContent: String = ""
    @EnvironmentObject var session: SessionManager
    private let authManager = AuthenticationManager.shared
    
    let showTabBar: (Bool) -> Void
    
    var body: some View {
        NavigationStack {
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
                VStack(alignment: .leading, spacing: 0) {
                    HStack {
                        Text("Notification")
                            .font(.largeTitle)
                            .foregroundStyle(.white)
                            .bold()
                        Spacer()
                    
                    }
                    .padding(.top, 52)
                    .padding(.horizontal)
  
                    ScrollView {
                        LazyVStack {
                            Spacer()
                                .frame(height: 30)
                            ForEach(0..<notificationArray.count, id: \.self) { index in
                                if notificationArray.count - 1 == index {
                                    //為了達到最後一則訊息不會被tab bar擋住，製作一筆空白資料，用黑色底
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 20)
                                            .fill(Color.black)
                                            .frame(height: 80)
                                    }
                                    .padding(EdgeInsets(top: 0, leading: 5, bottom: 5, trailing: 5))
                                    
                                }else{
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
                                                Text(formatISODate(notificationArray[index].timestamp ?? ""))
                                                    .font(.callout)
                                                    .foregroundStyle(Color.white)
                                                Spacer()
                                                    .frame(height: 10)
                                                Text(notificationArray[index].subject ?? "")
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
                                    .padding(EdgeInsets(top: 0, leading: 12, bottom: 5, trailing: 12))
                                    .onTapGesture {
                                        withAnimation {
                                            goNextDetailPage = true
                                            showTabBar(false)
                                            notificationSubject = notificationArray[index].subject ?? ""
                                            notificationContent = notificationArray[index].content ?? ""
                                        }
                                    }
                                }

                                
                            }
                            
                        }
                    }
                }
                .onAppear {
                    Task {
                        let result = await nModel.fetchNotification()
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
                            if result.isSuccess == true {
                                let count = result.NotificationData?.notifications?.count ?? 0
                                if count > 0 {
                                    notificationArray = result.NotificationData?.notifications ?? []
                                    //為了達到最後一則訊息不會被tab bar擋住，製作一筆空白資料
                                    notificationArray.append(NotificationData(id: -1, subject: "", content: "", type: -1, state: -1, timestamp: ""))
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
                .navigationDestination(isPresented: $goNextDetailPage) {
                    NotificationDetailView(subject: notificationSubject, content: notificationContent, dismissAction: {
                        showTabBar(true) //顯示TabBar
                    })
                }

                BottomSheet(isShowing: $isShowingBottomSheet, content: AnyView(ListBottomSheet(listDataArray: ["LastWeek".localized(),"LastMonth".localized(),"LastThreeMonths".localized()])), onDismiss: {
                    withAnimation {
                        showTabBar(true)
                    }
                })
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
    
    fileprivate func formatISODate(_ isoString: String) -> String {
        let isoFormatter = ISO8601DateFormatter()
        isoFormatter.formatOptions = [.withInternetDateTime]
        
        guard let date = isoFormatter.date(from: isoString) else {
            return ""
        }
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        dateFormatter.timeZone = .current
        
        return dateFormatter.string(from: date)
    }
}

#Preview {
    NotificationView { value in
        
    }
}
