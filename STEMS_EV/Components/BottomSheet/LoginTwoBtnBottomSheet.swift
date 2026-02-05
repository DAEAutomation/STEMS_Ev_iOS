//
//  LoginTwoBtnBottomSheet.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/9/17.
//

import SwiftUI

struct LoginTwoBtnBottomSheet<Background: View>: View {
    
    @Binding var showSignIn: Bool
    @ViewBuilder let background: () -> Background   // ViewBuilder 參數
    var oneBtnText: String
    var twoBtnText: String
    var oneBtnAction: (() -> ())
    var twoBtnAction: (() -> ())
    var oneBtnSpacing: CGFloat
   

    var body: some View {
        VStack {
            Spacer()
                .frame(height: 50)
            Button(action: {
                oneBtnAction()
            }, label: {
                Text(oneBtnText.localized())
                    .frame(maxWidth: .infinity, maxHeight: 40)
                    .foregroundStyle(Color.white)
                    .background(background())
                    .padding(.leading,oneBtnSpacing)
                    .padding(.trailing,oneBtnSpacing)
            })
            Spacer()
                .frame(height: 30)
            Button(action: {
                twoBtnAction()
                showSignIn = true
            }, label: {
                Text(twoBtnText.localized())
                    .frame(maxWidth: .infinity)
                    .foregroundStyle(Color.white)
                    .underline()
                    
            })
            Spacer()
                .frame(height: 30)
        }
        .background(grayColor)
    }
}

#Preview {
    LoginTwoBtnBottomSheet(showSignIn: .constant(true),background: {}, oneBtnText: "關機", twoBtnText: "取消", oneBtnAction: {}, twoBtnAction: {}, oneBtnSpacing: 30)

}
