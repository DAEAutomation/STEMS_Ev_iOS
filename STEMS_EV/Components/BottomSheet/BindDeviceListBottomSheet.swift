//
//  BindDeviceListBottomSheet.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/10/1.
//

import SwiftUI

struct BindDeviceListBottomSheet: View {
    // 不用 @State：@State 只在第一次建立時採用傳入值，清單開著時父層更新 devices / 目前選擇不會反映
    var devices:[MultipleChargerData] = []
    var title:String = ""
    var currentSelectDeviceCode:String = ""
    var didSelect: ((_ deviceCode:String,_ chargerName:String,_ macAddress:String,_ spaceID:Int) -> Void)
    var body: some View {
        VStack {
            ScrollView {
                LazyVStack {
                    VStack {
                        Spacer()
                            .frame(height: 30)
                        HStack {
                            Spacer()
                                .frame(width: 20)
                            Text(title)
                                .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                            Spacer()
                        }
                        
                        Spacer()
                            .frame(height: 10)
                        Rectangle()
                            .frame(height: 1)
                            .foregroundColor(Color(red: 65/255, green: 65/255, blue: 65/255))

                        
                        ForEach(0..<devices.count, id: \.self) { index in
                            HStack {
                                Text(devices[index].field_name ?? "")
                                    .foregroundStyle(.white)
                                    .padding(.top,15)
                                    .padding(.bottom,15)
                                Spacer()
                                    .frame(width: 10)
                                Text(devices[index].charger_name ?? "")
                                    .foregroundStyle(.white)
                                    .padding(.top,15)
                                    .padding(.bottom,15)
                                Spacer()
                                    .frame(width: 10)
                                if currentSelectDeviceCode == devices[index].device_code {
                                    Image("Select")
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .onTapGesture {
                                didSelect(devices[index].device_code ?? "", devices[index].charger_name ?? "", devices[index].mac_address ?? "", devices[index].space_id ?? 0)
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
    BindDeviceListBottomSheet(didSelect: {d,c,m,n in })
}
