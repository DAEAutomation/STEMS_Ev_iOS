//
//  SettingViewModel.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/9/8.
//

import SwiftUI

class SettingViewModel: ObservableObject {
    
    @Published var userNameTf: String = ""
    
    @Published var mailTf: String = ""
    
    @Published var oldPwTf: String = ""
    @Published var newPwTf: String = ""
    @Published var confirmNewPwTf: String = ""
}
