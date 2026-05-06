//
//  ReservationPolicyBottomSheet.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/2/11.
//

import SwiftUI

struct ReservationPolicyBottomSheet: View {
    
    var oneBtnAction: (() -> ())
    var cancelGraceMinutes: Int = 0
    var noShowWaitMinutes: Int = 0

    var body: some View {
        VStack {
            HStack {
                Text("ReservationPolicy")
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
            HStack {
                Text("·")
                    .font(.title3)
                    .frame(width: 10,alignment: .leading)
                Text("開始前 \(cancelGraceMinutes) 分鐘內可免費取消")
                    .font(.title3)
                Spacer()
            }
            .padding(.leading,30)
            .padding(.bottom,5)
            
            HStack (alignment: .top){
                Text("·")
                    .font(.title3)
                    .frame(width: 10,alignment: .leading)
                Text("請在預約開始後 \(noShowWaitMinutes) 分鐘內開始充電，否則預約將自動失效")
                    .font(.title3)
                Spacer()
            }
            .padding(.leading,30)
            .padding(.bottom,5)
            
            HStack {
                Text("·")
                    .font(.title3)
                    .frame(width: 10,alignment: .leading)
                Text("未報到將計入每月違規次數")
                    .font(.title3)
                Spacer()
            }
            .padding(.leading,30)
            .padding(.bottom,10)
            
            Spacer()
                .frame(height: 35)
            Button(action: {
                oneBtnAction()
            }, label: {
                Text("Confirm")
                    .frame(maxWidth: .infinity)
                    .frame(height: 40)
                    .foregroundStyle(Color.white)
                
                    .background(
                        Gradient(colors: [Color(red: 96/255, green: 188/255, blue: 229/255), Color(red: 114/255, green: 83/255, blue: 199/255)]),
                        in: RoundedRectangle(
                            cornerRadius: 7,
                            style: .continuous
                        )
                    )
                    .padding(.leading,12)
                    .padding(.trailing,12)
                    .cornerRadius(30)
            })
            Spacer()
                .frame(height: 30)
            
            Spacer()
                .frame(height: 30)
        }
        .background(grayColor)
    }
}

#Preview {
    ReservationPolicyBottomSheet(oneBtnAction: {})
}
