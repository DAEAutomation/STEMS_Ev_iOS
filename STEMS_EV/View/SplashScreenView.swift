//
//  SplashScreenView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/10/3.
//

import SwiftUI

struct SplashScreenView: View {
    var body: some View {
        ZStack {

            // 漸層背景層
            LinearGradient(
                gradient: Gradient(colors: [Color(red: 123/255, green: 88/255, blue: 219/255), Color(red: 123/255, green: 53/255, blue: 127/255)]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea() // 如果想要延伸到安全區域外
            
            // 左上角圈圈浮水印
            VStack {
                HStack {
                    
                    Image("fullCircle")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 200) // 調整大小
                        .padding(.top, 0)
                        .padding(.leading, -80)
                    Spacer()
                }
                Spacer()
            }
            //中間圈圈浮水印
            VStack {
                Spacer()
                    .frame(height: 120)
                HStack {
                    Spacer()
                    Image("fullCircle")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 200) // 調整大小
                        .padding(.top, 0)
                        .padding(.trailing, -45)
                   
                }
            }
            // 左上角圈圈浮水印
            VStack {
                Spacer()
                HStack {
                    Image("fullCircle")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 180) // 調整大小
                        .padding(.top, 0)
                        .padding(.leading, -100)
                    Spacer()
                }
                
            }
            VStack {
                Image("STEMSev_logo_1")
                Spacer()
                    .frame(height: 100)
           
            }
            
            VStack {
                Image("DAE_logo_3")
                Text("Copyright© 2025 DAE instrument CO., Ltd. All rights reserved")
                    .foregroundStyle(.white)
                    .font(.caption)
            }.frame(maxHeight: .infinity, alignment: .bottom)
            
        }
        
    }
}

#Preview {
    SplashScreenView()
}
