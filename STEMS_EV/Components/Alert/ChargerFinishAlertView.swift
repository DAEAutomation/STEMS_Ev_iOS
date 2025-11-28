//
//  ChargerFinishAlertView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/11/27.
//

import SwiftUI

struct ChargerFinishAlertView: View {
    
    var finishDateTime: String = ""
    var totalDuration: String = ""
    var powerConsumption: String = ""
    var averagePower: String = ""
    var deductedAmount: String = ""
    var backAction:(() -> Void)?
    
    var body: some View {
        ZStack {
            Color(red: 0/255, green: 0/255, blue: 0/255, opacity: 0.5)
                .ignoresSafeArea()
            VStack {
                Spacer()
                    .frame(height: 30)
                Image("ip100")
                Spacer()
                    .frame(height: 20)
                HStack {
                    Spacer()
                        .frame(width: 25)
                    Text(finishDateTime)
                        .frame(maxWidth: .infinity)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(Color(red: 84/255, green: 71/255, blue: 182/255))
                        .font(.subheadline)
                    Spacer()
                        .frame(width: 25)
                }
                Spacer()
                    .frame(height: 15)
                HStack {
                    Spacer()
                        .frame(width: 25)
                    Text("充電完成")
                        .frame(maxWidth: .infinity)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.black)
                        .font(.largeTitle)
                    Spacer()
                        .frame(width: 25)
                }
                
                Rectangle()
                    .frame(height: 1)
                    .foregroundColor(Color(red: 201/255, green: 201/255, blue: 201/255))
                    .padding(.leading, 32)
                    .padding(.trailing, 32)
                Spacer()
                    .frame(height: 30)
                
                HStack {
                    Spacer()
                        .frame(width: 30)
                    Text("累計時間")
                        .multilineTextAlignment(.leading)
                        .foregroundStyle(.black)
                        .font(.body)
                    Spacer()
                    Text(totalDuration)
                        .multilineTextAlignment(.trailing)
                        .foregroundStyle(.black)
                        .font(.body)
                    Spacer()
                        .frame(width: 30)
                }
                Spacer()
                    .frame(height: 30)
                HStack {
                    Spacer()
                        .frame(width: 30)
                    Text("用電度數")
                        .multilineTextAlignment(.leading)
                        .foregroundStyle(.black)
                        .font(.body)
                    Spacer()
                    Text(powerConsumption)
                        .multilineTextAlignment(.trailing)
                        .foregroundStyle(.black)
                        .font(.body)
                    Text("ElectricityUnit")
                        .multilineTextAlignment(.trailing)
                        .foregroundStyle(.black)
                        .font(.body)
                    Spacer()
                        .frame(width: 30)
                }
                Spacer()
                    .frame(height: 30)
                HStack {
                    Spacer()
                        .frame(width: 30)
                    Text("平均功率")
                        .multilineTextAlignment(.leading)
                        .foregroundStyle(.black)
                        .font(.body)
                    Spacer()
                    Text(averagePower)
                        .multilineTextAlignment(.trailing)
                        .foregroundStyle(.black)
                        .font(.body)
                    Text("kW")
                        .multilineTextAlignment(.trailing)
                        .foregroundStyle(.black)
                        .font(.body)
                    Spacer()
                        .frame(width: 30)
                }
                Spacer()
                    .frame(height: 30)
                HStack {
                    Spacer()
                        .frame(width: 30)
                    Text("扣款金額")
                        .multilineTextAlignment(.leading)
                        .foregroundStyle(.black)
                        .font(.body)
                    Spacer()
                    Text(deductedAmount)
                        .multilineTextAlignment(.trailing)
                        .foregroundStyle(.black)
                        .font(.body)
                    Text("CurrencyUnit")
                        .multilineTextAlignment(.trailing)
                        .foregroundStyle(.black)
                        .font(.body)
                    Spacer()
                        .frame(width: 30)
                }
        
                Spacer()
                    .frame(height: 40)
                HStack {
                    Spacer()
                        .frame(width: 25)
                    Button(action: {
                        backAction?()
                    }, label: {
                        Text("Back")
                            .frame(maxWidth: .infinity, maxHeight: 40)
                            .foregroundStyle(.white)
                            .font(.headline)
                            .background(LinearGradient(
                                colors: [
                                    Color(red: 62/255, green: 162/255, blue: 192/255),
                                    Color(red: 98/255, green: 86/255, blue: 228/255)
                                ],
                                startPoint: .leading,  // 左邊開始
                                endPoint: .trailing    // 右邊結束
                            ),
                                        in: RoundedRectangle(
                                            cornerRadius: 4,
                                            style: .continuous
                                        ))
                    })
                    Spacer()
                        .frame(width: 25)
                }
                Spacer()
                    .frame(height: 40)
            }
            .background(Color.white)
            .cornerRadius(30)
            .padding(.leading,50)
            .padding(.trailing,50)
        }
    }
}

#Preview {
    ChargerFinishAlertView()
}
