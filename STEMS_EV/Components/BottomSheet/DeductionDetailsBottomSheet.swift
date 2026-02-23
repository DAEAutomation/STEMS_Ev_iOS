//
//  DeductionDetailsBottomSheet.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/2/11.
//

import SwiftUI

struct DeductionDetailsBottomSheet: View {
    
    var averageAmount:String
    var additionalAmount:String
    var oneBtnAction: (() -> ())

    var body: some View {
        VStack {
            HStack {
                Text("DeductionDetails")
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
                Text("AverageRate")
                    .font(.title3)
                    .frame(width: 80,alignment: .leading)
                Spacer()
                    .frame(width: 80)
                Text("$\(averageAmount)  /\("ElectricityUnit".localized())")
                    .font(.title3)
                Spacer()
            }
            .padding(.leading,30)
            .padding(.bottom,10)
            
            HStack {
                Text("AdditionalFee")
                    .font(.title3)
                    .frame(width: 80,alignment: .leading)
                Spacer()
                    .frame(width: 80)
                Text("$\(additionalAmount)")
                    .font(.title3)
                Spacer()
            }
            .padding(.leading,30)
            .padding(.bottom,10)
            
            HStack {
                Text("AdditionalFeeIncludedNote")
                    .font(.callout)
                    .foregroundStyle(Color(red: 245/255, green: 84/255, blue: 84/255))
                    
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
    DeductionDetailsBottomSheet(averageAmount: "2.0", additionalAmount: "40", oneBtnAction: {})
}
