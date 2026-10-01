//
//  BlacklistCheckInfoBottomSheet.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/9/30.
//

import SwiftUI

struct BlacklistCheckInfoBottomSheet: View {
    
    var contentText: String?
    var contentType: String?
    
    var body: some View {
        VStack {
            HStack {
                Text("帳號暫時無法預約與充電")
                    .foregroundStyle(.white)
                    .font(.subheadline)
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
            Image("Warning")
            Spacer()
                .frame(height: 30)
            
            //管理者封鎖
            if contentType == "manual" {
                Text("*限制使用時段：")
                    .font(.title2)
                Spacer()
                    .frame(height: 20)
                HStack {
                    Text(contentText ?? "")
                        .font(.title2)
                    Text("後解除")
                        .font(.title2)
                }
            }else if contentType == "auto_no_show" {
                Text(contentText ?? "")
                    .font(.title2)
            }
            
            
            Spacer()
                .frame(height: 30)
            HStack {
                Text("因您在管理員設定期間內，累積超過允許的「未到次數」，帳號已被暫時限制使用，限制將於時間到後自動解除。")
                    .font(.subheadline)
            }
            .padding(.leading,50)
            .padding(.trailing,50)
            
            Spacer()
                .frame(height: 35)

  
        }
        .background(grayColor)
    }
}

#Preview {
    BlacklistCheckInfoBottomSheet()
}
