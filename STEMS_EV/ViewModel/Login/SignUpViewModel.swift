//
//  SignUpViewModel.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/9/4.
//

import SwiftUI
import MBProgressHUD

class SignUpViewModel: ObservableObject {
    
    @Published var registerEmailTf: String = ""
    
    @Published var oneNumberTf: String = ""
    @Published var twoNumberTf: String = ""
    @Published var threeNumberTf: String = ""
    @Published var fourNumberTf: String = ""
    
    @Published var userNameTf: String = ""
    @Published var pwTf: String = ""
    @Published var confirmPwTf: String = ""
    
    // 註冊帳號
    @MainActor
    func registerAccount() async -> (isSuccess: Bool, message: String) {
        if registerEmailTf.isEmpty {
            return(false,"EmailNotEntered".localized())
        }else{
            MBProgressHUD.showWait()
            defer { MBProgressHUD.clearHUD() } // 確保函數結束時一定會執行
            do {
                // 等待網路請求完成
                let success = try await NetworkController.shared.accountRegister(email: registerEmailTf)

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
    
    // 完成註冊userName及密碼
    @MainActor
    func registerInfo(aEmail:String) async -> (isSuccess: Bool, message: String, errorTag: Int) {
        if userNameTf.isEmpty {
            return(false,"UsernameNotEntered".localized(),1)
        }else if userNameTf.count > 20 {
            return(false,"UsernameMax20Chars".localized(),1)
        }else if pwTf.isEmpty {
            return(false,"PasswordNotEntered".localized(),2)
        }else if pwTf.count < 8 || pwTf.count > 20 {
            return(false,"PasswordRule".localized(),2)
        }else if confirmPwTf.isEmpty {
            return(false,"PasswordNotEntered".localized(),3)
        }else{
            if !validateInput(pwTf) {
                return(false,"PasswordRule".localized(),2)
            }else if pwTf != confirmPwTf {
                return(false,"PasswordsDoNotMatch".localized(),3)
            }else{
                MBProgressHUD.showWait()
                defer { MBProgressHUD.clearHUD() } // 確保函數結束時一定會執行
                do {
                    // 等待網路請求完成
                    let success = try await NetworkController.shared.signUpInfo(email: aEmail, userName: userNameTf, password: confirmPwTf)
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
