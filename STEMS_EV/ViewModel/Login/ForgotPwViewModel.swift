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
    func forgotPassword(completion:@escaping(_ isSuccess:Bool, _ message:String)->Void) {
        if emailTf.isEmpty {
            completion(false,"EmailNotEntered".localized())
        }else{
            MBProgressHUD.showWait()
            NetworkController.shared.accountPasswordForgot(email: emailTf) { result, message in
                if result == true {
                    MBProgressHUD.clearHUD()
                    completion(true,"")
                }else{
                    MBProgressHUD.clearHUD()
                    completion(false,message ?? "")
                }
            }
        }
    }
    
    // 驗證碼驗證
    func verifyCode(mParameter:String, aEmail:String, completion:@escaping(_ isSuccess:Bool, _ message:String)->Void) {
        let code:String = "\(oneNumberTf)\(twoNumberTf)\(threeNumberTf)\(fourNumberTf)"
        if code.count < 4 {
            completion(false,"VerificationCodeNotEntered".localized())
        }else{
            MBProgressHUD.showWait()
            NetworkController.shared.accountVerification(mParameter: mParameter, email: aEmail, code: code) { result, message in
                if result == true {
                    MBProgressHUD.clearHUD()
                    completion(true,"")
                }else{
                    MBProgressHUD.clearHUD()
                    completion(false,message ?? "")
                }
            }
        }
    }
    
    // 重新發送驗證碼
    func reSendVerifyCode(mParameter:String, aEmail:String, completion:@escaping(_ isSuccess:Bool, _ message:String)->Void) {
        MBProgressHUD.showWait()
        NetworkController.shared.reSendVerification(mParameter: mParameter, email: aEmail) { result, message in
            if result == true {
                MBProgressHUD.clearHUD()
                completion(true,"")
            }else{
                MBProgressHUD.clearHUD()
                completion(false,message ?? "")
            }
        }
    }
    
    // 完成忘記密碼
    func resetPasswordInfo(aEmail:String,completion:@escaping(_ isSuccess:Bool, _ message:String)->Void) {
        if newPwTf.isEmpty {
            completion(false,"NewPasswordNotEntered".localized())
        }else if confirmNewPwTf.isEmpty {
            completion(false,"PasswordIncorrect".localized())
        }else if newPwTf != confirmNewPwTf {
            completion(false,"PasswordIncorrect".localized())
        }else{
            NetworkController.shared.resetPasswordInfo(email: aEmail, password: confirmNewPwTf) { result, message in
                if result == true {
                    MBProgressHUD.clearHUD()
                    completion(true,"")
                }else{
                    MBProgressHUD.clearHUD()
                    completion(false,message ?? "")
                }
            }
        }
    }
}
