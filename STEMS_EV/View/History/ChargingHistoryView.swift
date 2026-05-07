//
//  ChargingHistoryView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/3/4.
//

import SwiftUI

struct ChargingHistoryView: View {
    @StateObject private var dModel = DeviceViewModel()
    @StateObject private var hyModel = HistoryViewModel()
    
    @State private var isShowingMyDeviceBottomSheet = false
    @State private var goNextChargingHistoryPage = false
    
    @State private var devices:[MultipleChargerData] = []
    @State private var currentSelectDeviceCode:String = ""
    @State private var currentSelectChargerName:String = ""
    @State private var currentSelectMacAddress:String = ""
    
    @State private var chargingHistoryList:[SessionsData] = []
    @State private var clickIndex: Int = -1
    
    @State private var isHaveDevice = false
    @State private var isHaveData = false
    @State private var isScroll = false
    @State private var isHistoryChangeDevice = false //用於查詢時切換裝置時判斷用
    
    @State private var showAlertView: Bool = false
    @State private var showAlertViewMsg: String = ""
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var session: SessionManager
    private let authManager = AuthenticationManager.shared
    var dismissAction: () -> Void
    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [.black, Color(red: 29/255, green: 29/255, blue: 29/255)]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            // 右上角浮水印
            VStack {
                HStack {
                    Spacer()
                    Image("BackgroundCircles")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 200) // 調整大小
                        .padding(.top, 0)
                        .padding(.trailing, 0)
                }
                Spacer()
            }
            VStack {
                Spacer()
                    .frame(height: 10)
                
                ZStack {
                    Text("ChargingRecord")
                        .foregroundStyle(.white)
                        .font(.title3)
                        .bold()
                    HStack {
                        Button(action: {
                            dismiss()
                            dismissAction()
                            isHistoryChangeDevice = false
                        },
                               label: {
                            Image("ArrowBendUpLeft")
                        })
                        Spacer()
                        
                    }
                    .padding(.leading,10)
                }
                Spacer()
                    .frame(height: 30)
                
                HStack {
                    Spacer()
                        .frame(width: 20)
                    Text(currentSelectChargerName)
                        .foregroundStyle(.white)
                        .font(.title2)
                        .bold()
                    Image("CaretDown")
                    Spacer()
                }
                .onTapGesture {
                    isShowingMyDeviceBottomSheet = true
                }
                Spacer()
                    .frame(height: 30)
                if isHaveDevice {
                    if isHaveData {
                        ScrollView {
                            ForEach (0..<chargingHistoryList.count, id: \.self) { index in
                                HStack {
                                    Spacer()
                                        .frame(width: 20)
                                    Text(formatISODate(chargingHistoryList[index].end_time ?? ""))
                                        .foregroundStyle(.white)
                                        .font(.callout)
                                    Spacer()
                                }
                                ZStack {
                                    RoundedRectangle(cornerRadius: 6)
                                        .fill(grayColorHalfOpacity)
                                        .frame(height: 80)
                                    HStack {
                                        Spacer()
                                            .frame(width: 30)
                                        Text("\(processkWh(valueString: chargingHistoryList[index].total_kwh ?? ""))kWh")
                                            .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255))
                                            .font(.title3)
                                        Spacer()
                                            
                                        Text("$\(processAmount(valueString: chargingHistoryList[index].charging_fee ?? ""))")
                                            .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255))
                                            .font(.title3)
                                        
                                        Spacer()
                                            .frame(width : 20)
                                        Image("CaretRight")
                                        Spacer()
                                            .frame(width : 20)
                                    }
                                }
                                .onTapGesture {
                                    goNextChargingHistoryPage = true
                                    clickIndex = index
                                }
                                .padding(EdgeInsets(top: 0, leading: 20, bottom: 5, trailing: 20))
                            }
                            Spacer()
                                .frame(height:  50)
                            HStack {
                                Text("僅顯示近3個月筆數")
                                    .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255))
                                    .font(.callout)
                            }
                            Spacer()
                                .frame(height:  50)
                        }
                    }else{
                        HStack {
                            Spacer()
                                .frame(width: 20)
                            Text("NoHistory")
                                .font(.title3)
                                .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                            Spacer()
                        }
                    }
                }else{
                    HStack {
                        Spacer()
                            .frame(width: 20)
                        Text("NoHistory")
                            .font(.title3)
                            .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                        Spacer()
                    }
                }
                Spacer()
            }
            .onAppear {
                Task {
                    let result = await dModel.fetchMultipleDevice()
                    if result.isLogout {
                        // true -> Refresh Token 過期 -> 重新登入
                        let aRtoken = authManager.getRefreshToken() ?? ""
                        let aEmail = authManager.getUserName() ?? ""
                        _ = await TokenManager.shared.performLogout(rToken: aRtoken, aEmail: aEmail)
                        showAlertView = true
                        showAlertViewMsg = result.message
                        // 1.5秒後自動關閉
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            withAnimation {
                                showAlertView = false
                                session.logout()
                            }
                        }
                    }else{
                        if result.isSuccess {
                            let count = result.multipleDeviceData?.chargers?.count ?? 0
                            if count > 0 {
                                isHaveDevice = true
                                isScroll = false
                                let chargers:[MultipleChargerData] = result.multipleDeviceData?.chargers ?? []
                                devices = chargers
                                //判斷是否選擇過裝置
                                let isSelect = UserDefaults.EvInfo.boolValue(for: .E11) ?? false
                                //
                                if isHistoryChangeDevice {
                                    let deviceCode = UserDefaults.EvInfo.string(forKey: .E14) ?? ""
                                    let decryptDeviceCode = EvAES.decryptText(value: deviceCode)
                                    currentSelectDeviceCode = decryptDeviceCode
                                }else{
                                    if !isSelect {
                                        currentSelectDeviceCode = devices[0].device_code ?? ""
                                        currentSelectChargerName = devices[0].charger_name ?? ""
                                        currentSelectMacAddress = devices[0].mac_address ?? ""
                                    }else{
                                        let deviceCode = UserDefaults.EvInfo.string(forKey: .E8) ?? ""
                                        let macAddress = UserDefaults.EvInfo.string(forKey: .E7) ?? ""
                                        let chargerName = UserDefaults.EvInfo.string(forKey: .E12) ?? ""
                                        let decryptDeviceCode = EvAES.decryptText(value: deviceCode)
                                        let decryptMacAddress = EvAES.decryptText(value: macAddress)
                                        let decryptChargerName = EvAES.decryptText(value: chargerName)
                                        //比對已選裝置是否還存在
                                        if devices.first(where: { $0.device_code == decryptDeviceCode }) != nil {
                                            // 找到吻合的裝置
                                            currentSelectDeviceCode = decryptDeviceCode
                                            currentSelectChargerName = decryptChargerName
                                            currentSelectMacAddress = decryptMacAddress
                                        } else {
                                            // 沒有吻合
                                            currentSelectDeviceCode = devices[0].device_code ?? ""
                                            currentSelectChargerName = devices[0].charger_name ?? ""
                                            currentSelectMacAddress = devices[0].mac_address ?? ""
                                        }
                                    }
                                    print("c_deviceCode = \(currentSelectDeviceCode)")
                                    print("c_ChargerName = \(currentSelectChargerName)")
                                    print("c_MacAddress = \(currentSelectMacAddress)")
                                }
                                
                                
                                
                                let historyResult = await hyModel.fetchChargingHistory(aDeviceCode: currentSelectDeviceCode)
                                if historyResult.isSuccess {
                                    chargingHistoryList = historyResult.chargingHistoryData?.sessions ?? []
                                    if !chargingHistoryList.isEmpty {
                                        isHaveData = true
                                    }
                                }else{
                                    showAlertView = true
                                    showAlertViewMsg = historyResult.message
                                    // 1.5秒後自動關閉
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                        withAnimation {
                                            showAlertView = false
                                        }
                                    }
                                }
                            }else{
                                isScroll = true
                                isHaveDevice = false
                                UserDefaults.EvInfo.remove(forKey: .E8)
                            }
                            
                            
                        }else{
                            isHaveDevice = false
                            isScroll = true
                        }
                    }
                }
            }
            .navigationDestination(isPresented: $goNextChargingHistoryPage) {
                if clickIndex != -1 {
                    ChargingHistoryDetailView(content: chargingHistoryList[clickIndex])
                }
            }
            
            //選擇綁定裝置
            BottomSheet(isShowing: $isShowingMyDeviceBottomSheet, content: AnyView(BindDeviceListBottomSheet(devices: devices,title: "MyParkingSpace".localized(),currentSelectDeviceCode: currentSelectDeviceCode, didSelect: { deviceCode,chargerName,macAddress,spaceID  in
                
                //新選擇
                currentSelectDeviceCode = deviceCode
                currentSelectChargerName = chargerName
                currentSelectMacAddress = macAddress
                isShowingMyDeviceBottomSheet = false
                isHistoryChangeDevice = true
                UserDefaults.EvInfo.save(value: true, forKey: .E11)
                

                // 先清空舊資料，避免顯示舊裝置的歷史
                chargingHistoryList = []
                isHaveData = false
                clickIndex = -1

                let encryptDeviceCode = EvAES.encryptText(value: currentSelectDeviceCode)
                
                UserDefaults.EvInfo.save(value: encryptDeviceCode, forKey: .E14)

                Task {
                    let historyResult = await hyModel.fetchChargingHistory(aDeviceCode: currentSelectDeviceCode)
                    if historyResult.isLogout {
                        // true -> Refresh Token 過期 -> 重新登入
                        let aRtoken = authManager.getRefreshToken() ?? ""
                        let aEmail = authManager.getUserName() ?? ""
                        _ = await TokenManager.shared.performLogout(rToken: aRtoken, aEmail: aEmail)
                        showAlertView = true
                        showAlertViewMsg = historyResult.message
                        // 1.5秒後自動關閉
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            withAnimation {
                                showAlertView = false
                                    session.logout()
                            }
                        }
                    }else{
                        if historyResult.isSuccess {
                            chargingHistoryList = historyResult.chargingHistoryData?.sessions ?? []
                            if !chargingHistoryList.isEmpty {
                                isHaveData = true
                            }
                        }else{
                            showAlertView = true
                            showAlertViewMsg = historyResult.message
                            // 1.5秒後自動關閉
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                withAnimation {
                                    showAlertView = false
                                }
                            }
                        }
                    }
                }
                
            })), onDismiss: {
                
            })
        }
        .toolbar(.hidden, for: .navigationBar) // 隱藏 NavigationBar
    }
    
    //處理金額顯示 (四捨五入，但小於1時無需四捨五入直接小數點兩位顯示即可)
    fileprivate func processAmount(valueString:String) -> String {
        guard let value = Double(valueString) else {
            return ""
        }
        
        let formatter = NumberFormatter()
        formatter.usesGroupingSeparator = true
        formatter.groupingSeparator = ","
        formatter.decimalSeparator = "."
        formatter.locale = Locale(identifier: "en")
        
        if value >= 1 {
            // 大於等於 1：四捨五入到整數
            // 顯示整數，帶千分位
            formatter.minimumFractionDigits = 0
            formatter.maximumFractionDigits = 0
            return formatter.string(from: NSNumber(value: value)) ?? "0"
        } else if value > 0 {
            // 大於 0 但小於 1：顯示小數點後兩位
            // 顯示小數點後兩位，帶千分位
            formatter.minimumFractionDigits = 0
            formatter.maximumFractionDigits = 2
            return formatter.string(from: NSNumber(value: value)) ?? "0"
        } else {
            // 等於 0
            return "0"
        }
    }
    
    //處理度數顯示 小數點一位，無條件捨去
    fileprivate func processkWh(valueString:String) -> String {
        guard let value = Double(valueString) else {
            return "0"
        }
        let result = floor(value * 10) / 10
        
        return String(result)
    }
    
    //處理日期顯示
    fileprivate func formatISODate(_ isoString: String) -> String {
        let isoFormatter = ISO8601DateFormatter()
        isoFormatter.formatOptions = [.withInternetDateTime]
        
        guard let date = isoFormatter.date(from: isoString) else {
            return ""
        }
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        dateFormatter.timeZone = .current
        
        return dateFormatter.string(from: date)
    }
}

#Preview {
    ChargingHistoryView(dismissAction: {})
}
