//
//  ForceUpdateView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/12/4.
//

import SwiftUI

struct ForceUpdateView: View {
    
    @Environment(\.horizontalSizeClass) var horizontalSizeClass
    var isIPad: Bool {
        horizontalSizeClass == .regular
    }
    let message: String
    let onUpdate: () -> Void
    
    var body: some View {
            ZStack {
                // 半透明背景
                Color.black.opacity(0.6)
                    .ignoresSafeArea()
                
                VStack(spacing: 20) {

                    HStack {
                        Text("請更新至最新版本")
                            .font(.title3)
                            .foregroundStyle(.white)
                        Spacer()
                    }
                    
                    
                    Rectangle()
                        .frame(height: 1)
                        .foregroundColor(Color(red: 65/255, green: 65/255, blue: 65/255))
                        .padding(.leading, 1)
                        .padding(.trailing, 1)
                    
                    HStack {
                        Text(message)
                            .foregroundColor(.white)
                            .font(.title3)
                        Spacer()
                    }
                    Spacer()
                        .frame(height: 5)
                    
                    Button(action: onUpdate) {
                        Text("立即更新")
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color(red: 96/255, green: 188/255, blue: 229/255),
                                        Color(red: 114/255, green: 83/255, blue: 199/255)
                                    ]),
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .cornerRadius(12)
                    }
                    .padding(.horizontal)
                }
                .padding(30)
                .background(grayColor)
                .cornerRadius(20)
                .shadow(radius: 20)
                .padding(isIPad ? 150 : 40)
            }
        }
}

#Preview {
    ForceUpdateView(message: "為確保功能正常運作，請您下載最新版本後繼續使用。", onUpdate: {})
}
