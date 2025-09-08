//
//  SignUpViewModel.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/9/4.
//

import SwiftUI

class SignUpViewModel: ObservableObject {
    
    @Published var registerEmailTf: String = ""
    
    @Published var oneNumberTf: String = ""
    @Published var twoNumberTf: String = ""
    @Published var threeNumberTf: String = ""
    @Published var fourNumberTf: String = ""
    
    @Published var userNameTf: String = ""
    @Published var pwTf: String = ""
    @Published var confirmPwTf: String = ""
    
    
    func verifyCode() {
        print(">>>\(oneNumberTf)\(twoNumberTf)\(threeNumberTf)\(fourNumberTf)")
    }
    
    func registerInfo() {
        print(">>>\(userNameTf)")
        print(">>>\(pwTf)")
        print(">>>\(userNameTf)")
    }
    
}
