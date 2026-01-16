//
//  ImageListBottomSheet.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/1/8.
//

import SwiftUI

struct ImageListBottomSheet: View {
    var listDataArray:[String]
//    var didSelect: ((_ deviceCode:String,_ chargerName:String,_ macAddress:String) -> Void)
    var body: some View {
        VStack {
            ScrollView {
                LazyVStack {
                    VStack {
                        Spacer()
                            .frame(height: 30)
                        ForEach(listDataArray, id: \.self) { item in
                            HStack {
                                Image(item)
                                    .padding(.top,10)
                                    .padding(.bottom,10)
                            }
                            .onTapGesture {
//                                didSelect(devices[index].device_code ?? "", devices[index].charger_name ?? "", devices[index].mac_address ?? "")
                            }
                            
                                
                            Rectangle()
                                .frame(height: 1)
                                .foregroundColor(Color(red: 65/255, green: 65/255, blue: 65/255))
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
    ImageListBottomSheet(listDataArray: [])
}
