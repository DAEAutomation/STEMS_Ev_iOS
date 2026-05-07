//
//  STEMS_EVApp.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/7/23.
//

import SwiftUI
import UserNotifications
import FirebaseCore
import FirebaseMessaging

@main
struct STEMS_EVApp: App {
    @StateObject private var session = SessionManager()
    @StateObject private var versionManager = VersionManager()
    @StateObject private var reservationFlag = ReservationFlagStore()
    
    @State private var showSplash = true
    // 建立 AppDelegate
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    var body: some Scene {
        WindowGroup {
            if showSplash {
                SplashScreenView()
                    .task {
                        // 同時執行兩個任務
                        async let versionCheck: () = versionManager.checkVersion()
                        async let authCheck: () = session.checkRefreshToken()
                        async let minDelay: () = Task.sleep(nanoseconds: 4_000_000_000)
                        
                        // 等待三者都完成
                        _ = try? await (versionCheck, authCheck, minDelay)
                        
                        // 啟動畫面結束後，如果已登入就初始化 MQTT
                        if session.isLoggedIn {
                            print("🚀 初始化 MQTT...")
                            MqttManager.shared.setupMQTT()
                        }
                        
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
                            .environmentObject(reservationFlag)
                    } else {
                        LoginView()
                            .environmentObject(session)
                            .environmentObject(reservationFlag)
                    }
                }
                .transition(.opacity)
                .onAppear {
                    requestNotificationPermission()
                }
                // ✅ 監聽登入狀態變化
                .onChange(of: session.isLoggedIn) { newValue in
                    handleAuthStateChange(isLoggedIn: newValue)
                }
                .overlay {
                    if versionManager.shouldForceUpdate {
                        // Alert 本體
                        ForceUpdateView(
                            message: versionManager.updateMessage,
                            onUpdate: {
                                openAppStore()
                            }
                        )
                        .transition(.opacity)
                        .zIndex(1) // 確保在最上層
                    }
                }
                .animation(.easeInOut, value: versionManager.shouldForceUpdate)
            }
            
        }
    }
    
    // AppDelegate 處理通知
    class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate, MessagingDelegate {
        
        func application(_ application: UIApplication,
                         didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
            
            
            
            // 初始化 Firebase
            FirebaseApp.configure()
            
            // 設定 Messaging delegate
            Messaging.messaging().delegate = self
            
            // 設定 delegate 註冊推播通知
            UNUserNotificationCenter.current().delegate = self
            
            // 請求推播權限
            let authOptions: UNAuthorizationOptions = [.alert, .badge, .sound]
            UNUserNotificationCenter.current().requestAuthorization(
                options: authOptions,
                completionHandler: { granted, error in
                    if granted {
                        print("推播權限已授予")
                    }
                }
            )
            
            // 註冊遠端推播 (這會觸發 didRegisterForRemoteNotificationsWithDeviceToken)
            application.registerForRemoteNotifications()
            
            return true
        }
        
        // 重要：當取得 APNS token 時，將它傳給 Firebase
        func application(_ application: UIApplication,
                         didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
            
            print("APNS token received")
            
            // 將 APNS token 設定給 Firebase Messaging
            Messaging.messaging().apnsToken = deviceToken
        }
        
        // 處理註冊失敗
        func application(_ application: UIApplication,
                         didFailToRegisterForRemoteNotificationsWithError error: Error) {
            print("Failed to register for remote notifications: \(error)")
        }
        
        // MARK: - MessagingDelegate
        
        func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
            print("FCM registration token: \(String(describing: fcmToken))")
            
            // 這裡可以將 token 發送到後端
            if let token = fcmToken {
                Task {
                    // 呼叫你的 sendFCMToken 方法
                }
            }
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
    
    // 處理登入狀態變化
    private func handleAuthStateChange(isLoggedIn: Bool) {
        if isLoggedIn {
            // ✅ 登入成功
            print("✅ 登入成功，初始化 MQTT")
            MqttManager.shared.setupMQTT()

        } else {
            // ❌ 登出
            print("⚠️ 登出，斷開 MQTT")
            MqttManager.shared.disconnect()
        }
    }
    
    private func openAppStore() {
        versionManager.shouldForceUpdate = false
        guard let appID = Bundle.main.infoDictionary?["APP_STORE_ID"] as? String,
              let url = URL(string: "itms-apps://itunes.apple.com/app/id\(appID)") else {
            return
        }
        UIApplication.shared.open(url)
    }
}
