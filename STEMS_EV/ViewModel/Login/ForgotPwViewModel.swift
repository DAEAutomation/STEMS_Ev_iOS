//
//  ForgotPwViewModel.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/9/8.
//

import SwiftUI
import MBProgressHUD

class ForgotPwViewModel: ObservableObject {

    @Published var emailTf: String = ""
    
    @Published var oneNumberTf: String = ""
    @Published var twoNumberTf: String = ""
    @Published var threeNumberTf: String = ""
    @Published var fourNumberTf: String = ""
    
    @Published var newPwTf: String = ""
    @Published var confirmNewPwTf: String = ""
    

    // 忘記密碼
    @MainActor
    func forgotPassword() async -> (isSuccess: Bool, message: String) {
        if emailTf.isEmpty {
            return(false,"EmailNotEntered".localized())
        }else{
            MBProgressHUD.showWait()
            defer { MBProgressHUD.clearHUD() } // 確保函數結束時一定會執行
            do {
                // 等待網路請求完成
                let success = try await NetworkController.shared.accountPasswordForgot(email: emailTf)

                if success.result == true {
                    return (true, "")
                } else {
                    return (false, success.message ?? "未知錯誤")
                }
                
            }catch {
                return (false, error.localizedDescription)
            }
        }
    }
    
    // 驗證碼驗證
    @MainActor
    func verifyCode(mParameter:String, aEmail:String) async -> (isSuccess: Bool, message: String) {
        let code:String = "\(oneNumberTf)\(twoNumberTf)\(threeNumberTf)\(fourNumberTf)"
        if code.count < 4 {
            return(false,"VerificationCodeNotEntered".localized())
        }else{
            MBProgressHUD.showWait()
            defer { MBProgressHUD.clearHUD() } // 確保函數結束時一定會執行
            do {
                // 等待網路請求完成
                let success = try await NetworkController.shared.accountVerification(mParameter: mParameter, email: aEmail, code: code)

                if success.result == true {
                    return (true, "")
                } else {
                    return (false, success.message ?? "未知錯誤")
                }
                
            }catch {
                return (false, error.localizedDescription)
            }
        }
    }
    
    // 重新發送驗證碼
    @MainActor
    func reSendVerifyCode(mParameter:String, aEmail:String) async -> (isSuccess: Bool, message: String) {
        MBProgressHUD.showWait()
        defer { MBProgressHUD.clearHUD() } // 確保函數結束時一定會執行
        do {
            // 等待網路請求完成
            let success = try await NetworkController.shared.reSendVerification(mParameter: mParameter, email: aEmail)
            if success.result == true {
                return (true, "")
            } else {
                return (false, success.message ?? "未知錯誤")
            }
            
        }catch {
            return (false, error.localizedDescription)
        }
    }
    
    // 完成忘記密碼
    @MainActor
    func resetPasswordInfo(aEmail:String) async -> (isSuccess: Bool, message: String, errorTag: Int) {
        if newPwTf.isEmpty {
            return(false,"NewPasswordNotEntered".localized(),1)
        }else if newPwTf.count < 8 || newPwTf.count > 20 {
            return(false,"PasswordRule".localized(),1)
        }else if confirmNewPwTf.isEmpty {
            return(false,"ReenterNewPasswordNotEntered".localized(),2)
        }else{
            if !validateInput(newPwTf) {
                return(false,"PasswordRule".localized(),1)
            }else if newPwTf != confirmNewPwTf {
                return(false,"PasswordsDoNotMatch".localized(),2)
            }else{
                MBProgressHUD.showWait()
                defer { MBProgressHUD.clearHUD() } // 確保函數結束時一定會執行
                do {
                    // 等待網路請求完成
                    let success = try await NetworkController.shared.resetPasswordInfo(email: aEmail, password: confirmNewPwTf)
                    if success.result == true {
                        return (true, "",0)
                    } else {
                        return (false, success.message ?? "未知錯誤",0)
                    }
                    
                }catch {
                    return (false, error.localizedDescription,0)
                }
            }
        }
    }
    
    fileprivate func validateInput(_ text: String) -> Bool {
        // 使用單一正則表達式（較複雜但一次完成）
        let pattern = "^(?=.*[A-Z])(?=.*[a-z])(?=.*[0-9]).+$"
        return text.range(of: pattern, options: .regularExpression) != nil
    }
}
