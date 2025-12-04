//
//  ListBottomSheet.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/8/7.
//

import SwiftUI

struct ListBottomSheet: View {
    var listDataArray:[String]
    var body: some View {
        VStack {
            ScrollView {
                LazyVStack {
                    VStack {
                        Spacer()
                            .frame(height: 30)
                        ForEach(listDataArray, id: \.self) { item in
                            Text(item)
                                .foregroundStyle(.white)
                                .padding(.top,15)
                                .padding(.bottom,15)
                            Rectangle()
                                .frame(height: 1)
                                .foregroundColor(.white)
                                .padding(.leading, 16)
                                .padding(.trailing, 16)
                        }
                    }.background(grayColor)
                }
            }
            .frame(height: 300)
            .clipped()
            
        }
        .background(grayColor)
    }
}

#Preview {
    ListBottomSheet(listDataArray: [])
}
