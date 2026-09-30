//
//  ReservationHistoryView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/3/19.
//

import SwiftUI

struct ReservationHistoryView: View {
    @StateObject private var dModel = DeviceViewModel()
    @StateObject private var hyModel = HistoryViewModel()
    @StateObject private var rModel = ReservationViewModel()
    @State private var isShowingMyDeviceBottomSheet = false
    @State private var isReservationRuleBottomSheet = false
    @State private var goNextReservationHistoryPage = false
    
    @State private var devices:[MultipleChargerData] = []
    @State private var currentSelectDeviceCode:String = ""
    @State private var currentSelectChargerName:String = ""
    @State private var currentSelectMacAddress:String = ""
    @State private var currentSelectSpaceID:Int = 0
    
    @State private var cancelGraceMinutes: Int = 0
    @State private var noShowWaitMinutes: Int = 0
    
    @State private var noShowCount:Int = 0
    @State private var maxNoShowCount:Int = 0
    @State private var reservationHistoryList:[ReservationsData] = []
    @State private var clickIndex: Int = -1
    
    @State private var isHaveDevice = false
    @State private var isHaveData = false
    @State private var isScroll = false
    @State private var isHistoryChangeDevice = false //用於查詢時切換裝置時判斷用
    
    @State private var showAlertView: Bool = false
    @State private var showAlertViewMsg: String = ""
    
