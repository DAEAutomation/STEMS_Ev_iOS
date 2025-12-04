//
//  CheckBox.swift
//  EVC_swiftui
//
//  Created by DAE Charles   on 2024/7/3.
//

import SwiftUI

struct iOSCheckboxToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        // 1
        Button(action: {

            // 2
            configuration.isOn.toggle()

        }, label: {
            HStack {
                // 3
                Image(systemName: configuration.isOn ? "checkmark.square" : "square")
                    .foregroundColor(.white)
                configuration.label
            }
        })
    }
}
