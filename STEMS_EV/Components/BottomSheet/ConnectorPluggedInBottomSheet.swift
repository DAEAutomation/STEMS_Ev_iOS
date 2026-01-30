//
//  ConnectorPluggedInBottomSheet.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/1/22.
//

import SwiftUI

struct ConnectorPluggedInBottomSheet: View {
    
    var titleContent: String
    var oneBtnText: String
    var twoBtnText: String
    var oneBtnColor: Color
    var oneBtnAction: (() -> ())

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
            Image("PlugCharging")
            Spacer()
                .frame(height: 30)
            Text("請將充電槍插入充電孔")
                .font(.title2)
            Spacer()
                .frame(height: 35)
            Button(action: {
                oneBtnAction()
            }, label: {
                Text("NextStep")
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
    ConnectorPluggedInBottomSheet(titleContent: "xxx", oneBtnText: "", twoBtnText: "", oneBtnColor: Color.black, oneBtnAction: {})
}
