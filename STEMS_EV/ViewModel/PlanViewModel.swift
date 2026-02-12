//
//  PlanViewModel.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/2/10.
//

import SwiftUI
import MBProgressHUD

class PlanViewModel: ObservableObject {
    
    private let authManager = AuthenticationManager.shared
    
    // 方案資料取得
    @MainActor
    func planData() async -> (isSuccess: Bool, message: String, plansInfo: PlanInfo?) {
        
        guard let aEmail = authManager.getUserName() else {
            return (false, "請重新登入", nil)
        }
        MBProgressHUD.showWait()
        defer { MBProgressHUD.clearHUD() } // 確保函數結束時一定會執行
        do {
            // 等待網路請求完成
            let success = try await NetworkController.shared.fetchPlanData(email: aEmail)

            if success.result == true {
                return (true, "",success.data?.plan)
            } else {
                return (false, success.message ?? "未知錯誤",nil)
            }
            
        }catch {
            print("###\(error.localizedDescription)")
            return (false, error.localizedDescription,nil)
        }
    }
    
}
