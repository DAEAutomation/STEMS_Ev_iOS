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
    func registerAccount(completion:@escaping(_ isSuccess:Bool, _ message:String)->Void) {
        if registerEmailTf.isEmpty {
            completion(false,"EmailNotEntered".localized())
        }else{
            MBProgressHUD.showWait()
            NetworkController.shared.accountRegister(email: registerEmailTf) { result, message in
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
    
    // 完成註冊userName及密碼
    func registerInfo(aEmail:String,completion:@escaping(_ isSuccess:Bool, _ message:String)->Void) {
        if userNameTf.isEmpty {
            completion(false,"UsernameNotEntered".localized())
        }else if pwTf.isEmpty {
            completion(false,"PasswordNotEntered".localized())
        }else if pwTf != confirmPwTf {
            completion(false,"PasswordIncorrect".localized())
        }else{
            MBProgressHUD.showWait()
            NetworkController.shared.signUpInfo(email: aEmail, userName: userNameTf, password: confirmPwTf) { result, message in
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
