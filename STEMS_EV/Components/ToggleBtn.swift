//
//  ToggleBtn.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/8/7.
//

import SwiftUI

struct ToggleBtn: View {
    
    @Binding var isDarkMode: Bool
    @State var leftName: String
    @State var rightName : String
    
    let width: CGFloat
        let height: CGFloat
        let sliderInsetRatio: CGFloat  // 例如：0.9 就是高度 * 90%

        var body: some View {
            let toggleWidth = width / 2
            let toggleHeight = height * sliderInsetRatio
            let offsetX = isDarkMode
                        ? (toggleWidth / 4)  // right
                        : -(toggleWidth / 4) // left

            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.blue)
                    .overlay(
                        Capsule()
                            .stroke(isDarkMode ? Color.gray : Color.black, lineWidth: 2)
                    )
                    .frame(width: width, height: height)

                // 滑塊
                Capsule()
                    .fill(Color.yellow)
                    .frame(width: toggleWidth, height: toggleHeight)
                    .offset(x: offsetX)
                    
                    .animation(.easeOut(duration: 0.3), value: isDarkMode)

                // 文字選項
                HStack(spacing: 0) {
                    Text(leftName)
                        .frame(width: toggleWidth, height: toggleHeight)
                        .foregroundColor(isDarkMode ? .white : .black)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            withAnimation {
                                isDarkMode = false
                            }
                        }

                    Text(rightName)
                        .frame(width: toggleWidth, height: toggleHeight)
                        .foregroundColor(isDarkMode ? .black : .white)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            withAnimation {
                                isDarkMode = true
                            }
                        }
                }
                .frame(width: width, height: height)
                .clipShape(Capsule())
            }
        }
}

#Preview {
    ToggleBtn(isDarkMode : .constant(false),leftName: "Light", rightName: "Dark",width: 300,
              height: 70,
              sliderInsetRatio: 0.85) // 滑塊高度 = 70 * 0.85 = 59.5)
}
