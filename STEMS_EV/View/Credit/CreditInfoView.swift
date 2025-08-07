//
//  CreditInfoView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/7/24.
//

import SwiftUI

struct CreditInfoView: View {
    var body: some View {
        VStack {
            Text("Hello, world!")
            Text("SwiftUI 背景色示範")
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity) // 撐滿整個畫面
        .background(Color.yellow) // 改背景色
        
    }
    
}

#Preview {
    CreditInfoView()
}