    @EnvironmentObject var session: SessionManager
    @Environment(\.dismiss) private var dismiss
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
                    Text("ReservationRecord")
                        .foregroundStyle(.white)
                        .font(.title3)
                        .bold()
                    HStack {
                        Button(action: {
                            dismiss()
                            dismissAction()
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
                        ZStack {
                            RoundedRectangle(cornerRadius: 30)
                                .fill(grayColorHalfOpacity)
                                .frame(height: 120)
                                .overlay(alignment: .topLeading) {
                                    VStack (alignment: .leading){
                                        HStack {
                                            Text("本月預約未到")
                                                .font(.callout)
                                                .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                                            Spacer()
                                        }
                                        .padding(.top,25)
                                        .padding(.leading,30)
                                        HStack (alignment: .lastTextBaseline){
                                            Text("\(noShowCount)")
                                                .font(.largeTitle)
                                                .foregroundStyle(Color(red: 245/255, green: 84/255, blue: 84/255))
                                            Text("/\(maxNoShowCount)次")
                                                .font(.title3)
                                                .foregroundStyle(Color.white)
                                            Spacer()
                                        }
                                        .padding(.top,5)
                                        .padding(.leading,30)
                                    }
                                }
                                .overlay(alignment: .bottomTrailing) {
                                    // 右下角的「預約規範」按鈕
                                    HStack {
                                        Text("ReservationPolicy")
                                            .font(.callout)
                                            .foregroundStyle(Color.white)
                                            .underline()
                                        Image("CaretRight")
                                    }
                                    .padding(.trailing, 30)
                                    .padding(.bottom, 10)  // 距離底部的間距
                                    .onTapGesture {
                                        isReservationRuleBottomSheet = true
                                    }
                                }
                        }
                        .padding(EdgeInsets(top: 0, leading: 12, bottom: 40, trailing: 12))
                        
                        ScrollView {
                            ForEach (0..<reservationHistoryList.count, id: \.self) { index in
                                HStack {
                                    Spacer()
                                        .frame(width: 20)
                                    Text("\(reservationHistoryList[index].date ?? "") \(reservationHistoryList[index].start_time ?? "")")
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
                                        
                                        switch reservationHistoryList[index].status ?? 0 {
                                        case 2:
                                            Image("XCircle")
                                        case 3:
                                            Image("MinusCircle")
                                        case 4:
                                            Image("CheckCircle")
                                        default:
                                            Image("CheckCircle")
                                        }
                                        Spacer()
                                            .frame(width : 10)
                                        Text(reservationHistoryList[index].status_name ?? "")
                                            .foregroundStyle(reservationHistoryList[index].status == 2 ? Color(red: 245/255, green: 84/255, blue: 84/255) : Color(red: 196/255, green: 196/255, blue: 196/255))
                                            .font(.title3)
                                        Spacer()
                                            
                                        Text("\(calculateDuration(start: reservationHistoryList[index].start_time ?? "", end: reservationHistoryList[index].end_time ?? "") ?? "")")
                                            .foregroundStyle(reservationHistoryList[index].status == 2 ? Color(red: 245/255, green: 84/255, blue: 84/255) : Color(red: 196/255, green: 196/255, blue: 196/255))
                                            .font(.title3)
                                        
                                        Spacer()
                                            .frame(width : 10)
                                        Image("CaretRight")
                                        Spacer()
                                            .frame(width : 20)
                                    }
                                }
                                .onTapGesture {
                                    goNextReservationHistoryPage = true
                                    clickIndex = index
                                }
                                .padding(EdgeInsets(top: 0, leading: 20, bottom: 5, trailing: 20))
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
                            let chargers:[MultipleChargerData] = result.multipleDeviceData?.chargers ?? []
                            // 只顯示有開啟預約的車位；用過濾後的結果判斷，避免下方 devices[0] 越界
                            let enabledDevices = chargers.filter { $0.reservation_enabled == true }
                            if !enabledDevices.isEmpty {
                                isHaveDevice = true
                                isScroll = false
                                devices = enabledDevices
                                //判斷是否選擇過裝置
                                let isSelect = UserDefaults.EvInfo.boolValue(for: .E11) ?? false
                                //
                                if isHistoryChangeDevice {
                                    let deviceCode = UserDefaults.EvInfo.string(forKey: .E14) ?? ""
                                    let decryptDeviceCode = EvAES.decryptText(value: deviceCode)
                                    let spaceID = UserDefaults.EvInfo.intValue(for: .E16) ?? 0
                                    currentSelectDeviceCode = decryptDeviceCode
                                    currentSelectSpaceID = spaceID
                                }else{
                                    if !isSelect {
                                        currentSelectDeviceCode = devices[0].device_code ?? ""
                                        currentSelectChargerName = devices[0].charger_name ?? ""
                                        currentSelectMacAddress = devices[0].mac_address ?? ""
                                        currentSelectSpaceID = devices[0].space_id ?? 0
                                    }else{
                                        let deviceCode = UserDefaults.EvInfo.string(forKey: .E8) ?? ""
                                        let macAddress = UserDefaults.EvInfo.string(forKey: .E7) ?? ""
                                        let chargerName = UserDefaults.EvInfo.string(forKey: .E12) ?? ""
                                        let spaceID = UserDefaults.EvInfo.intValue(for: .E17) ?? 0
                                        let decryptDeviceCode = EvAES.decryptText(value: deviceCode)
                                        let decryptMacAddress = EvAES.decryptText(value: macAddress)
                                        let decryptChargerName = EvAES.decryptText(value: chargerName)
                                        
                                        //比對已選裝置是否還存在
                                        if devices.first(where: { $0.device_code == decryptDeviceCode }) != nil {
                                            // 找到吻合的裝置
                                            currentSelectDeviceCode = decryptDeviceCode
                                            currentSelectChargerName = decryptChargerName
                                            currentSelectMacAddress = decryptMacAddress
                                            currentSelectSpaceID = spaceID
                                        } else {
                                            // 沒有吻合
                                            currentSelectDeviceCode = devices[0].device_code ?? ""
                                            currentSelectChargerName = devices[0].charger_name ?? ""
                                            currentSelectMacAddress = devices[0].mac_address ?? ""
                                            currentSelectSpaceID = devices[0].space_id ?? 0
                                        }
                                    }
                                    print("c_deviceCode = \(currentSelectDeviceCode)")
                                    print("c_ChargerName = \(currentSelectChargerName)")
                                    print("c_MacAddress = \(currentSelectMacAddress)")
                                    print("c_SpaceID = \(currentSelectSpaceID)")
                                }
                                
                                // <-----預約紀錄----->
                                let historyResult = await hyModel.fetchReservationHistory(aDeviceCode: currentSelectDeviceCode)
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
                                    if historyResult.isSuccess == true {
                                        
                                        let count = historyResult.reservationHistoryData?.reservations?.count ?? 0
                                        if count > 0 {
                                            isHaveData = true
                                            let history:[ReservationsData] = historyResult.reservationHistoryData?.reservations ?? []
                                            reservationHistoryList = history
                                            noShowCount = historyResult.reservationHistoryData?.no_show_count ?? 0
                                            maxNoShowCount = historyResult.reservationHistoryData?.max_no_show_count ?? 0
                                        }else{
                                            isHaveData = false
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
                            }else if !chargers.isEmpty {
                                // 有綁定車位，但都沒開啟預約 → 顯示無車位畫面
                                // 不清 .E8：那是全 App 共用的目前裝置，MQTT 會讀取
                                devices = []
                                isScroll = true
                                isHaveDevice = false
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
                    fetchReservationRoleData()
                }
            }
            .navigationDestination(isPresented: $goNextReservationHistoryPage) {
                if clickIndex != -1 {
                    ReservationHistoryDetailView(detail: reservationHistoryList[clickIndex],dismissAction: {})
                }
            }
            BottomSheet(isShowing: $isReservationRuleBottomSheet, content: AnyView(ReservationPolicyBottomSheet(oneBtnAction: {
                isReservationRuleBottomSheet = false
            }, cancelGraceMinutes: cancelGraceMinutes, noShowWaitMinutes: noShowWaitMinutes)), onDismiss: {
                isReservationRuleBottomSheet = false
            })
            
            //選擇綁定裝置
            BottomSheet(isShowing: $isShowingMyDeviceBottomSheet, content: AnyView(BindDeviceListBottomSheet(devices: devices,title: "MyParkingSpace".localized(),currentSelectDeviceCode: currentSelectDeviceCode, didSelect: { deviceCode,chargerName,macAddress,spaceID in
                
                //新選擇
                currentSelectDeviceCode = deviceCode
                currentSelectChargerName = chargerName
                currentSelectMacAddress = macAddress
                currentSelectSpaceID = spaceID
                isShowingMyDeviceBottomSheet = false
                isHistoryChangeDevice = true
                UserDefaults.EvInfo.save(value: true, forKey: .E11)
                

                // 先清空舊資料，避免顯示舊裝置的歷史
                reservationHistoryList = []
                isHaveData = false
                clickIndex = -1

                let encryptDeviceCode = EvAES.encryptText(value: currentSelectDeviceCode)
                
                UserDefaults.EvInfo.save(value: encryptDeviceCode, forKey: .E14)
                UserDefaults.EvInfo.save(value: currentSelectSpaceID, forKey: .E16)

                Task {
                    // <-----預約紀錄----->
                    let historyResult = await hyModel.fetchReservationHistory(aDeviceCode: currentSelectDeviceCode)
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
                        if historyResult.isSuccess == true {
                            
                            let count = historyResult.reservationHistoryData?.reservations?.count ?? 0
                            if count > 0 {
                                isHaveData = true
                                let history:[ReservationsData] = historyResult.reservationHistoryData?.reservations ?? []
                                reservationHistoryList = history
                                noShowCount = historyResult.reservationHistoryData?.no_show_count ?? 0
                                maxNoShowCount = historyResult.reservationHistoryData?.max_no_show_count ?? 0
                            }else{
                                isHaveData = false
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
    
    //MARK: - Assistant Methods
    
    fileprivate func fetchReservationRoleData() {
        Task {
            let result = await rModel.fetchAvailableDates(aSpaceID: currentSelectSpaceID)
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
                if result.isSuccess == true {
                    //開始前幾分鐘可取消
                    cancelGraceMinutes = result.availableDatesData?.cancel_grace_minutes ?? 0
                    //未到場等待時間
                    noShowWaitMinutes = result.availableDatesData?.no_show_wait_minutes ?? 0
                    
                    
                }else{
                    showAlertView = true
                    showAlertViewMsg = result.message
                    // 1.5秒後自動關閉
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        withAnimation {
                            showAlertView = false
                        }
                    }
                }
            }
        }
    }
    
    //計算時間
    fileprivate func calculateDuration(start: String, end: String) -> String? {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        
        guard let startDate = formatter.date(from: start),
              let endDate = formatter.date(from: end) else { return nil }
        
        var diff = endDate.timeIntervalSince(startDate)
        if diff < 0 { diff += 86400 } // 跨午夜處理
        
        let hours = Int(diff) / 3600
        let minutes = (Int(diff) % 3600) / 60
        
        return "\(hours) 小時 \(minutes) 分鐘"
    }
}

#Preview {
    ReservationHistoryView(dismissAction: {})
}
