//
//  VersionManager.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/12/4.
//

import SwiftUI

@MainActor
class VersionManager: ObservableObject {
    @Published var shouldForceUpdate = false
    @Published var updateMessage = ""
    
    func checkVersion() async {
        do {
            // 1. 獲取當前版本
            guard let currentVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String else {
                return
            }
            
            // 2. 從伺服器獲取版本資訊
            var getServerVer:String = ""
            let versionInfo = try await NetworkController.shared.serviceCheck()
            if versionInfo.result == true {
                getServerVer = versionInfo.data?.app_version ?? ""
            }
            
            // 3. 比較版本
            let result = currentVersion.compareVersion(to: getServerVer)
            if result == .orderedAscending {
                // 需要強制更新
                shouldForceUpdate = true
                updateMessage = "為確保功能正常運作，請您下載最新版本後繼續使用。"
            }
        } catch {
            print("版本檢查失敗: \(error)")
            // 版本檢查失敗時,可以選擇允許繼續使用或重試
        }
    }
    

    private func isVersionLower(_ version1: String, than version2: String) -> Bool {
        return version1.compare(version2, options: .numeric) == .orderedAscending
    }
    
}


