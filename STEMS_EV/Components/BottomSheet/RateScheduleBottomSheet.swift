//
//  RateScheduleBottomSheet.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/2/11.
//

import SwiftUI

struct RateScheduleBottomSheet: View {
    
    var peakAmount:String
    var midPeakAmount:String
    var offPeakAmount:String
    var oneBtnAction: (() -> ())

    var body: some View {
        VStack {
            HStack {
                Text("EstimatedAmountByRatePeriod")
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
                Text("PeakPeriod")
                    .font(.title3)
                    .frame(width: 80,alignment: .leading)
                Spacer()
                    .frame(width: 80)
                Text("$\(peakAmount)")
                    .font(.title3)
                Spacer()
            }
            .padding(.leading,30)
            .padding(.bottom,10)
            
            HStack {
                Text("SemiPeakPeriod")
                    .font(.title3)
                    .frame(width: 80,alignment: .leading)
                Spacer()
                    .frame(width: 80)
                Text("$\(midPeakAmount)")
                    .font(.title3)
                Spacer()
            }
            .padding(.leading,30)
            .padding(.bottom,10)
            
            HStack {
                Text("OffPeakPeriod")
                    .font(.title3)
                    .frame(width: 80,alignment: .leading)
                Spacer()
                    .frame(width: 80)
                Text("$\(offPeakAmount)")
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
    RateScheduleBottomSheet(peakAmount: "10", midPeakAmount: "20", offPeakAmount: "10", oneBtnAction: {})
}
