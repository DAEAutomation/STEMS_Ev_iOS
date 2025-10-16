//
//  STEMS_EVApp.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/7/23.
//

import SwiftUI
import UserNotifications

@main
struct STEMS_EVApp: App {
    @StateObject private var session = SessionManager()
    
    @State private var showSplash = true
    // 建立 AppDelegate
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    var body: some Scene {
        WindowGroup {
            if showSplash {
                SplashScreenView()
                    .task {
                        // 同時執行兩個任務
                        async let authCheck: () = session.checkRefreshToken()
                        async let minDelay: () = Task.sleep(nanoseconds: 4_000_000_000)
                        
                        // 等待兩者都完成
                        _ = try? await (authCheck, minDelay)
                        
                        // 然後才關閉啟動畫面
                        withAnimation(.easeOut(duration: 0.5)) {
                            showSplash = false
                        }
                    }
            } else {
                Group {
                    if session.isLoggedIn {
                        MainTabView()
                            .environmentObject(session)
                    } else {
                        LoginView()
                            .environmentObject(session)
                    }
                }
                .transition(.opacity)
                .onAppear {
                    requestNotificationPermission()
                }
            }
        }
    }
    
    // AppDelegate 處理通知
    class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
        
        func application(_ application: UIApplication,
                        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
            
            // 設定 delegate
            UNUserNotificationCenter.current().delegate = self
            
            return true
        }
        
        // 讓通知在前景顯示
        func userNotificationCenter(_ center: UNUserNotificationCenter,
                                   willPresent notification: UNNotification,
                                   withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
            
            print("🔔 前景通知觸發: \(notification.request.content.title)")
            
            // iOS 14+
            completionHandler([.banner, .sound, .badge])
        }
        
        // 點擊通知時
        func userNotificationCenter(_ center: UNUserNotificationCenter,
                                   didReceive response: UNNotificationResponse,
                                   withCompletionHandler completionHandler: @escaping () -> Void) {
            
            print("👆 使用者點擊通知")
            completionHandler()
        }
    }
    
    
    // 啟動時請求通知權限
    private func requestNotificationPermission() {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error = error {
                print("授權錯誤：\(error.localizedDescription)")
                return
            }
            
            if granted {
                print("使用者允許通知 ✅")
                DispatchQueue.main.async {
                    UIApplication.shared.registerForRemoteNotifications()
                }
            } else {
                print("使用者拒絕通知 ❌")
            }
        }
    }
}
