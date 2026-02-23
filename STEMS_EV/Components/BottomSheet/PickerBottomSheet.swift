//
//  PickerBottomSheet.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/1/30.
//

import SwiftUI

struct PickerBottomSheet: View {
    
    var titleContent: String
    var oneBtnText: String
    var oneBtnColor: Color
    var oneBtnAction: (() -> ())
    
    @State private var selectedFruit = "Apple"
    let fruits = ["Apple", "Banana", "Orange", "Grape"]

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
            
            
            Picker("選擇水果", selection: $selectedFruit) {
                ForEach(fruits, id: \.self) { fruit in
                    Text(fruit)
                }
            }
            .pickerStyle(.wheel)
           
            Button(action: {
                oneBtnAction()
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
    PickerBottomSheet(titleContent: "xxxx", oneBtnText: "aaa", oneBtnColor: Color.blue, oneBtnAction: {})
}
