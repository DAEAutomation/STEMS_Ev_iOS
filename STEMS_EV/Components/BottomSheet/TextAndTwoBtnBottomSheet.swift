//
//  TextAndTwoBtnBottomSheet.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/8/4.
//

import SwiftUI

struct TextAndTwoBtnBottomSheet: View {
    
    var titleContent: String
    var oneBtnText: String
    var twoBtnText: String
    var oneBtnColor: Color
    var oneBtnAction: (() -> ())
    var twoBtnAction: (() -> ())

    var body: some View {
        VStack {
            HStack {
                Text(titleContent)
                    .foregroundStyle(.white)
                    .font(.title3)
                Spacer()
            }
            .padding(.top,30)
            .padding(.leading,30)
            Spacer()
                .frame(height: 24)
            Rectangle()
                .frame(height: 1)
                .foregroundColor(Color(red: 65/255, green: 65/255, blue: 65/255))
                .padding(.leading, 16)
                .padding(.trailing, 16)
            Spacer()
                .frame(height: 30)
            Button(action: {
                oneBtnAction()
            }, label: {
                Text(oneBtnText.localized())
                    .frame(maxWidth: .infinity, maxHeight: 40)
                    .foregroundStyle(Color.white)
                    .background(
                        oneBtnColor,
                        in: RoundedRectangle(
                            cornerRadius: 7,
                            style: .continuous
                        )
                    )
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
    TextAndTwoBtnBottomSheet(titleContent: "是否關閉充電樁？", oneBtnText: "關機", twoBtnText: "取消", oneBtnColor: Color.red,oneBtnAction: {}, twoBtnAction: {})
}
