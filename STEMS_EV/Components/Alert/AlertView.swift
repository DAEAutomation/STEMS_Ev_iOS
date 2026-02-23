//
//  AlertView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/9/22.
//

import SwiftUI

struct AlertView: View {
    
    var alertMessage: String = ""
    var body: some View {

        ZStack {
            Color(red: 0/255, green: 0/255, blue: 0/255, opacity: 0.5)
                .ignoresSafeArea()
            VStack {
                Spacer()
                    .frame(height: 50)
                
                HStack {
                    Spacer()
                        .frame(width: 25)
                    Text(alertMessage)
                        .frame(maxWidth: .infinity)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.white)
                        .font(.title3)
                    Spacer()
                        .frame(width: 25)
                }
                
                Spacer()
                    .frame(height: 50)
            }
            .background(Color(red: 84/255, green: 71/255, blue: 182/255))
            .cornerRadius(30)
            .padding(.leading,50)
            .padding(.trailing,50)
        }
    }
}

struct AlertView_iPad: View {
    
    var alertMessage: String = ""
    var body: some View {

        ZStack {
            Color(red: 0/255, green: 0/255, blue: 0/255, opacity: 0.5)
                .ignoresSafeArea()
            VStack {
                Spacer()
                    .frame(height: 70)
                
                HStack {
                    Spacer()
                        .frame(width: 25)
                    Text(alertMessage)
                        .frame(maxWidth: .infinity)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.white)
                        .font(.title3)
                    Spacer()
                        .frame(width: 25)
                }
                
                Spacer()
                    .frame(height: 70)
            }
            .background(Color(red: 84/255, green: 71/255, blue: 182/255))
            .cornerRadius(30)
            .padding(.leading,250)
            .padding(.trailing,250)
        }
    }
}

#Preview {
    AlertView_iPad(alertMessage: "驗證碼已寄到信箱，請立即輸入驗證碼")
}
