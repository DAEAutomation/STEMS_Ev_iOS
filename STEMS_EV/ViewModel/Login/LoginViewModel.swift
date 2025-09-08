//
//  LoginViewModel.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/7/23.
//

import SwiftUI

class LoginViewModel: ObservableObject {
    @Published var accountTf: String = ""
    @Published var pwTf: String = ""
    @Published var showingAlert = false
    @Published var alertMessage: String = ""
    @Published var loginSuccess = false
    @Published var path: [String] = []
    @Published var canNavigate: Bool = false
    @Published var backLoginFlag: Bool = false
    @Published var forgotPw_Account: String = ""
}
