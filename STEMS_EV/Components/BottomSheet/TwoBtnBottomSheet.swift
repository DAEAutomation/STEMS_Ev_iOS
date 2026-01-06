//
//  TwoBtnBottomSheet.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/9/2.
//

import SwiftUI

struct TwoBtnBottomSheet<Background: View>: View {
    
    @ViewBuilder let background: () -> Background   // ViewBuilder 參數
    var oneBtnText: String
    var twoBtnText: String
    var oneBtnAction: (() -> ())
    var twoBtnAction: (() -> ())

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
                    .padding(.leading,30)
                    .padding(.trailing,30)
            })
            Spacer()
                .frame(height: 30)
            Button(action: {
                twoBtnAction()
            }, label: {
                Text(twoBtnText.localized())
                    .frame(maxWidth: 100, maxHeight: 40)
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
    TwoBtnBottomSheet(background: {}, oneBtnText: "關機", twoBtnText: "取消", oneBtnAction: {}, twoBtnAction: {})
}
