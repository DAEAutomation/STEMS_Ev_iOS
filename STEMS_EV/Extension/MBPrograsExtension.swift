//
//  MBPrograsExtension.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/9/22.
//

import MBProgressHUD

extension MBProgressHUD {
    
    // 回傳這次開出來的 HUD，需要「只關自己這一個」時可以用 hud.hide(animated:)
    // （clearHUD 關的是畫面最上層那一個，多個 HUD 同時存在時可能關錯）
    @discardableResult
    class func showWait() -> MBProgressHUD {
        UIActivityIndicatorView.appearance(whenContainedInInstancesOf: [MBProgressHUD.self]).color = #colorLiteral(red: 1, green: 1, blue: 1, alpha: 1)
        
        let view = showToView()
        let hud = MBProgressHUD.showAdded(to: view, animated: true)
        hud.bezelView.layer.cornerRadius = 10.0
        hud.bezelView.color = #colorLiteral(red: 0.137254902, green: 0.2549019608, blue: 0.368627451, alpha: 1)
        hud.bezelView.style = .solidColor
        hud.removeFromSuperViewOnHide = true
        return hud
    }
    
    class func clearHUD() {
        DispatchQueue.main.async {
            let view = showToView()
            MBProgressHUD.hide(for: view, animated: true)
        }
    }
    
    class func showToView() -> UIView {
        // 獲取所有活躍的 UIWindowScene
        let windowScenes = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .filter { $0.activationState == .foregroundActive }
        
        // 尋找 key window
        for windowScene in windowScenes {
            if let keyWindow = windowScene.windows.first(where: { $0.isKeyWindow && $0.windowLevel == .normal }) {
                return keyWindow
            }
        }
        
        // 如果沒找到 key window，尋找任何 normal level 的 window
        for windowScene in windowScenes {
            if let normalWindow = windowScene.windows.first(where: { $0.windowLevel == .normal }) {
                return normalWindow
            }
        }
        
        // 最後備選方案：返回任何可用的 window
        if let fallbackWindow = windowScenes.first?.windows.first {
            return fallbackWindow
        }
        
        // 如果都找不到，創建一個預設的 UIView（這種情況很少見）
        return UIView()
    }
}
