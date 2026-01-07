//
//  AlertLoadingView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/12/24.
//

import SwiftUI

struct AlertLoadingView: View {
    
    var alertMessage: String = ""
    var body: some View {

        ZStack {
            Color(red: 0/255, green: 0/255, blue: 0/255, opacity: 0.5)
                .ignoresSafeArea()
            VStack {
                Spacer()
                    .frame(height: 50)
                ProgressView()
                    .controlSize(.large)
                    .tint(.white)
                HStack {
                    Spacer()
                        .frame(width: 25)
                    Text(alertMessage)
                        .frame(maxWidth: .infinity)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.white)
                        .font(.title3)
                        .padding(.top,10)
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

#Preview {
    AlertLoadingView(alertMessage: "Alert Message")
}
