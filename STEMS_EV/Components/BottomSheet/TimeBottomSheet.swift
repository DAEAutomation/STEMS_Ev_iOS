//
//  TimeBottomSheet.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/1/22.
//

import SwiftUI

struct TimeBottomSheet: View {
    
    var bottomTitle: String
    var contenTilte:String
    var oneBtnText: String
    var oneBtnAction: ((String) -> ())
    var optionsData: [OptionsData]?

    @State private var selectedEndDatetime: String = ""

    @ViewBuilder
    private func endDatetimePicker() -> some View {
        Picker("", selection: $selectedEndDatetime) {
            ForEach(optionsData ?? [], id: \.end_datetime) { option in
                Text(option.end_datetime ?? "")
                    .tag(option.end_datetime ?? "")
            }
        }
        .pickerStyle(.wheel)
        .labelsHidden()
        .onAppear {
            if selectedEndDatetime.isEmpty,
               let first = optionsData?.first?.end_datetime {
                selectedEndDatetime = first
            }
        }
    }

    var body: some View {
        VStack {
            HStack {
                Text(bottomTitle)
                    .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                    .font(.callout)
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
            Text(contenTilte)
                .font(.title2)
            Spacer()
                .frame(height: 30)
            endDatetimePicker()
            Spacer()
                .frame(height: 35)
            Button(action: {
                oneBtnAction(selectedEndDatetime)
            }, label: {
                Text(oneBtnText)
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
    TimeBottomSheet(bottomTitle: "xxxx", contenTilte: "aaa", oneBtnText: "", oneBtnAction: { _ in })
}
