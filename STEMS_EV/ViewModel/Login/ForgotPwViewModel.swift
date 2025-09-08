//
//  ForgotPwViewModel.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/9/8.
//

import SwiftUI

class ForgotPwViewModel: ObservableObject {

    @Published var emailTf: String = ""
    
    @Published var oneNumberTf: String = ""
    @Published var twoNumberTf: String = ""
    @Published var threeNumberTf: String = ""
    @Published var fourNumberTf: String = ""
    
    @Published var newPwTf: String = ""
    @Published var confirmNewPwTf: String = ""
    
    func forgotPw() {
        print(">>>\(emailTf)")
    }
    
    func verifyCode() {
        print(">>>\(oneNumberTf)\(twoNumberTf)\(threeNumberTf)\(fourNumberTf)")
    }
    
    func resetPwInfo() {
        print(">>>\(newPwTf)")
        print(">>>\(confirmNewPwTf)")
    }
}
