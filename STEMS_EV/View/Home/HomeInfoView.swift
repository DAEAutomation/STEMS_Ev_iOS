//
//  HomeInfoView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/7/24.
//

import SwiftUI
import MBProgressHUD

struct HomeInfoView: View {
    @StateObject private var hModel = HomeInfoViewModel()
    @StateObject private var dModel = DeviceViewModel()
    @StateObject private var sModel = SettingViewModel()
    @StateObject private var lModel = LoginViewModel()
    @StateObject private var hyModel = HistoryViewModel()
    @StateObject private var rModel = ReservationViewModel()
    
    @State private var executeMode: Int = -1
 
    @State private var goNextBindingPage = false
    @State private var goNextCreditPage = false
    @State private var isShowingBottomSheet = false
    @State private var isPasswordPowerOnShowingBottomSheet = false
    @State private var isPasswordPowerOffShowingBottomSheet = false
    @State private var isBiometricsPowerOffShowingBottomSheet = false
    @State private var isBiometricsPowerOnShowingBottomSheet = false
    @State private var isChargingPowerOffShowingBottomSheet = false
    @State private var isChargingBiometricsPowerOffShowingBottomSheet = false
    @State private var isChargingPowerOffShowingBottomSheetByReservation = false
    @State private var isChargingBiometricsPowerOffShowingBottomSheetByReservation = false
    @State private var isHaveDevice = false
    @State private var isLoading = true
    @State private var isScroll = false

    @State private var devices:[MultipleChargerData] = []
    @State private var currentSelectDeviceCode:String = ""
    @State private var currentSelectChargerName:String = ""
    @State private var currentSelectMacAddress:String = ""
    @State private var currentSelectSpaceID: Int = 0
    @State private var showAlertView: Bool = false
    @State private var showAlertViewMsg: String = ""
    // 30 秒靜默刷新進行中，避免重疊
    @State private var isSilentRefreshing = false
    // 點開車位清單時的背景更新進行中，避免連點重複打 API
    @State private var isRefreshingDeviceList = false
    // token 過期登出處理中，避免多支 API 同時過期時重複登出、重複跳 Alert
    @State private var isHandlingSessionExpired = false
    @State private var showChargerFinishAlertView: Bool = false
    
    @State private var reservationList:[ReservationListDetail] = []
    @State private var goNextReservationDetailPage = false
    // 點進預約詳細頁時鎖定的那一筆；reservationList 之後被刷新（甚至變空）也不影響已開啟的詳細頁
    @State private var selectedReservationDetail: ReservationListDetail? = nil
    @State private var path: [reservationPage] = []
    @State private var groupedSpaces: [GroupedSpace] = []

    @State private var currentStartChagerTime: String = ""
    @State private var currentStartChagerTimeDuration: TimeInterval = 0

    @State private var todayValue:String = ""
    @State private var todayAmount:String = ""
    @State private var yesterdayValue:String = ""
    @State private var yesterdayAmount:String = ""
    @State private var currentMonthValue:String = ""
    @State private var currentMonthAmount:String = ""
    @State private var lastMonthValue:String = ""
    @State private var lastMonthAmount:String = ""
    @State private var totalValue:String = ""
    @State private var totalAmount:String = ""
    @State private var useSummaryData: SummaryData?
    
    @State private var completeMessage:String = ""
    @State private var completeEndDate:String = ""
    @State private var completeDuration:String = ""
    @State private var completekWh:String = ""
    @State private var completeFee:String = ""
    @State private var completeAvgPower:String = ""

    @State private var accumulatedTime: TimeInterval = 0
    @State private var finishChargerFlag: Bool = false
    
    @State private var powerOnFlag: Bool = false
    @State private var powerOffFlag: Bool = false
    
    //切換車位 loading
    @State private var switchingHUD: MBProgressHUD?
    @State private var switchTimeoutWork: DispatchWorkItem?
    
    // 目前車位的預約資訊（next-event），進入等待充電時取得
    @State private var nextReservation: NextReservation? = nil
    
    @State private var goNextWaitlistDetailPage = false
    @State private var waitlistData: WaitlistData? = nil
    // 點進候補詳細頁時鎖定的那一筆；waitlistData 之後被刷新（甚至變 nil）也不影響已開啟的詳細頁
    @State private var selectedWaitlistData: WaitlistData? = nil

    // 取消預約用的 reservation_id：只認目前車位的資料，避免切換車位後舊請求晚回、取消到別台的預約
    // 不符時回 0，與原本 nextReservation 為 nil 時的行為一致（交由後端回錯誤）
    private var currentNextReservationId: Int {
        guard let reservation = nextReservation,
              reservation.device_code == currentSelectDeviceCode else { return 0 }
        return reservation.reservation_id ?? 0
    }

    // 未到場倒數的截止時間：直接用後端的 no_show_deadline，例如 "2026-09-30 22:15:00"
    // 由資料算出，離開頁面再回來也不會重新計時
    private var noShowDeadline: Date? {
        // 資料是其他車位的（切換車位、新資料還沒回來）就不顯示
        guard let reservation = nextReservation,
              reservation.device_code == currentSelectDeviceCode,
              let deadlineString = reservation.no_show_deadline else { return nil }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        return formatter.date(from: deadlineString)
    }

    @EnvironmentObject var session: SessionManager
    @EnvironmentObject var reservationFlag: ReservationFlagStore
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.horizontalSizeClass) var horizontalSizeClass
    private let authManager = AuthenticationManager.shared
    let showTabBar: (Bool) -> Void

    var isIPad: Bool {
        horizontalSizeClass == .regular
    }
    // 設定兩欄的 GridItem 配置
    let columns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible())
    ]

    // 狀態大標捲出畫面後，Hi, XX 換成的收合標題(nil = 未收合)
    @State private var collapsedStatusKey: String? = nil

    // 歷史用電的左右分頁
    @State private var historyPage: Int = 0
    private let historyPageTotal: Int = 2
    private let historyPageMargin: CGFloat = 16    // 左側邊距
    private let historyPageSpacing: CGFloat = 10   // 兩頁之間的間距
    private let historyPagePeek: CGFloat = 30      // 右側露出下一頁的寬度
    private let historyPageHeight: CGFloat = 308   // 卡片 128*2 + 間距 20 + 上下 padding 16*2

    //充電中的兩欄位設定(4.7:5.3)
    @State private var screenWidth: CGFloat = UIScreen.main.bounds.width
    var columnsByChargingPower: [GridItem] {
        let spacing: CGFloat = 20 // 你目前的 spacing
        let totalSpacing: CGFloat = spacing * 3 // 兩個間距加左右邊距
        let availableWidth = screenWidth - totalSpacing
        
        let firstColumnWidth = availableWidth * 0.46  // 40%
        let secondColumnWidth = availableWidth * 0.57 // 60%
        
        return [
            GridItem(.fixed(firstColumnWidth), spacing: spacing),
            GridItem(.fixed(secondColumnWidth), spacing: spacing)
        ]
    }
    
    
    
    var body: some View {
        NavigationStack (path: $path){
            ZStack (alignment: .top){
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
                VStack (alignment: .leading, spacing: 0){
                    HStack {
                        homeHeaderTitle()
                        Spacer()
                        if collapsedStatusKey == nil {
                            homeHeaderActions()
                                .transition(.opacity)
                        }
                    }
                    .padding(.top, 52)
                    .padding(.horizontal)
                    Spacer()
                        .frame(height: 20)
                    
                    
                    ScrollView {
                        VStack {
                            Spacer()
                                .frame(height: 30)
                            if isLoading {
                                
                            } else if isHaveDevice {
                                
                                HStack {
                                    Spacer()
                                        .frame(width: 20)
                                    Text(currentSelectChargerName)
                                        .foregroundStyle(.white)
                                    Image("CaretDown")
                                    Spacer()
                                }
                                .onTapGesture {
                                    showTabBar(false)
                                    isShowingBottomSheet = true
                                    // 先用目前的清單開啟，背景抓最新清單後再更新
                                    refreshDeviceList()
                                    
                                }
                                Spacer()
                                    .frame(height: 30)
                                
                                combinationAllStateViewSwitch(mode: DeviceMode(rawValue: executeMode) ?? .standby)

                            }else{
                                HStack {
                                    Spacer()
                                        .frame(width: 20)
                                    Text("NotBoundCharger")
                                        .foregroundStyle(.white)
                                    Spacer()
                                }
                                Spacer()
                                    .frame(height: 30)
                                Group {
                                    //未綁定裝置
                                    Spacer()
                                        .frame(height: 50)
                                    VStack {
                                        Spacer()
                                            .frame(height: 150)
                                        Image("ip")
                                    }
                                }
                            }
                            
                            
                        }
                    }
                    .scrollDisabled(isScroll)
                    .coordinateSpace(name: homeScrollSpace)
                    .onPreferenceChange(HomeStatusTitleKey.self) { info in
                        updateCollapsedStatus(info)
                    }
                }
                .navigationDestination(isPresented: $goNextCreditPage) {
                    CreditBindingView(goToCreditBindingPage: $goNextCreditPage, chargerName: currentSelectChargerName, currentDeviceCode: currentSelectDeviceCode , dismissAction: {
                        showTabBar(true) //顯示TabBar
                    })
                    
                }
                .navigationDestination(isPresented: $goNextBindingPage) {
                    BindingView(dismissAction: {
                        showTabBar(true) //顯示TabBar
                    })
                }
                .navigationDestination(isPresented: $goNextReservationDetailPage) {
                    if goNextReservationDetailPage, let detail = selectedReservationDetail {
                        ReservationDetailView(detail: detail ,dismissAction: {
                            showTabBar(true) //顯示TabBar
                        })
                    }
                }
                .navigationDestination(isPresented: $goNextWaitlistDetailPage) {
                    if goNextWaitlistDetailPage {
                        WaitingListView(waitlistData: selectedWaitlistData ,dismissAction: {
                            showTabBar(true) //顯示TabBar
                        })
                    }
                }
                .navigationDestination(for: reservationPage.self) { page in
                    switch page {
                    case .info:
                        if !groupedSpaces.isEmpty {
                            ReservationInfoView(spaceDetail: groupedSpaces[0].space, path: $path)
                        }
                    case .date:
                        if !groupedSpaces.isEmpty {
                            ReservationSelectDateView(spaceDetail: groupedSpaces[0].space, path: $path)
                        }
                    case .time(let selectedDate, let selectSpaceID, let selectMinDuration, let selectMaxDuration):
                        ReservationSelectTimeView(selectSpaceID: selectSpaceID, selectDateTime: selectedDate, minDurationMinutes: selectMinDuration, maxDurationMinutes: selectMaxDuration, path: $path)
                    case .confirm(let startDate, let startTime, let endDate, let endTime, let totalTime, let spaceID, let groupName):
                        ConfirmReservation(startDate: startDate, startTime: startTime, endDate: endDate, endTime: endTime, totalTime: totalTime , spaceID: spaceID, groupName: groupName, path: $path)
                    }
                }
                
                //選擇綁定裝置
                BottomSheet(isShowing: $isShowingBottomSheet, content: AnyView(BindDeviceListBottomSheet(devices: devices,title: "MyParkingSpace".localized(),currentSelectDeviceCode: currentSelectDeviceCode, didSelect: { deviceCode,chargerName,macAddress,spaceID  in
                    
                    isShowingBottomSheet = false
                    showTabBar(true)
                    //選到同一台，不用重新載入
                    guard deviceCode != currentSelectDeviceCode else { return }
                    
                    startSwitchingLoading()
                    UserDefaults.EvInfo.save(value: true, forKey: .E11)
                    switchSelectedDevice(deviceCode: deviceCode, chargerName: chargerName, macAddress: macAddress, spaceID: spaceID)
                    reloadSelectedDeviceData()
                    
                })), onDismiss: {
                    showTabBar(true)
                })
                
                //開機密碼驗證
                BottomSheet(isShowing: $isPasswordPowerOnShowingBottomSheet, content: AnyView(oneTextFieldBottomSheetContentView(titleContent: "EnterPassword".localized(), oneBtnText: "OpenCharger".localized(), twoBtnText: "Cancel".localized(), placeholder: "EnterPassword".localized(), isPassword: true, oneBtnColor: Color(red: 0/255, green: 163/255, blue: 106/255), oneBtnAction: { input, setError, setErrorMsg in
                    if input.isEmpty {
                        setError(true)
                        setErrorMsg("PasswordNotEntered".localized())
                    }else{
                        sModel.checkPwTf = input
                        Task {
                            //密碼驗證
                            let result = await sModel.pwAuthentication()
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
                                    // 發出關機命令
                                    let result = await dModel.updateSingleDevice(deviceCode: currentSelectDeviceCode, mode: 3)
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
                                            showAlertView = true
                                            showAlertViewMsg = "ExecuteSuccess".localized()
                                            // 1.5秒後自動關閉
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                                withAnimation {
                                                    showAlertView = false
                                                    hModel.mqttConnect()
                                                    isPasswordPowerOnShowingBottomSheet = false
                                                    powerOnFlag = true
                                                    showTabBar(true)
                                                }
                                            }
                                            
                                        }else{
                                            setError(true)  // 設置錯誤狀態為 true
                                            setErrorMsg(result.message)
                                        }
                                    }
                                }else{
                                    setError(true)  // 設置錯誤狀態為 true
                                    setErrorMsg(result.message)
                                }
                            }
                        }
                    }
                    
                }, twoBtnAction: {
                    hModel.mqttConnect()
                    isPasswordPowerOnShowingBottomSheet = false
                    showTabBar(true)
                })), onDismiss: {
                    hModel.mqttConnect()
                    showTabBar(true)
                })
                
                //關機密碼驗證
                BottomSheet(isShowing: $isPasswordPowerOffShowingBottomSheet, content: AnyView(oneTextFieldBottomSheetContentView(titleContent: "EnterPassword".localized(), oneBtnText: "CloseCharger".localized(), twoBtnText: "Cancel".localized(), placeholder: "EnterPassword".localized(), isPassword: true, oneBtnColor: Color(red: 245/255, green: 84/255, blue: 84/255), oneBtnAction: { input, setError, setErrorMsg  in
                    if input.isEmpty {
                        setError(true)
                        setErrorMsg("PasswordNotEntered".localized())
                    }else{
                        sModel.checkPwTf = input
                        Task {
                            //密碼驗證
                            let result = await sModel.pwAuthentication()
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
                                    // 發出關機命令
                                    let result = await dModel.updateSingleDevice(deviceCode: currentSelectDeviceCode, mode: 2)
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
                                            showAlertView = true
                                            showAlertViewMsg = "ExecuteSuccess".localized()
                                            // 1.5秒後自動關閉
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                                withAnimation {
                                                    showAlertView = false
                                                    hModel.mqttConnect()
                                                    isPasswordPowerOffShowingBottomSheet = false
                                                    powerOffFlag = true
                                                    showTabBar(true)
                                                }
                                            }
                                            
                                        }else{
                                            setError(true)  // 設置錯誤狀態為 true
                                            setErrorMsg(result.message)
                                        }
                                    }
                                }else{
                                    setError(true)  // 設置錯誤狀態為 true
                                    setErrorMsg(result.message)
                                }
                            }
                        }
                    }
                }, twoBtnAction: {
                    hModel.mqttConnect()
                    isPasswordPowerOffShowingBottomSheet = false
                    showTabBar(true)
                })), onDismiss: {
                    hModel.mqttConnect()
                    showTabBar(true)
                })
                
                //有啟用生物辨識功能，跳出開機畫面
                BottomSheet(isShowing: $isBiometricsPowerOnShowingBottomSheet, content: AnyView(TextAndTwoBtnBottomSheet(titleContent: "ConfirmOpenCharger".localized(), oneBtnText: "PowerOn", twoBtnText: "Cancel", oneBtnColor: Color(red: 0/255, green: 163/255, blue: 106/255), oneBtnAction: {
                    Task {
                        let biometricsAuthenticationResult = await lModel.performBiometricsAuthentication()
                        if biometricsAuthenticationResult.isOK {
                            let authenticationResult = await sModel.pwAuthenticationByBiometrics()
                            if authenticationResult.isSuccess {
                                // 發出開機命令
                                let result = await dModel.updateSingleDevice(deviceCode: currentSelectDeviceCode, mode: 3)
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
                                        showAlertView = true
                                        showAlertViewMsg = "ExecuteSuccess".localized()
                                        // 1.5秒後自動關閉
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                            withAnimation {
                                                showAlertView = false
                                                isBiometricsPowerOnShowingBottomSheet = false
                                                powerOnFlag = true
                                                showTabBar(true)
                                            }
                                        }
                                        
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
                            }else{
                                showAlertView = true
                                showAlertViewMsg = authenticationResult.message
                                // 1.5秒後自動關閉
                                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                    withAnimation {
                                        showAlertView = false
                                    }
                                }
                            }
                        }else{
                            showAlertView = true
                            showAlertViewMsg = biometricsAuthenticationResult.message
                            // 1.5秒後自動關閉
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                withAnimation {
                                    showAlertView = false
                                    isBiometricsPowerOnShowingBottomSheet = false
                                    showTabBar(true)
                                }
                            }
                        }
                    }
                    
                }, twoBtnAction: {
                    isBiometricsPowerOnShowingBottomSheet = false
                    showTabBar(true)
                })), onDismiss: {
                    isBiometricsPowerOnShowingBottomSheet = false
                    showTabBar(true)
                })
                
                //有啟用生物辨識功能，跳出關機畫面
                BottomSheet(isShowing: $isBiometricsPowerOffShowingBottomSheet, content: AnyView(TextAndTwoBtnBottomSheet(titleContent: "ConfirmCloseCharger".localized(), oneBtnText: "PowerOff", twoBtnText: "Cancel", oneBtnColor: Color(red: 245/255, green: 84/255, blue: 84/255), oneBtnAction: {
                    Task {
                        let biometricsAuthenticationResult = await lModel.performBiometricsAuthentication()
                        if biometricsAuthenticationResult.isOK {
                            let authenticationResult = await sModel.pwAuthenticationByBiometrics()
                            if authenticationResult.isSuccess {
                                // 發出關機命令
                                let result = await dModel.updateSingleDevice(deviceCode: currentSelectDeviceCode, mode: 2)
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
                                        showAlertView = true
                                        showAlertViewMsg = "ExecuteSuccess".localized()
                                        // 1.5秒後自動關閉
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                            withAnimation {
                                                showAlertView = false
                                                isBiometricsPowerOffShowingBottomSheet = false
                                                powerOffFlag = true
                                                showTabBar(true)
                                            }
                                        }
                                        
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
                            }else{
                                showAlertView = true
                                showAlertViewMsg = authenticationResult.message
                                // 1.5秒後自動關閉
                                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                    withAnimation {
                                        showAlertView = false
                                    }
                                }
                            }
                        }else{
                            showAlertView = true
                            showAlertViewMsg = biometricsAuthenticationResult.message
                            // 1.5秒後自動關閉
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                withAnimation {
                                    showAlertView = false
                                    isBiometricsPowerOffShowingBottomSheet = false
                                    showTabBar(true)
                                }
                            }
                        }
                    }
                    
                }, twoBtnAction: {
                    isBiometricsPowerOffShowingBottomSheet = false
                    showTabBar(true)
                })), onDismiss: {
                    isBiometricsPowerOffShowingBottomSheet = false
                    showTabBar(true)
                })
                
                //充電中，進行關機 (生物辨識)
                BottomSheet(isShowing: $isChargingBiometricsPowerOffShowingBottomSheet, content: AnyView(TextAndTwoBtnBottomSheet(titleContent: "ChargingShutdownWarning".localized(), oneBtnText: "InterruptAndShutdown", twoBtnText: "Cancel", oneBtnColor: Color(red: 245/255, green: 84/255, blue: 84/255), oneBtnAction: {
                    Task {
                        let biometricsAuthenticationResult = await lModel.performBiometricsAuthentication()
                        if biometricsAuthenticationResult.isOK {
                            let authenticationResult = await sModel.pwAuthenticationByBiometrics()
                            if authenticationResult.isSuccess {
                                // 發出關機命令
                                let result = await dModel.updateSingleDevice(deviceCode: currentSelectDeviceCode, mode: 2)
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
                                        showAlertView = true
                                        showAlertViewMsg = "ExecuteSuccess".localized()
                                        // 1.5秒後自動關閉
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                            withAnimation {
                                                showAlertView = false
                                                isChargingBiometricsPowerOffShowingBottomSheet = false
                                                finishChargerFlag = true
                                                showTabBar(true)
                                            }
                                        }
                                        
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
                            }else{
                                showAlertView = true
                                showAlertViewMsg = authenticationResult.message
                                // 1.5秒後自動關閉
                                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                    withAnimation {
                                        showAlertView = false
                                    }
                                }
                            }
                        }else{
                            showAlertView = true
                            showAlertViewMsg = biometricsAuthenticationResult.message
                            // 1.5秒後自動關閉
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                withAnimation {
                                    showAlertView = false
                                    isChargingBiometricsPowerOffShowingBottomSheet = false
                                    showTabBar(true)
                                }
                            }
                        }
                    }
                    
                }, twoBtnAction: {
                    isChargingBiometricsPowerOffShowingBottomSheet = false
                    showTabBar(true)
                })), onDismiss: {
                    isChargingBiometricsPowerOffShowingBottomSheet = false
                    showTabBar(true)
                })
                
                //充電中，進行關機 (無啟用生物辨識，輸入密碼樣式)
                BottomSheet(isShowing: $isChargingPowerOffShowingBottomSheet, content: AnyView(oneTextFieldBottomSheetContentView(titleContent: "ChargingShutdownWarning".localized(), oneBtnText: "InterruptAndShutdown".localized(), twoBtnText: "Cancel".localized(), placeholder: "EnterPassword".localized(), isPassword: true, oneBtnColor: Color(red: 245/255, green: 84/255, blue: 84/255), oneBtnAction: { input, setError, setErrorMsg in
                    if input.isEmpty {
                        setError(true)  // 設置錯誤狀態為 true
                        setErrorMsg("PasswordNotEntered".localized())
                    }else{
                        sModel.checkPwTf = input
                        Task {
                            //密碼驗證
                            let result = await sModel.pwAuthentication()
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
                                    // 發出關機命令
                                    let result = await dModel.updateSingleDevice(deviceCode: currentSelectDeviceCode, mode: 2)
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
                                            showAlertView = true
                                            showAlertViewMsg = "ExecuteSuccess".localized()
                                            // 1.5秒後自動關閉
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                                withAnimation {
                                                    showAlertView = false
                                                    hModel.mqttConnect()
                                                    isChargingPowerOffShowingBottomSheet = false
                                                    finishChargerFlag = true
                                                    showTabBar(true)
                                                }
                                            }
                                            
                                        }else{
                                            setError(true)  // 設置錯誤狀態為 true
                                            setErrorMsg(result.message)
                                        }
                                    }
                                }else{
                                    setError(true)  // 設置錯誤狀態為 true
                                    setErrorMsg(result.message)
                                }
                            }
                        }
                    }
                }, twoBtnAction: {
                    hModel.mqttConnect()
                    isChargingPowerOffShowingBottomSheet = false
                    showTabBar(true)
                })), onDismiss: {
                    hModel.mqttConnect()
                    showTabBar(true)
                })
                
                //(有預約功能)充電中，進行關機(取消預約單) (生物辨識)
                BottomSheet(isShowing: $isChargingBiometricsPowerOffShowingBottomSheetByReservation, content: AnyView(TextAndTwoBtnBottomSheet(titleContent: "ChargingShutdownWarning".localized(), oneBtnText: "InterruptAndShutdown", twoBtnText: "Cancel", oneBtnColor: Color(red: 245/255, green: 84/255, blue: 84/255), oneBtnAction: {
                    Task {
                        let biometricsAuthenticationResult = await lModel.performBiometricsAuthentication()
                        if biometricsAuthenticationResult.isOK {
                            let authenticationResult = await sModel.pwAuthenticationByBiometrics()
                            if authenticationResult.isSuccess {
                                let cancelResult = await rModel.fetchCancelReservation(aReservationId: currentNextReservationId)
                                if cancelResult.isLogout {
                                    // true -> Refresh Token 過期 -> 重新登入
                                    let aRtoken = authManager.getRefreshToken() ?? ""
                                    let aEmail = authManager.getUserName() ?? ""
                                    _ = await TokenManager.shared.performLogout(rToken: aRtoken, aEmail: aEmail)
                                    showAlertView = true
                                    showAlertViewMsg = cancelResult.message
                                    // 1.5秒後自動關閉
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                        withAnimation {
                                            showAlertView = false
                                            session.logout()
                                        }
                                    }
                                }else{
                                    if cancelResult.isSuccess == true {
                                        showAlertView = true
                                        showAlertViewMsg = cancelResult.cancelReservationData?.message ?? ""
                                        // 1.5秒後自動關閉
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                            withAnimation {
                                                showAlertView = false
                                                isChargingBiometricsPowerOffShowingBottomSheetByReservation = false
                                                finishChargerFlag = true
                                                showTabBar(true)
                                            }
                                        }
                                        
                                    }else{
                                        showAlertView = true
                                        showAlertViewMsg = cancelResult.message
                                        // 1.5秒後自動關閉
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                            withAnimation {
                                                showAlertView = false
                                            }
                                        }
                                    }
                                }
                                
                                
                            }else{
                                showAlertView = true
                                showAlertViewMsg = authenticationResult.message
                                // 1.5秒後自動關閉
                                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                    withAnimation {
                                        showAlertView = false
                                    }
                                }
                            }
                        }else{
                            showAlertView = true
                            showAlertViewMsg = biometricsAuthenticationResult.message
                            // 1.5秒後自動關閉
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                withAnimation {
                                    showAlertView = false
                                    isChargingBiometricsPowerOffShowingBottomSheetByReservation = false
                                    showTabBar(true)
                                }
                            }
                        }
                    }
                    
                }, twoBtnAction: {
                    isChargingBiometricsPowerOffShowingBottomSheetByReservation = false
                    showTabBar(true)
                })), onDismiss: {
                    isChargingBiometricsPowerOffShowingBottomSheetByReservation = false
                    showTabBar(true)
                })
                
                
                //(有預約功能)充電中，進行關機(取消預約單) (無啟用生物辨識，輸入密碼樣式)
                BottomSheet(isShowing: $isChargingPowerOffShowingBottomSheetByReservation, content: AnyView(oneTextFieldBottomSheetContentView(titleContent: "ChargingShutdownWarning".localized(), oneBtnText: "InterruptAndShutdown".localized(), twoBtnText: "Cancel".localized(), placeholder: "EnterPassword".localized(), isPassword: true, oneBtnColor: Color(red: 245/255, green: 84/255, blue: 84/255), oneBtnAction: { input, setError, setErrorMsg in
                    if input.isEmpty {
                        setError(true)  // 設置錯誤狀態為 true
                        setErrorMsg("PasswordNotEntered".localized())
                    }else{
                        sModel.checkPwTf = input
                        Task {
                            //密碼驗證
                            let result = await sModel.pwAuthentication()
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
                                    let cancelResult = await rModel.fetchCancelReservation(aReservationId: currentNextReservationId)
                                    if cancelResult.isLogout {
                                        // true -> Refresh Token 過期 -> 重新登入
                                        let aRtoken = authManager.getRefreshToken() ?? ""
                                        let aEmail = authManager.getUserName() ?? ""
                                        _ = await TokenManager.shared.performLogout(rToken: aRtoken, aEmail: aEmail)
                                        showAlertView = true
                                        showAlertViewMsg = cancelResult.message
                                        // 1.5秒後自動關閉
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                            withAnimation {
                                                showAlertView = false
                                                session.logout()
                                            }
                                        }
                                    }else{
                                        if cancelResult.isSuccess == true {
                                            showAlertView = true
                                            showAlertViewMsg = cancelResult.cancelReservationData?.message ?? ""
                                            // 1.5秒後自動關閉
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                                withAnimation {
                                                    showAlertView = false
                                                    hModel.mqttConnect()
                                                    isChargingPowerOffShowingBottomSheetByReservation = false
                                                    finishChargerFlag = true
                                                    showTabBar(true)
                                                }
                                            }
                                            
                                        }else{
                                            showAlertView = true
                                            showAlertViewMsg = cancelResult.message
                                            // 1.5秒後自動關閉
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                                withAnimation {
                                                    showAlertView = false
                                                }
                                            }
                                        }
                                    }
                                    
                                    
                                }else{
                                    setError(true)  // 設置錯誤狀態為 true
                                    setErrorMsg(result.message)
                                }
                            }
                        }
                    }
                }, twoBtnAction: {
                    hModel.mqttConnect()
                    isChargingPowerOffShowingBottomSheetByReservation = false
                    showTabBar(true)
                })), onDismiss: {
                    hModel.mqttConnect()
                    showTabBar(true)
                })
                
            }
            .onAppear {
                showTabBar(true) //顯示TabBar
                
                executeMode = hModel.mode
                //處理有開啟預約功能
                if hModel.reservationEnabled == "1" {
                    //且關機
                    if hModel.mode == 3 {
                        executeMode = 0
                    }else if hModel.mode == 0 || hModel.mode == 5 {
                        executeMode = 7
                    }
                }
                
                if hModel.mqttInitError == "initialize_error" {
                    session.logout()
                    return
                }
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
                                isLoading = false
                                let chargers:[MultipleChargerData] = result.multipleDeviceData?.chargers ?? []
                                devices = chargers
                                // 任一裝置 reservation_enabled == true 即顯示預約 tab
                                reservationFlag.isEnabled = chargers.contains { $0.reservation_enabled == true }
                                //判斷是否選擇過裝置
                                let isSelect = UserDefaults.EvInfo.boolValue(for: .E11) ?? false
                                if !isSelect {
                                    currentSelectDeviceCode = devices[0].device_code ?? ""
                                    currentSelectChargerName = devices[0].charger_name ?? ""
                                    currentSelectMacAddress = devices[0].mac_address ?? ""
                                    currentSelectSpaceID = devices[0].space_id ?? 0
                                    UserDefaults.EvInfo.save(value: true, forKey: .E11)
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
                                        // 沒有吻合 → 改選第一台
                                        switchSelectedDevice(deviceCode: devices[0].device_code ?? "",
                                                             chargerName: devices[0].charger_name ?? "",
                                                             macAddress: devices[0].mac_address ?? "",
                                                             spaceID: devices[0].space_id ?? 0)
                                    }
                                }
                                print("c_deviceCode = \(currentSelectDeviceCode)")
                                print("c_ChargerName = \(currentSelectChargerName)")
                                print("c_MacAddress = \(currentSelectMacAddress)")
                                print("c_SpaceID = \(currentSelectSpaceID)")
                                persistSelectedDevice()
                                hModel.mqttConnect()
                                MqttManager.shared.onSuccessReceiveMqttMsg = {
                                    currentStartChagerTime = hModel.chagerStartTimeStr
                                    print("StartTime = \(currentStartChagerTime)")
                                }
                                MqttManager.shared.onErrorAlert = { massage in
                                    showAlertView = true
                                    showAlertViewMsg = massage
                                    // 1.5秒後自動關閉
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                        withAnimation {
                                            showAlertView = false
                                        }
                                    }
                                }
                                
                                // 用量紀錄、車位、預約、候補
                                reloadSelectedDeviceData()
                                
                            }else{
                                isScroll = true
                                isHaveDevice = false
                                isLoading = false
                                UserDefaults.EvInfo.remove(forKey: .E8)
                                reservationFlag.isEnabled = false
                            }
                            
                            
                        }else{
                            isHaveDevice = false
                            isScroll = true
                            isLoading = false
                            reservationFlag.isEnabled = false
                            //暫時解法
                            if result.message != "使用者未綁定電表!" {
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
                    
                    // 傳送推播金鑰
                    let fcmTokenResult = await hModel.sendFCMToken()
                    if fcmTokenResult.isSuccess {
                        print("FCM Token 寫入成功")
                    }else{
                        print("FCM Token 寫入失敗 => \(fcmTokenResult.message)")
                    }
                }
                
            }
            .onChange(of: hModel.mode) { newValue in
                print("newValue = \(newValue)")
                //充電中 -> 充電完成
                completeMessage = hModel.complete_message
                if completeMessage == "charging_complete" {
                    completeEndDate = hModel.complete_endDate
                    completeDuration = hModel.complete_duration
                    completekWh = hModel.complete_kWh
                    completeAvgPower = hModel.complete_avgPower
                    completeFee = hModel.complete_fee
                    showChargerFinishAlertView = true
                    finishChargerFlag = false
                    fetchSummaryHistory(deviceCode: currentSelectDeviceCode)
                }
                
                
                // 關機
                if newValue == 3 {
                    powerOffFlag = false
                }else{
                    powerOnFlag = false
                }
  
                currentStartChagerTime = hModel.chagerStartTimeStr
                
                //處理主頁面是否可以滑動
                switch newValue {
                case 0:
                    isScroll = false
                    break
                case 1:
                    isScroll = false
                    break
                case 2:
                    isScroll = false
                    break
                case 3:
                    if hModel.reservationEnabled == "1" {
                        isScroll = false
                    }else{
                        isScroll = true
                    }
                    break
                case 4:
                    isScroll = true
                    break
                case 5:
                    isScroll = false
                    break
                case 6:
                    isScroll = false
                    break
                    
                default:
                    isScroll = false
                    break
                }
            }
            .onChange(of: path) { newValue in
                if newValue.isEmpty  {
                    // 回到首頁了！可以在這裡觸發 action
                    showTabBar(true)
                }
            }
            .onChange(of: hModel.mode) { newValue in
                executeMode = newValue          // 後續同步
                //處理有開啟預約功能
                if hModel.reservationEnabled == "1" {
                    //且關機
                    if hModel.mode == 3 {
                        executeMode = 0
                    }else if hModel.mode == 0 || hModel.mode == 5 {
                        executeMode = 7
                    }
                }
            }
            //收到新車位的第一筆 MQTT 狀態（含失敗通知）就結束切換 loading
            .onChange(of: hModel.modeUpdateID) { _ in
                stopSwitchingLoading()
            }
            // 30 秒靜默刷新預約 / 候補 / next-event
            // 車位、畫面狀態、前景與否任一改變都會重新計時；切到其他 tab 時 HomeInfoView 被移除，Task 自動取消
            .task(id: silentRefreshKey) {
                await runSilentRefreshLoop()
            }
            // 回到前景先立即刷新一次
            .onChange(of: scenePhase) { phase in
                if phase == .active {
                    Task { await silentRefresh() }
                }
            }
            // 用 overlay 蓋在最上層
            .overlay {
                if showAlertView {
                    // Alert 本體
                    AlertView(alertMessage: showAlertViewMsg)
                        .transition(.opacity) // 動畫效果
                        .zIndex(1) // 確保在最上層
                }
            }
            .animation(.easeInOut, value: showAlertView)
            
            // 用 overlay 蓋在最上層
            .overlay {
                if showChargerFinishAlertView {
                    // Alert 本體
                    ChargerFinishAlertView(finishDateTime: completeEndDate, totalDuration: completeDuration, powerConsumption: completekWh, averagePower: completeAvgPower, deductedAmount: completeFee, backAction: {
                        showChargerFinishAlertView = false
                        finishChargerFlag = false
                    })
                        .transition(.opacity) // 動畫效果
                        .zIndex(1) // 確保在最上層
                }
            }
            .animation(.easeInOut, value: showChargerFinishAlertView)
            
            // 用 overlay 蓋在最上層
            .overlay {
                if powerOffFlag {
                    // Alert 本體
                    AlertLoadingView(alertMessage: "ClosingCharger".localized())
                        .transition(.opacity) // 動畫效果
                        .zIndex(1) // 確保在最上層
                }
            }
            .animation(.easeInOut, value: powerOffFlag)
            
            // 用 overlay 蓋在最上層
            .overlay {
                if powerOnFlag {
                    // Alert 本體
                    AlertLoadingView(alertMessage: "OpeningCharger".localized())
                        .transition(.opacity) // 動畫效果
                        .zIndex(1) // 確保在最上層
                }
            }
            .animation(.easeInOut, value: powerOnFlag)
        }
    }
    
    //MARK: - Subviews
    
    fileprivate func combinationAllStateViewSwitch(mode:DeviceMode) -> some View  {
        VStack {
            switch mode {
            case .loading_data:
                Group {
                    //待機中
                    
                    // <-----充電狀態----->
                    HStack (alignment: .lastTextBaseline){
                        Spacer()
                            .frame(width: 10)
                        SkeletonView(height: 50)
                            .frame(width: 150)
                        Spacer()
                    }
                    Spacer()
                        .frame(height: 20)
                    
                    // <-----金額及儲值----->
                    HStack {
                        Spacer()
                            .frame(width: 10)
                        SkeletonView(height: 60,cornerRadius: 23.5)
                        
                        Spacer()
                            .frame(width: isIPad ? 360 : 90)
                    }
                    Spacer()
                        .frame(height: 50)
                    // <-----用電資訊----->
                    HStack {
                        Spacer()
                            .frame(width: 20)
                        SkeletonView(height: 25,cornerRadius: 8)
                            .frame(width: 160)
                        Spacer()
                    }
                    
                    HStack {
                        Spacer()
                            .frame(width: 20)
                        SkeletonView(height:150,cornerRadius: 30)
                        Spacer()
                            .frame(width: 20)
                    }
                
                    Spacer()
                        .frame(height: 50)
                    // <-----歷史用電資訊----->
                    HStack {
                        Spacer()
                            .frame(width: 20)
                        Text("HistoryElectricity")
                            .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                        Spacer()
                    }
                    
                    
                    LazyVGrid(columns: columns, spacing: 20) {
                        ZStack {
                            SkeletonView(height: 128, cornerRadius: 30)
                        }
                        ZStack {
                            SkeletonView(height: 128, cornerRadius: 30)
                        }
                        ZStack {
                            SkeletonView(height: 128, cornerRadius: 30)
                        }
                        ZStack {
                            SkeletonView(height: 128, cornerRadius: 30)
                        }
                    }
                    .padding()
                    
                    
                    Spacer()
                        .frame(height: 60)
                }
            case .standby:
                Group {
                    //待機中
                    
                    // <-----充電狀態----->
                    HStack (alignment: .lastTextBaseline){
                        Spacer()
                            .frame(width: 10)
                        Text("StatusStandby")
                            .foregroundStyle(.white)
                            .font(.system(size: 50, weight: .medium))
                            .bold()
                        Spacer()
                    }
                    .trackHomeStatusTitle("StatusStandby")
                    Spacer()
                        .frame(height: 20)
                    
                    // <-----金額及儲值----->
                    HStack {
                        Spacer()
                            .frame(width: 10)
                        ZStack {
                            RoundedRectangle(cornerRadius: 23.5)
                                .fill(grayColorHalfOpacity)
                                .frame(height: 60)
                            HStack {
                                Spacer()
                                    .frame(width: 25)
                                Image("MainPiggyBank")
                                    .foregroundStyle(Color.white)
                                Text("$\(formatAmount(Double(hModel.creditValue) ?? 0.0))")
                                    .foregroundStyle(.white)
                                    .font(.title3)
                               
                                Spacer()
                                Button(action: {
                                    withAnimation {
                                        goNextCreditPage = true
                                        
                                        showTabBar(false)
                                    }
                                }, label: {
                                    Text("Credit")
                                        .frame(maxHeight: .infinity)
                                        .frame(width: 100)
                                        .foregroundStyle(Color.white)
                                        .background(
                                            Gradient(colors: [Color(red: 123/255, green: 88/255, blue: 219/255), Color(red: 123/255, green: 53/255, blue: 127/255)]),
                                            in: RoundedRectangle(
                                                cornerRadius: 16,
                                                style: .continuous
                                            )
                                        )
                                })
                                .padding(.leading,10)
                                .padding(.top,10)
                                .padding(.bottom,10)
                                Spacer()
                                    .frame(width: 20)
                            }
                        }
                        Spacer()
                            .frame(width: isIPad ? 360 : 90)
                    }
                    Spacer()
                        .frame(height: 50)
                    
                    // <-----預約資訊(判斷是否有預約) / 候補資訊(判斷是否有候補) 候補優先顯示----->
                    if hModel.reservationEnabled == "1" {
                        //候補資訊
                        if waitlistData != nil {
                            HStack {
                                Spacer()
                                    .frame(width: 20)
                                Text("當前候補")
                                    .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                                Spacer()
                            }
                            ZStack {
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(Color.clear)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 20)
                                            .stroke(LinearGradient(
                                                gradient: Gradient(colors: [Color(red: 96/255, green: 188/255, blue: 229/255), Color(red: 114/255, green: 83/255, blue: 199/255)]),
                                                startPoint: .top,
                                                endPoint: .bottom
                                            ), lineWidth: 2)
                                    )
                                    .frame(height: 90)
                                HStack {
                                    Spacer()
                                        .frame(width: 30)
                                    VStack (alignment: .leading){
                                        Spacer()
                                            .frame(height: 15)
                                        Text("\(waitlistData?.date ?? "") \(waitlistData?.end_time ?? "") 停止候補")
                                            .font(.body)
                                            .foregroundStyle(Color.white)
                                        Spacer()
                                            .frame(height: 10)
                                        Text("前方等待人數：\(String(waitlistData?.ahead_count ?? 0))人")
                                            .foregroundStyle(Color.white)
                                            .font(.body)
                                        Spacer()
                                            .frame(height: 15)
                                    }
                                    Spacer()
                                    Image("CaretRight")
                                    Spacer()
                                        .frame(width : 20)
                                }
                            }
                            // 背景是 Color.clear 不吃點擊，需指定整塊圓角矩形為點擊範圍
                            .contentShape(RoundedRectangle(cornerRadius: 20))
                            .padding(EdgeInsets(top: 0, leading: 12, bottom: 5, trailing: 12))
                            .onTapGesture {
                                selectedWaitlistData = waitlistData
                                goNextWaitlistDetailPage = true
                                showTabBar(false)
                            }
                            Spacer()
                                .frame(height: 30)
                        }else{
                            //預約資訊
                            if reservationList.count != 0 {
                                HStack {
                                    Spacer()
                                        .frame(width: 20)
                                    Text("下一個預約時間")
                                        .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                                    Spacer()
                                }
                                ZStack {
                                    RoundedRectangle(cornerRadius: 20)
                                        .fill(LinearGradient(
                                            gradient: Gradient(colors: [
                                                Color(red: 98/255, green: 86/255, blue: 228/255).opacity(0.5),Color(red:  62/255, green: 162/255, blue: 192/255).opacity(0.5)
                                                
                                            ]),
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        ))
                                        .frame(height: 90)
                                    HStack {
                                        Spacer()
                                            .frame(width: 30)
                                        VStack (alignment: .leading){
                                            Spacer()
                                                .frame(height: 15)
                                            Text("\(reservationList[0].date ?? "") \(reservationList[0].start_time ?? "")")
                                                .font(.body)
                                                .foregroundStyle(Color.white)
                                            Spacer()
                                                .frame(height: 10)
                                            Text("預約時長：\(calculateDuration(start: reservationList[0].start_time ?? "", end: reservationList[0].end_time ?? "") ?? "")")
                                                .foregroundStyle(Color.white)
                                                .font(.body)
                                            Spacer()
                                                .frame(height: 15)
                                        }
                                        Spacer()
                                        Image("CaretRight")
                                        Spacer()
                                            .frame(width : 20)
                                    }
                                }
                                .padding(EdgeInsets(top: 0, leading: 12, bottom: 5, trailing: 12))
                                .onTapGesture {
                                    selectedReservationDetail = reservationList.first
                                    goNextReservationDetailPage = true
                                    showTabBar(false)
                                }
                                Spacer()
                                    .frame(height: 30)
                            }
                        }
                    }

                    // <-----用電資訊----->
                    HStack {
                        Spacer()
                            .frame(width: 20)
                        Text("CurrentRate")
                            .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                        Text("$\(hModel.rateValue)")
                            .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                        Text("CurrencyUnit".localized()+"/" + "ElectricityUnit".localized())
                            .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                        Spacer()
                    }
                    
                    if isIPad {
                        standbyPowerInfoView_iPad()
                    }else{
                        standbyPowerInfoView()
                    }
                    
                    Spacer()
                        .frame(height: 50)
                    // <-----歷史用電資訊----->
                    HStack {
                        Spacer()
                            .frame(width: 20)
                        Text("HistoryElectricity")
                            .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                        Spacer()
                    }
                    historyPowerInfoView()
                    Spacer()
                        .frame(height: 80)
                }
            case .charging:
                Group {
                    //充電中
                    // <-----充電狀態----->
                    HStack (alignment: .lastTextBaseline){
                        Spacer()
                            .frame(width: 10)
                        Text("StatusCharging")
                            .foregroundStyle(LinearGradient(
                                gradient: Gradient(colors: [
                                    Color(red:  96/255, green: 188/255, blue: 229/255),
                                    Color(red: 114/255, green: 83/255, blue: 199/255)
                                ]),
                                startPoint: .top,
                                endPoint: .bottom
                            ))
                            .font(.system(size: 50, weight: .medium))
                            .bold()
                        Spacer()
                            .frame(width: 10)
                        //預約充電的結束時間
                        chargingEndTimeText()
                        Spacer()
                    }
                    .trackHomeStatusTitle("StatusCharging")
                    // 掛在單一 view 上，不掛在 Group（Group 的 onAppear 會對每個子 view 各觸發一次）
                    .onAppear {
                        fetchNextEventData()
                    }
                    .onChange(of: currentSelectDeviceCode) { _ in
                        fetchNextEventData()
                    }
                    Spacer()
                        .frame(height: 20)
                    
                    // <-----金額及儲值----->
                    HStack {
                        Spacer()
                            .frame(width: 10)
                        ZStack {
                            RoundedRectangle(cornerRadius: 23.5)
                                .fill(grayColorHalfOpacity)
                                .frame(height: 60)
                            HStack {
                                Spacer()
                                    .frame(width: 25)
                                Image("MainPiggyBank")
                                    .foregroundStyle(Color.white)
                                Spacer()
                                    .frame(width: 15)
                                Text("$\(formatAmount(Double(hModel.creditValue) ?? 0.0))")
                                    .foregroundStyle(.white)
                                    .font(.title3)
                                
                                Spacer()
                                
                                Button(action: {
                                    withAnimation {
                                        goNextCreditPage = true
                                        
                                        showTabBar(false)
                                    }
                                }, label: {
                                    Text("Credit")
                                        .frame(maxHeight: .infinity)
                                        .frame(width: 100)
                                        .foregroundStyle(Color.white)
                                        .background(
                                            Gradient(colors: [Color(red: 123/255, green: 88/255, blue: 219/255), Color(red: 123/255, green: 53/255, blue: 127/255)]),
                                            in: RoundedRectangle(
                                                cornerRadius: 16,
                                                style: .continuous
                                            )
                                        )
                                })
                                .padding(.leading,10)
                                .padding(.top,10)
                                .padding(.bottom,10)
                                Spacer()
                                    .frame(width: 20)
                            }
                        }
                        Spacer()
                            .frame(width: isIPad ? 360 : 90)
                    }
                    Spacer()
                        .frame(height: 50)
                    
                    // <-----預約資訊(判斷是否有預約) / 候補資訊(判斷是否有候補) 候補優先顯示----->
                    if hModel.reservationEnabled == "1" {
                        //候補資訊
                        if waitlistData != nil {
                            HStack {
                                Spacer()
                                    .frame(width: 20)
                                Text("當前候補")
                                    .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                                Spacer()
                            }
                            ZStack {
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(Color.clear)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 20)
                                            .stroke(LinearGradient(
                                                gradient: Gradient(colors: [Color(red: 96/255, green: 188/255, blue: 229/255), Color(red: 114/255, green: 83/255, blue: 199/255)]),
                                                startPoint: .top,
                                                endPoint: .bottom
                                            ), lineWidth: 2)
                                    )
                                    .frame(height: 90)
                                HStack {
                                    Spacer()
                                        .frame(width: 30)
                                    VStack (alignment: .leading){
                                        Spacer()
                                            .frame(height: 15)
                                        Text("\(waitlistData?.date ?? "") \(waitlistData?.end_time ?? "") 停止候補")
                                            .font(.body)
                                            .foregroundStyle(Color.white)
                                        Spacer()
                                            .frame(height: 10)
                                        Text("前方等待人數：\(String(waitlistData?.ahead_count ?? 0))人")
                                            .foregroundStyle(Color.white)
                                            .font(.body)
                                        Spacer()
                                            .frame(height: 15)
                                    }
                                    Spacer()
                                    Image("CaretRight")
                                    Spacer()
                                        .frame(width : 20)
                                }
                            }
                            // 背景是 Color.clear 不吃點擊，需指定整塊圓角矩形為點擊範圍
                            .contentShape(RoundedRectangle(cornerRadius: 20))
                            .padding(EdgeInsets(top: 0, leading: 12, bottom: 5, trailing: 12))
                            .onTapGesture {
                                selectedWaitlistData = waitlistData
                                goNextWaitlistDetailPage = true
                                showTabBar(false)
                            }
                            Spacer()
                                .frame(height: 30)
                        }else{
                            //預約資訊
                            if reservationList.count != 0 {
                                HStack {
                                    Spacer()
                                        .frame(width: 20)
                                    Text("下一個預約時間")
                                        .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                                    Spacer()
                                }
                                ZStack {
                                    RoundedRectangle(cornerRadius: 20)
                                        .fill(LinearGradient(
                                            gradient: Gradient(colors: [
                                                Color(red: 98/255, green: 86/255, blue: 228/255).opacity(0.5),Color(red:  62/255, green: 162/255, blue: 192/255).opacity(0.5)
                                                
                                            ]),
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        ))
                                        .frame(height: 90)
                                    HStack {
                                        Spacer()
                                            .frame(width: 30)
                                        VStack (alignment: .leading){
                                            Spacer()
                                                .frame(height: 15)
                                            Text("\(reservationList[0].date ?? "") \(reservationList[0].start_time ?? "")")
                                                .font(.body)
                                                .foregroundStyle(Color.white)
                                            Spacer()
                                                .frame(height: 10)
                                            Text("預約時長：\(calculateDuration(start: reservationList[0].start_time ?? "", end: reservationList[0].end_time ?? "") ?? "")")
                                                .foregroundStyle(Color.white)
                                                .font(.body)
                                            Spacer()
                                                .frame(height: 15)
                                        }
                                        Spacer()
                                        Image("CaretRight")
                                        Spacer()
                                            .frame(width : 20)
                                    }
                                }
                                .padding(EdgeInsets(top: 0, leading: 12, bottom: 5, trailing: 12))
                                .onTapGesture {
                                    selectedReservationDetail = reservationList.first
                                    goNextReservationDetailPage = true
                                    showTabBar(false)
                                }
                                Spacer()
                                    .frame(height: 30)
                            }
                        }
                    }
                    
                    
                    // <-----用電資訊----->
                    HStack {
                        Spacer()
                            .frame(width: 20)
                        Text("CurrentRate")
                            .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                        Text("$\(hModel.rateValue)")
                            .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                        Text("CurrencyUnit".localized()+"/" + "ElectricityUnit".localized())
                            .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                        Spacer()
                    }
                    if finishChargerFlag {
                        chargingPowerFinishLoadingView()
                    }else{
                        chargingPowerInfoView()
                    }
                    Spacer()
                        .frame(height: 50)
                    // <-----歷史用電資訊----->
                    HStack {
                        Spacer()
                            .frame(width: 20)
                        Text("HistoryElectricity")
                            .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                        Spacer()
                    }
                    historyPowerInfoView()
                    Spacer()
                        .frame(height: 80)
                }
            case .abnormal:
                Group {
                    //異常中
                    // <-----充電狀態----->
                    HStack (alignment: .lastTextBaseline){
                        Spacer()
                            .frame(width: 10)
                        Text("StatusAbnormal")
                            .foregroundStyle(LinearGradient(
                                gradient: Gradient(colors: [
                                    Color(red:  249/255, green: 122/255, blue: 122/255),
                                    Color(red: 228/255, green: 83/255, blue: 83/255)
                                ]),
                                startPoint: .top,
                                endPoint: .bottom
                            ))
                            .font(.system(size: 50, weight: .medium))
                            .bold()
                        Spacer()
                    }
                    .trackHomeStatusTitle("StatusAbnormal")
                    Spacer()
                        .frame(height: 20)
                    
                    // <-----金額及儲值----->
                    HStack {
                        Spacer()
                            .frame(width: 10)
                        ZStack {
                            RoundedRectangle(cornerRadius: 23.5)
                                .fill(grayColorHalfOpacity)
                                .frame(height: 60)
                            HStack {
                                Spacer()
                                    .frame(width: 25)
                                Image("MainPiggyBank")
                                    .foregroundStyle(Color.white)
                                Text("$\(formatAmount(Double(hModel.creditValue) ?? 0.0))")
                                    .foregroundStyle(.white)
                                    .font(.title3)
                                Spacer()
                                
                            }
                        }
                        Spacer()
                            .frame(width: isIPad ? 360 : 90)
                    }
                    Spacer()
                        .frame(height: 50)
                    // <-----用電資訊----->
                    HStack {
                        Spacer()
                            .frame(width: 20)
                        Text("CurrentRate")
                            .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                        Text("$\(hModel.rateValue)")
                            .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                        Text("CurrencyUnit".localized()+"/" + "ElectricityUnit".localized())
                            .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                        Spacer()
                    }
                    
                    errorPowerInfoView()
                    Spacer()
                        .frame(height: 50)
                    // <-----歷史用電資訊----->
                    HStack {
                        Spacer()
                            .frame(width: 20)
                        Text("HistoryElectricity")
                            .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                        Spacer()
                    }
                    historyPowerInfoView()
                    Spacer()
                        .frame(height: 80)
                }
            case .shutdown:
                Group {
                    //關機
                    // <-----充電狀態----->
                    HStack (alignment: .lastTextBaseline){
                        Spacer()
                            .frame(width: 10)
                        Text("StatusPowerOff")
                            .foregroundStyle(LinearGradient(
                                gradient: Gradient(colors: [
                                    Color(red:  255/255, green: 255/255, blue: 255/255),
                                    Color(red: 153/255, green: 153/255, blue: 153/255)
                                ]),
                                startPoint: .top,
                                endPoint: .bottom
                            ))
                            .font(.system(size: 50, weight: .medium))
                            .bold()
                        Spacer()
                    }
                    .trackHomeStatusTitle("StatusPowerOff")
                    Spacer()
                        .frame(height: 20)
                    
                    // <-----金額及儲值----->
                    HStack {
                        Spacer()
                            .frame(width: 10)
                        ZStack {
                            RoundedRectangle(cornerRadius: 23.5)
                                .fill(grayColorHalfOpacity)
                                .frame(height: 60)
                            HStack {
                                Spacer()
                                    .frame(width: 25)
                                Image("MainPiggyBank")
                                    .foregroundStyle(Color.white)
                                Spacer()
                                    .frame(width: 15)
                                Text("$\(formatAmount(Double(hModel.creditValue) ?? 0.0))")
                                    .foregroundStyle(.white)
                                    .font(.title3)
                                Spacer()
                                Button(action: {
                                    withAnimation {
                                        goNextCreditPage = true
                                        
                                        showTabBar(false)
                                    }
                                }, label: {
                                    Text("Credit")
                                        .frame(maxHeight: .infinity)
                                        .frame(width: 100)
                                        .foregroundStyle(Color.white)
                                        .background(
                                            Gradient(colors: [Color(red: 123/255, green: 88/255, blue: 219/255), Color(red: 123/255, green: 53/255, blue: 127/255)]),
                                            in: RoundedRectangle(
                                                cornerRadius: 16,
                                                style: .continuous
                                            )
                                        )
                                })
                                .padding(.leading,10)
                                .padding(.top,10)
                                .padding(.bottom,10)
                                Spacer()
                                    .frame(width: 20)
                            }
                        }
                        Spacer()
                            .frame(width: isIPad ? 360 : 90)
                    }
                    Spacer()
                        .frame(height: 50)
                    VStack {
                        Spacer()
                            .frame(height: 100)
                        Button(action: {
                            Task {
                                if Int(dModel.creditValue) ?? 0 <= 0 {
                                    showAlertView = true
                                    showAlertViewMsg = "目前餘額為0，無法進行開機，請先進行儲值"
                                    // 1.5秒後自動關閉
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                        withAnimation {
                                            showAlertView = false
                                        }
                                    }
                                }else{
                                    //判斷生物辨識登入是否使用
                                    let result = await lModel.checkBiometrics()
                                    if result.isOK {
                                        isBiometricsPowerOnShowingBottomSheet = true
                                        showTabBar(false)
                                    }else{
                                        hModel.mqttDisconnect()
                                        isPasswordPowerOnShowingBottomSheet = true
                                        showTabBar(false)
                                    }
                                }
                            }
                            
                        }, label: {
                            Image("PowerOn")
                        })
                    }.frame(maxHeight: .infinity, alignment: .bottom)
                }
            case .maintenance:
                Group {
                    //維護中
                    // <-----充電狀態----->
                    HStack (alignment: .lastTextBaseline){
                        Spacer()
                            .frame(width: 10)
                        Text("StatusMaintenance")
                            .foregroundStyle(LinearGradient(
                                gradient: Gradient(colors: [
                                    Color(red:  224/255, green: 165/255, blue: 106/255),
                                    Color(red: 218/255, green: 100/255, blue: 26/255)
                                ]),
                                startPoint: .top,
                                endPoint: .bottom
                            ))
                            .font(.system(size: 50, weight: .medium))
                            .bold()
                        Spacer()
                    }
                    .trackHomeStatusTitle("StatusMaintenance")
                    Spacer()
                        .frame(height: 20)
                    
                    // <-----金額及儲值----->
                    HStack {
                        Spacer()
                            .frame(width: 10)
                        ZStack {
                            RoundedRectangle(cornerRadius: 23.5)
                                .fill(grayColorHalfOpacity)
                                .frame(height: 60)
                            HStack {
                                Spacer()
                                    .frame(width: 25)
                                Image("MainPiggyBank")
                                    .foregroundStyle(Color.white)
                                Text("$\(formatAmount(Double(hModel.creditValue) ?? 0.0))")
                                    .foregroundStyle(.white)
                                    .font(.title3)
                                Spacer()
                                Button(action: {
                                    withAnimation {
                                        goNextCreditPage = true
                                        
                                        showTabBar(false)
                                    }
                                }, label: {
                                    Text("Credit")
                                        .frame(maxHeight: .infinity)
                                        .frame(width: 100)
                                        .foregroundStyle(Color.white)
                                        .background(
                                            Gradient(colors: [Color(red: 123/255, green: 88/255, blue: 219/255), Color(red: 123/255, green: 53/255, blue: 127/255)]),
                                            in: RoundedRectangle(
                                                cornerRadius: 16,
                                                style: .continuous
                                            )
                                        )
                                })
                                .padding(.leading,10)
                                .padding(.top,10)
                                .padding(.bottom,10)
                                Spacer()
                                    .frame(width: 20)
                            }
                        }
                        Spacer()
                            .frame(width: isIPad ? 360 : 90)
                    }
                    Spacer()
                        .frame(height: 50)
                    
                    VStack {
                        Spacer()
                            .frame(height: 80)
                        HStack {
                            Text("DeviceUnderMaintenance")
                                .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                        }
                        HStack {
                            Text("PleaseWaitPatiently")
                                .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                        }
                    }
                    
                }
            case .standby_free:
                Group {
                    //待機中-免費模式
                    
                    // <-----充電狀態----->
                    HStack (alignment: .lastTextBaseline){
                        Spacer()
                            .frame(width: 10)
                        Text("StatusStandby")
                            .foregroundStyle(.white)
                            .font(.system(size: 50, weight: .medium))
                            .bold()
                        Spacer()
                    }
                    .trackHomeStatusTitle("StatusStandby")
                    Spacer()
                        .frame(height: 20)
                    
                    // <-----金額及儲值----->
                    HStack {
                        Spacer()
                            .frame(width: 10)
                        ZStack {
                            RoundedRectangle(cornerRadius: 23.5)
                                .fill(grayColorHalfOpacity)
                                .frame(height: 60)
                            HStack {
                                Spacer()
                                    .frame(width: 25)
                                Image("MainPiggyBank")
                                    .foregroundStyle(Color.white)
                                Text("$\(formatAmount(Double(hModel.creditValue) ?? 0.0))")
                                    .foregroundStyle(.white)
                                    .font(.title3)
                                Spacer()
                                Button(action: {
                                    withAnimation {
                                        goNextCreditPage = true
                                        
                                        showTabBar(false)
                                    }
                                }, label: {
                                    Text("Credit")
                                        .frame(maxHeight: .infinity)
                                        .frame(width: 100)
                                        .foregroundStyle(Color.white)
                                        .background(
                                            Gradient(colors: [Color(red: 123/255, green: 88/255, blue: 219/255), Color(red: 123/255, green: 53/255, blue: 127/255)]),
                                            in: RoundedRectangle(
                                                cornerRadius: 16,
                                                style: .continuous
                                            )
                                        )
                                })
                                .padding(.leading,10)
                                .padding(.top,10)
                                .padding(.bottom,10)
                                Spacer()
                                    .frame(width: 20)
                            }
                        }
                        Spacer()
                            .frame(width: isIPad ? 360 : 90)
                    }
                    Spacer()
                        .frame(height: 50)
                    // <-----用電資訊----->
                    HStack {
                        Spacer()
                            .frame(width: 20)
                        Text("CurrentRate")
                            .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                        Text("FreePowerSupply")
                            .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                        Spacer()
                    }
                    
                    if isIPad {
                        standbyPowerInfoView_iPad()
                    }else{
                        standbyPowerInfoView()
                    }
                    Spacer()
                        .frame(height: 50)
                    // <-----歷史用電資訊----->
                    HStack {
                        Spacer()
                            .frame(width: 20)
                        Text("HistoryElectricity")
                            .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                        Spacer()
                    }
                    historyPowerInfoView()
                    Spacer()
                        .frame(height: 80)
                }
                
            case .charging_free:
                Group {
                    //充電中-免費模式
                    // <-----充電狀態----->
                    HStack (alignment: .lastTextBaseline){
                        Spacer()
                            .frame(width: 10)
                        Text("StatusCharging")
                            .foregroundStyle(LinearGradient(
                                gradient: Gradient(colors: [
                                    Color(red:  96/255, green: 188/255, blue: 229/255),
                                    Color(red: 114/255, green: 83/255, blue: 199/255)
                                ]),
                                startPoint: .top,
                                endPoint: .bottom
                            ))
                            .font(.system(size: 50, weight: .medium))
                            .bold()
                        Spacer()
                    }
                    .trackHomeStatusTitle("StatusCharging")
                    Spacer()
                        .frame(height: 20)
                    
                    // <-----金額及儲值----->
                    HStack {
                        Spacer()
                            .frame(width: 10)
                        ZStack {
                            RoundedRectangle(cornerRadius: 23.5)
                                .fill(grayColorHalfOpacity)
                                .frame(height: 60)
                            HStack {
                                Spacer()
                                    .frame(width: 25)
                                Image("MainPiggyBank")
                                    .foregroundStyle(Color.white)
                                Spacer()
                                    .frame(width: 15)
                                Text("$\(formatAmount(Double(hModel.creditValue) ?? 0.0))")
                                    .foregroundStyle(.white)
                                    .font(.title3)
                                
                                Spacer()
                                
                                Button(action: {
                                    withAnimation {
                                        goNextCreditPage = true
                                        
                                        showTabBar(false)
                                    }
                                }, label: {
                                    Text("Credit")
                                        .frame(maxHeight: .infinity)
                                        .frame(width: 100)
                                        .foregroundStyle(Color.white)
                                        .background(
                                            Gradient(colors: [Color(red: 123/255, green: 88/255, blue: 219/255), Color(red: 123/255, green: 53/255, blue: 127/255)]),
                                            in: RoundedRectangle(
                                                cornerRadius: 16,
                                                style: .continuous
                                            )
                                        )
                                })
                                .padding(.leading,10)
                                .padding(.top,10)
                                .padding(.bottom,10)
                                Spacer()
                                    .frame(width: 20)
                            }
                        }
                        Spacer()
                            .frame(width: isIPad ? 360 : 90)
                    }
                    Spacer()
                        .frame(height: 50)
                    
                    
                    // <-----用電資訊----->
                    HStack {
                        Spacer()
                            .frame(width: 20)
                        Text("CurrentRate")
                            .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                        Text("FreePowerSupply")
                            .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                        Spacer()
                    }
                    chargingPowerInfoView()
                    Spacer()
                        .frame(height: 50)
                    // <-----歷史用電資訊----->
                    HStack {
                        Spacer()
                            .frame(width: 20)
                        Text("HistoryElectricity")
                            .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                        Spacer()
                    }
                    historyPowerInfoView()
                    Spacer()
                        .frame(height: 80)
                }
            case .wait_charging:
                Group {
                    //等待充電
                    
                    // <-----充電狀態----->
                    HStack (alignment: .lastTextBaseline){
                        Spacer()
                            .frame(width: 10)
                        Text("StatusWaitCharging")
                            .foregroundStyle(.white)
                            .font(.system(size: 50, weight: .medium))
                            .bold()
                        Spacer()
                            .frame(width: 10)
                        
                        //免費供電時不顯示
                        if hModel.mode != 5 {
                            noShowCountdownText()
                        }
                        
                        Spacer()
                    }
                    .trackHomeStatusTitle("StatusWaitCharging")
                    // MQTT 切成等待充電時這個區塊才會出現 → 此時取得這次預約的截止時間
                    // 並重抓我的預約：預約開始後該筆會從 my-list 移除，清單要跟著更新
                    // 掛在單一 view 上，不掛在 Group（Group 的 onAppear 會對每個子 view 各觸發一次）
                    .onAppear {
                        fetchNextEventData()
                        fetchReservationData()
                        waitlistDetail()
                    }
                    // 兩個車位都在等待充電時，切換車位不會重新 onAppear，要另外重抓
                    .onChange(of: currentSelectDeviceCode) { _ in
                        fetchNextEventData()
                    }
                    Spacer()
                        .frame(height: 20)
                    
                    // <-----金額及儲值----->
                    HStack {
                        Spacer()
                            .frame(width: 10)
                        ZStack {
                            RoundedRectangle(cornerRadius: 23.5)
                                .fill(grayColorHalfOpacity)
                                .frame(height: 60)
                            HStack {
                                Spacer()
                                    .frame(width: 25)
                                Image("MainPiggyBank")
                                    .foregroundStyle(Color.white)
                                Text("$\(formatAmount(Double(hModel.creditValue) ?? 0.0))")
                                    .foregroundStyle(.white)
                                    .font(.title3)
                               
                                Spacer()
                                Button(action: {
                                    withAnimation {
                                        goNextCreditPage = true
                                        
                                        showTabBar(false)
                                    }
                                }, label: {
                                    Text("Credit")
                                        .frame(maxHeight: .infinity)
                                        .frame(width: 100)
                                        .foregroundStyle(Color.white)
                                        .background(
                                            Gradient(colors: [Color(red: 123/255, green: 88/255, blue: 219/255), Color(red: 123/255, green: 53/255, blue: 127/255)]),
                                            in: RoundedRectangle(
                                                cornerRadius: 16,
                                                style: .continuous
                                            )
                                        )
                                })
                                .padding(.leading,10)
                                .padding(.top,10)
                                .padding(.bottom,10)
                                Spacer()
                                    .frame(width: 20)
                            }
                        }
                        Spacer()
                            .frame(width: isIPad ? 360 : 90)
                    }
                    Spacer()
                        .frame(height: 50)
                    
                    // <-----預約資訊(判斷是否有預約) / 候補資訊(判斷是否有候補) 候補優先顯示----->
                    if hModel.reservationEnabled == "1" {
                        //候補資訊
                        if waitlistData != nil {
                            HStack {
                                Spacer()
                                    .frame(width: 20)
                                Text("當前候補")
                                    .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                                Spacer()
                            }
                            ZStack {
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(Color.clear)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 20)
                                            .stroke(LinearGradient(
                                                gradient: Gradient(colors: [Color(red: 96/255, green: 188/255, blue: 229/255), Color(red: 114/255, green: 83/255, blue: 199/255)]),
                                                startPoint: .top,
                                                endPoint: .bottom
                                            ), lineWidth: 2)
                                    )
                                    .frame(height: 90)
                                HStack {
                                    Spacer()
                                        .frame(width: 30)
                                    VStack (alignment: .leading){
                                        Spacer()
                                            .frame(height: 15)
                                        Text("\(waitlistData?.date ?? "") \(waitlistData?.end_time ?? "") 停止候補")
                                            .font(.body)
                                            .foregroundStyle(Color.white)
                                        Spacer()
                                            .frame(height: 10)
                                        Text("前方等待人數：\(String(waitlistData?.ahead_count ?? 0))人")
                                            .foregroundStyle(Color.white)
                                            .font(.body)
                                        Spacer()
                                            .frame(height: 15)
                                    }
                                    Spacer()
                                    Image("CaretRight")
                                    Spacer()
                                        .frame(width : 20)
                                }
                            }
                            // 背景是 Color.clear 不吃點擊，需指定整塊圓角矩形為點擊範圍
                            .contentShape(RoundedRectangle(cornerRadius: 20))
                            .padding(EdgeInsets(top: 0, leading: 12, bottom: 5, trailing: 12))
                            .onTapGesture {
                                selectedWaitlistData = waitlistData
                                goNextWaitlistDetailPage = true
                                showTabBar(false)
                            }
                            Spacer()
                                .frame(height: 30)
                        }else{
                            //預約資訊
                            if reservationList.count != 0 {
                                HStack {
                                    Spacer()
                                        .frame(width: 20)
                                    Text("下一個預約時間")
                                        .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                                    Spacer()
                                }
                                ZStack {
                                    RoundedRectangle(cornerRadius: 20)
                                        .fill(LinearGradient(
                                            gradient: Gradient(colors: [
                                                Color(red: 98/255, green: 86/255, blue: 228/255).opacity(0.5),Color(red:  62/255, green: 162/255, blue: 192/255).opacity(0.5)
                                                
                                            ]),
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        ))
                                        .frame(height: 90)
                                    HStack {
                                        Spacer()
                                            .frame(width: 30)
                                        VStack (alignment: .leading){
                                            Spacer()
                                                .frame(height: 15)
                                            Text("\(reservationList[0].date ?? "") \(reservationList[0].start_time ?? "")")
                                                .font(.body)
                                                .foregroundStyle(Color.white)
                                            Spacer()
                                                .frame(height: 10)
                                            Text("預約時長：\(calculateDuration(start: reservationList[0].start_time ?? "", end: reservationList[0].end_time ?? "") ?? "")")
                                                .foregroundStyle(Color.white)
                                                .font(.body)
                                            Spacer()
                                                .frame(height: 15)
                                        }
                                        Spacer()
                                        Image("CaretRight")
                                        Spacer()
                                            .frame(width : 20)
                                    }
                                }
                                .padding(EdgeInsets(top: 0, leading: 12, bottom: 5, trailing: 12))
                                .onTapGesture {
                                    selectedReservationDetail = reservationList.first
                                    goNextReservationDetailPage = true
                                    showTabBar(false)
                                }
                                Spacer()
                                    .frame(height: 30)
                            }
                        }
                    }

                    // <-----用電資訊----->
                    HStack {
                        Spacer()
                            .frame(width: 20)
                        Text("CurrentRate")
                            .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                        if hModel.mode == 5 {
                            Text("FreePowerSupply")
                                .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                        }else{
                            Text("$\(hModel.rateValue)")
                                .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                            Text("CurrencyUnit".localized()+"/" + "ElectricityUnit".localized())
                                .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                        }
                        Spacer()
                    }
                    
                    if isIPad {
                        standbyPowerInfoView_iPad()
                    }else{
                        standbyPowerInfoView()
                    }
                    
                    Spacer()
                        .frame(height: 50)
                    // <-----歷史用電資訊----->
                    HStack {
                        Spacer()
                            .frame(width: 20)
                        Text("HistoryElectricity")
                            .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                        Spacer()
                    }
                    historyPowerInfoView()
                    Spacer()
                        .frame(height: 80)
                }
            }
        }
    }

    // 切換車位：開 HUD，收到新車位的 MQTT 狀態後關閉
    // 10 秒內沒收到（設備離線等）就自動關閉，避免卡住
    fileprivate func startSwitchingLoading() {
        stopSwitchingLoading()  // 連續切換時先收掉上一次的 HUD 與計時器
        switchingHUD = MBProgressHUD.showWait()
        let work = DispatchWorkItem { stopSwitchingLoading() }
        switchTimeoutWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 10, execute: work)
    }
    
    // 只關這次切換開的 HUD，不用 clearHUD()，以免關到同時進行中的 API 的 HUD
    fileprivate func stopSwitchingLoading() {
        switchTimeoutWork?.cancel()
        switchTimeoutWork = nil
        switchingHUD?.hide(animated: true)
        switchingHUD = nil
    }
    
    // 充電中旁的結束時間，例如「今日10:30結束」
    // 只在預約時段進行中（開始 ≤ 現在 < 結束）才顯示，避免把下一筆未來預約的結束時間帶出來
    fileprivate var chargingEndTimeString: String? {
        guard let reservation = nextReservation,
              reservation.device_code == currentSelectDeviceCode,
              let startString = reservation.start_datetime,
              let endString = reservation.end_datetime else { return nil }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        guard let start = formatter.date(from: startString),
              let end = formatter.date(from: endString) else { return nil }
        let now = Date()
        guard start <= now, now < end else { return nil }

        formatter.dateFormat = "HH:mm"
        let time = formatter.string(from: end)
        let calendar = Calendar.current
        if calendar.isDateInToday(end) {
            return "今日\(time)結束"
        } else if calendar.isDateInTomorrow(end) {
            return "明日\(time)結束"   // 跨日預約，例如 22:00 ~ 01:00
        }
        formatter.dateFormat = "M/d HH:mm"
        return "\(formatter.string(from: end))結束"
    }

    @ViewBuilder
    fileprivate func chargingEndTimeText() -> some View {
        if let text = chargingEndTimeString {
            Text(text)
                .foregroundStyle(.white)
                .font(.subheadline)
        }
    }

    // 未到場倒數顯示：每秒用「截止時間 − 現在」重算，歸零停在 00:00
    @ViewBuilder
    fileprivate func noShowCountdownText() -> some View {
        if let deadline = noShowDeadline {
            // 起點用現在：若用未來的 deadline 當起點，排程要到截止時才開始更新
            TimelineView(.periodic(from: .now, by: 1)) { context in
                Text(noShowRemainingString(deadline: deadline, now: context.date))
                    .foregroundStyle(.white)
                    .font(.subheadline)
            }
        } else {
            Text("00:00")
                .foregroundStyle(.white)
                .font(.subheadline)
        }
    }

    fileprivate func noShowRemainingString(deadline: Date, now: Date) -> String {
        let remaining = max(0, deadline.timeIntervalSince(now))
        let minutes = Int(remaining) / 60
        let seconds = Int(remaining) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    //充電中 用電資訊View
    fileprivate func chargingPowerInfoView () -> some View {
        
        ZStack {
            RoundedRectangle(cornerRadius: 30)
                .fill(grayColorHalfOpacity)
                .frame(height: 300)
            
            LazyVGrid(columns: columnsByChargingPower, spacing: 20) {
                ZStack {
                    VStack (alignment: .leading){
                        HStack {
                            Spacer()
                                .frame(width: 20)
                            Text("RealTimePower")
                                .foregroundColor(.white)
                                .bold()
                        }
                        Spacer()
                            .frame(height: 30)
                        HStack (alignment: .lastTextBaseline){
                            Spacer()
                                .frame(width: 20)
                            Text(processkWh(valueString: hModel.meterPowerValue))
                                .foregroundStyle(.white)
                                .font(.largeTitle)
                            Spacer()
                                .frame(width: 20)
                            Text("kW")
                                .foregroundStyle(.white)
                                .font(.callout)
                            Spacer()
                        }
                    }
                    
                }
                ZStack {
                    VStack (alignment: .leading){
                        HStack {
                            Spacer()
                                .frame(width: 25)
                            Text("CumulativeTime")
                                .foregroundColor(.white)
                                .bold()
                        }
                        Spacer()
                            .frame(height: 30)
                        HStack (alignment: .lastTextBaseline){
                            Spacer()
                                .frame(width: 25)
                            TimelineView(.animation) { context in
                                let elapsed = computeElapsedTime(at: context.date)
                                Text(timeString(from: elapsed))
                                    .foregroundStyle(.white)
                                    .font(.largeTitle)
                                    .onChange(of: elapsed) { value in
                                        currentStartChagerTimeDuration = value
                                    }
                            }
                            
                            Spacer()
                        }
                    }
                    
                }
                ZStack {
                    VStack (alignment: .leading){
                        HStack {
                            Spacer()
                                .frame(width: 20)
                            Text("ThisElectricity")
                                .foregroundColor(.white)
                                .bold()
                        }
                        Spacer()
                            .frame(height: 30)
                        HStack (alignment: .lastTextBaseline){
                            Spacer()
                                .frame(width: 20)
                            Text(processkWh(valueString: hModel.meterUseValue))
                                .foregroundStyle(.white)
                                .font(.largeTitle)
                            Spacer()
                                .frame(width: 15)
                            Text("ElectricityUnit")
                                .foregroundStyle(.white)
                                .font(.callout)
                            Spacer()
                        }
                    }
                    
                }
                ZStack {
                    VStack (alignment: .leading){
                        HStack {
                            Spacer()
                                .frame(width: 25)
                            Text("ThisEstimatedAmount")
                                .foregroundColor(.white)
                                .bold()
                        }
                        Spacer()
                            .frame(height: 30)
                        HStack (alignment: .lastTextBaseline){
                            Spacer()
                                .frame(width: 25)
                            Text(hModel.estimatedFee)
                                .foregroundStyle(.white)
                                .font(.largeTitle)
                            Spacer()
                                .frame(width: 25)
                            Text("CurrencyUnit")
                                .foregroundStyle(.white)
                                .font(.callout)
                            Spacer()
                        }
                    }
                    
                }
            }
            
            
        }
        .padding(EdgeInsets(top: 0, leading: 15, bottom: 0, trailing: 15))
    }
    
    //充電﻿完成﻿ ﻿轉場計算
    fileprivate func chargingPowerFinishLoadingView () -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 30)
                .fill(grayColorHalfOpacity)
                .frame(height: 300)
            
            VStack {
                ProgressView()
                    .controlSize(.large)
                    .tint(.white)
                Spacer()
                    .frame(height: 20)
                Text("﻿計算中")
                    .foregroundStyle(.white)
            }
        }
        .padding(EdgeInsets(top: 0, leading: 15, bottom: 0, trailing: 15))
    }
    

    fileprivate func errorPowerInfoView () -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 30)
                .fill(grayColorHalfOpacity)
                .frame(height: 150)
            
            HStack {
                Spacer()
                    .frame(width: 30)
                VStack (alignment: .leading){
                    Text("TodayElectricity")
                        .foregroundStyle(.white)
                    Spacer()
                        .frame(height: 20)
                    HStack (alignment: .lastTextBaseline){
                        Text("--")
                            .foregroundStyle(.white)
                            .font(.largeTitle)
                        Text("ElectricityUnit")
                            .foregroundStyle(.white)
                            .font(.callout)
                    }
                }
                Spacer()
                    .frame(width: 100)
                VStack (alignment: .leading){
                    Text("TodayAmount")
                        .foregroundStyle(.white)
                    Spacer()
                        .frame(height: 20)
                    HStack (alignment: .lastTextBaseline){
                        Text("--")
                            .foregroundStyle(.white)
                            .font(.largeTitle)
                        Text("CurrencyUnit")
                            .foregroundStyle(.white)
                            .font(.callout)
                    }
                }
                Spacer()
                    .frame(width: 30)
            }
        }.padding(EdgeInsets(top: 0, leading: 15, bottom: 0, trailing: 15))
    }
    
    fileprivate func standbyPowerInfoView () -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 30)
                .fill(grayColorHalfOpacity)
                .frame(height: 150)
            
            HStack {
                Spacer()
                    .frame(width: 30)
                VStack (alignment: .leading){
                    Text("TodayElectricity")
                        .foregroundStyle(.white)
                    Spacer()
                        .frame(height: 20)
                    HStack (alignment: .lastTextBaseline){
                        Text(processkWh(valueString: todayValue))
                            .foregroundStyle(.white)
                            .font(.largeTitle)
                        Text("ElectricityUnit")
                            .foregroundStyle(.white)
                            .font(.callout)
                    }
                }
                Spacer()
                    .frame(width: 100)
                VStack (alignment: .leading){
                    Text("TodayAmount")
                        .foregroundStyle(.white)
                    Spacer()
                        .frame(height: 20)
                    HStack (alignment: .lastTextBaseline){
                        Text(processAmount(valueString: todayAmount))
                            .foregroundStyle(.white)
                            .font(.largeTitle)
                        Text("CurrencyUnit")
                            .foregroundStyle(.white)
                            .font(.callout)
                    }
                }
                Spacer()
                    .frame(width: 30)
            }
        }.padding(EdgeInsets(top: 0, leading: 15, bottom: 0, trailing: 15))
    }
    
    //待機中 用電資訊View (iPad)
    fileprivate func standbyPowerInfoView_iPad () -> some View {
        
        ZStack {
            RoundedRectangle(cornerRadius: 30)
                .fill(grayColorHalfOpacity)
                .frame(height: 150)
            
            LazyVGrid(columns: columnsByChargingPower, spacing: 20) {
                ZStack {
                    VStack (alignment: .leading){
                        HStack {
                            Spacer()
                                .frame(width: 20)
                            Text("TodayElectricity")
                                .foregroundColor(.white)
                                .bold()
                        }
                        Spacer()
                            .frame(height: 30)
                        HStack (alignment: .lastTextBaseline){
                            Spacer()
                                .frame(width: 20)
                            Text(processkWh(valueString: todayValue))
                                .foregroundStyle(.white)
                                .font(.largeTitle)
                            Spacer()
                                .frame(width: 15)
                            Text("ElectricityUnit")
                                .foregroundStyle(.white)
                                .font(.callout)
                            Spacer()
                        }
                    }
                    
                }
                ZStack {
                    VStack (alignment: .leading){
                        HStack {
                            Spacer()
                                .frame(width: 25)
                            Text("TodayAmount")
                                .foregroundColor(.white)
                                .bold()
                        }
                        Spacer()
                            .frame(height: 30)
                        HStack (alignment: .lastTextBaseline){
                            Spacer()
                                .frame(width: 25)
                            Text(processAmount(valueString: todayAmount))
                                .foregroundStyle(.white)
                                .font(.largeTitle)
                            Spacer()
                                .frame(width: 25)
                            Text("CurrencyUnit")
                                .foregroundStyle(.white)
                                .font(.callout)
                            Spacer()
                        }
                    }
                    
                }
            }
            
            
        }
        .padding(EdgeInsets(top: 0, leading: 15, bottom: 0, trailing: 15))
    }
    
    

    // 收合後隱藏，只留下標題
    @ViewBuilder
    fileprivate func homeHeaderActions() -> some View {
        if isHaveDevice == false {
            Button(action: {
                withAnimation {
                    goNextBindingPage = true
                    showTabBar(false)
                    hModel.getInfo()
                }
            }) {
                Image("AddProject")
            }
        }else{
            if executeMode == 0 {
                if hModel.reservationEnabled == "1" {
                    Button(action: {
                        path.append(.info)
                        showTabBar(false)
                    }) {
                        Image("reservation")
                    }
                }else if hModel.reservationEnabled == "0" {
                    Button(action: {
                        Task {
                            //判斷生物辨識登入是否使用
                            let result = await lModel.checkBiometrics()
                            if result.isOK {
                                isBiometricsPowerOffShowingBottomSheet = true
                                showTabBar(false)
                            }else{
                                hModel.mqttDisconnect()
                                isPasswordPowerOffShowingBottomSheet = true
                                showTabBar(false)
                            }
                        }
                    }) {
                        Image("Power")
                    }
                }
                
            }else if executeMode == 1 {
                
                if hModel.reservationEnabled == "1" {
                    Button(action: {
                        Task {
                            //判斷生物辨識登入是否使用
                            let result = await lModel.checkBiometrics()
                            if result.isOK {
                                isChargingBiometricsPowerOffShowingBottomSheetByReservation = true
                                showTabBar(false)
                            }else{
                                hModel.mqttDisconnect()
                                isChargingPowerOffShowingBottomSheetByReservation = true
                                showTabBar(false)
                            }
                        }
                    }) {
                        Image("Power")
                    }
                }else if hModel.reservationEnabled == "0" {
                    //沒有預約功能
                    Button(action: {
                        Task {
                            //判斷生物辨識登入是否使用
                            let result = await lModel.checkBiometrics()
                            if result.isOK {
                                isChargingBiometricsPowerOffShowingBottomSheet = true
                                showTabBar(false)
                            }else{
                                hModel.mqttDisconnect()
                                isChargingPowerOffShowingBottomSheet = true
                                showTabBar(false)
                            }
                        }
                    }) {
                        Image("Power")
                    }
                }
                
            }else if executeMode == -1 {
                //因為增設預載頁面，所以為了畫面一致性添加此按鈕
                Button(action: {
                    
                }) {
                    Image("Power")
                }
            }
        }
    }

    // 未捲動時是 Hi, XX；狀態大標捲出畫面後換成「裝置名稱 + 目前狀態」
    @ViewBuilder
    fileprivate func homeHeaderTitle() -> some View {
        if let statusKey = collapsedStatusKey {
            VStack(alignment: .leading, spacing: 2) {
                Text(currentSelectChargerName)
                    .font(.title2)
                    .foregroundStyle(.white)
                    .bold()
                Text(LocalizedStringKey(statusKey))
                    .font(.subheadline)
                    .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
            }
            .transition(.opacity)
        } else {
            Text("Hi \(hModel.getAccountName())")
                .font(.largeTitle)
                .foregroundStyle(.white)
                .bold()
                .transition(.opacity)
        }
    }

    // 狀態大標底緣捲過 ScrollView 頂端時收合
    fileprivate func updateCollapsedStatus(_ info: HomeStatusTitleInfo) {
        let key: String? = (info.maxY < 0 && !info.titleKey.isEmpty) ? info.titleKey : nil
        guard key != collapsedStatusKey else { return }
        withAnimation(.easeInOut(duration: 0.2)) {
            collapsedStatusKey = key
        }
    }

    
    
    //MARK: - Subviews: HistoryPowerInfo
    
    // 歷史用電單格資料
    fileprivate struct HistoryPowerItem: Identifiable {
        let titleKey: String
        let value: String
        let unitKey: String
        let valueColor: Color
        var id: String { titleKey }

        // 用電度數(度)
        static func electricity(_ titleKey: String, _ value: String) -> HistoryPowerItem {
            HistoryPowerItem(titleKey: titleKey,
                             value: value,
                             unitKey: "ElectricityUnit",
                             valueColor: Color(red: 202/255, green: 191/255, blue: 244/255))
        }

        // 金額(元) #72C6EB
        static func amount(_ titleKey: String, _ value: String) -> HistoryPowerItem {
            HistoryPowerItem(titleKey: titleKey,
                             value: value,
                             unitKey: "CurrencyUnit",
                             valueColor: Color(red: 114/255, green: 198/255, blue: 235/255))
        }
    }

    // 第一頁：昨日 / 本月
    fileprivate var historyPowerItemsPage1: [HistoryPowerItem] {
        [
            .electricity("YesterdayElectricity", processkWh(valueString: yesterdayValue)),
            .electricity("ThisMonthCumulativeElectricity", processkWh(valueString: currentMonthValue)),
            .amount("YesterdayAmount", processAmount(valueString: yesterdayAmount)),
            .amount("ThisMonthCumulativeAmount", processAmount(valueString: currentMonthAmount))
        ]
    }

    // 第二頁：上月 / 總累積(後端尚未回傳，值先為空)
    fileprivate var historyPowerItemsPage2: [HistoryPowerItem] {
        [
            .electricity("LastMonthCumulativeElectricity", processkWh(valueString: lastMonthValue)),
            .electricity("TotalCumulativeElectricity", processkWh(valueString: totalValue)),
            .amount("LastMonthCumulativeAmount", processAmount(valueString: lastMonthAmount)),
            .amount("TotalCumulativeAmount", processAmount(valueString: totalAmount))
        ]
    }
    
    fileprivate func historyPowerCard(_ item: HistoryPowerItem) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 30)
                .fill(Color(red: 18/255, green: 18/255, blue: 18/255))
                .frame(height: 128)
                .overlay(
                    RoundedRectangle(cornerRadius: 30)
                        .stroke(Color(red: 65/255, green: 65/255, blue: 65/255), lineWidth: 1)
                )
            VStack (alignment: .leading){
                HStack {
                    Spacer()
                        .frame(width: 25)
                    Text(LocalizedStringKey(item.titleKey))
                        .foregroundColor(.white)
                        .bold()
                }
                Spacer()
                    .frame(height: 30)
                HStack (alignment: .lastTextBaseline, spacing: 6){
                    // 27 + spacing 6 = 33，和上方標題左緣（25 + 預設間距 8）對齊
                    Spacer()
                        .frame(width: 27)
                    // 總累積等長數字：固定一行，放不下時自動縮小字級，避免換行撐破卡片
                    Text(item.value)
                        .foregroundStyle(item.valueColor)
                        .font(.largeTitle)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .layoutPriority(1)
                    Text(LocalizedStringKey(item.unitKey))
                        .foregroundStyle(.white)
                        .font(.callout)
                        .fixedSize()
                    Spacer(minLength: 0)
                }
            }
        }
    }

    fileprivate func historyPowerPage(_ items: [HistoryPowerItem]) -> some View {
        LazyVGrid(columns: columns, spacing: 20) {
            ForEach(items) { item in
                historyPowerCard(item)
            }
        }
        .padding(.vertical, 16)
    }

    // 分頁指示點：目前頁為膠囊，其餘為圓點
    fileprivate func historyPageIndicator() -> some View {
        HStack(spacing: 6) {
            ForEach(0..<historyPageTotal, id: \.self) { index in
                Capsule()
                    .fill(index == historyPage
                          ? Color(red: 123/255, green: 88/255, blue: 219/255)
                          : Color(red: 81/255, green: 81/255, blue: 81/255))
                    .frame(width: index == historyPage ? 20 : 6, height: 6)
            }
        }
        .animation(.easeOut(duration: 0.2), value: historyPage)
    }

    fileprivate func historyPowerInfoView() -> some View {
        // 左右滑動兩頁，每頁 4 格，相鄰頁會露出一小段
        VStack(spacing: 12) {
            GeometryReader { geo in
                let pageWidth = geo.size.width - historyPageMargin - historyPageSpacing - historyPagePeek
                PeekPager(currentPage: $historyPage,
                          pageCount: historyPageTotal,
                          pageWidth: pageWidth,
                          spacing: historyPageSpacing,
                          margin: historyPageMargin) {
                    HStack(spacing: historyPageSpacing) {
                        historyPowerPage(historyPowerItemsPage1)
                            .frame(width: pageWidth)
                        historyPowerPage(historyPowerItemsPage2)
                            .frame(width: pageWidth)
                    }
                }
            }
            .frame(height: historyPageHeight)
            historyPageIndicator()
        }
    }
    
    
    //MARK: - Assistant Methods
    
    // MARK: - 選擇車位

    // 把目前的 currentSelect* 寫入 UserDefaults
    // .E7 / .E8 是全 app 共用的 mac / device key（MqttManager 直接讀取），必須一起寫
    fileprivate func persistSelectedDevice() {
        UserDefaults.EvInfo.save(value: EvAES.encryptText(value: currentSelectMacAddress), forKey: .E7)
        UserDefaults.EvInfo.save(value: EvAES.encryptText(value: currentSelectDeviceCode), forKey: .E8)
        UserDefaults.EvInfo.save(value: EvAES.encryptText(value: currentSelectChargerName), forKey: .E12)
        UserDefaults.EvInfo.save(value: currentSelectSpaceID, forKey: .E17)
    }

    // 切換到另一個車位：改 MQTT 訂閱 → 更新目前選擇 → 寫入 UserDefaults
    // changeSubscription 會讀 .E7 當作「舊 mac」取消訂閱，所以必須在寫入新的 .E7 之前呼叫
    fileprivate func switchSelectedDevice(deviceCode: String, chargerName: String, macAddress: String, spaceID: Int) {
        let oldDeviceCode = EvAES.decryptText(value: UserDefaults.EvInfo.string(forKey: .E8) ?? "")
        hModel.mqttChangeSubscription(macAddress: macAddress, newDeviceCode: deviceCode, oldDeviceCode: oldDeviceCode)
        currentSelectDeviceCode = deviceCode
        currentSelectChargerName = chargerName
        currentSelectMacAddress = macAddress
        currentSelectSpaceID = spaceID
        persistSelectedDevice()
    }

    // MARK: - 30 秒靜默刷新

    fileprivate var silentRefreshKey: String {
        "\(currentSelectDeviceCode)#\(executeMode)#\(scenePhase == .active)"
    }

    // 暫停條件：不在前景、沒有裝置、已進入其他頁、有 BottomSheet 開著
    // isPresented 方式 push 的頁面不在 path 上，要個別列出
    fileprivate var isSilentRefreshPaused: Bool {
        if scenePhase != .active || !isHaveDevice { return true }
        if !path.isEmpty || goNextReservationDetailPage || goNextWaitlistDetailPage
            || goNextCreditPage || goNextBindingPage { return true }
        return isShowingBottomSheet
            || isPasswordPowerOnShowingBottomSheet || isPasswordPowerOffShowingBottomSheet
            || isBiometricsPowerOnShowingBottomSheet || isBiometricsPowerOffShowingBottomSheet
            || isChargingPowerOffShowingBottomSheet || isChargingBiometricsPowerOffShowingBottomSheet
            || isChargingPowerOffShowingBottomSheetByReservation
            || isChargingBiometricsPowerOffShowingBottomSheetByReservation
    }

    fileprivate func runSilentRefreshLoop() async {
        while !Task.isCancelled {
            try? await Task.sleep(nanoseconds: 30 * 1_000_000_000)
            guard !Task.isCancelled else { return }
            await silentRefresh()
        }
    }

    // 依畫面狀態刷新有顯示的卡片；不開 HUD、依序執行、失敗不提示保留舊值、token 過期才處理
    //   未供電：我的預約、候補
    //   充電中 / 等待充電：next-event、我的預約、候補
    fileprivate func silentRefresh() async {
        guard !isSilentRefreshing, !isSilentRefreshPaused else { return }
        // 預約 / 候補卡片只在有開預約功能時顯示
        guard hModel.reservationEnabled == "1" else { return }
        let includeNextEvent: Bool
        switch DeviceMode(rawValue: executeMode) {
        case .standby:
            includeNextEvent = false
        case .charging, .wait_charging:
            includeNextEvent = true
        default:
            return
        }
        isSilentRefreshing = true
        defer { isSilentRefreshing = false }

        if includeNextEvent, case .logout(let message) = await loadNextEvent(showHUD: false) {
            handleSessionExpired(message: message)
            return
        }
        if case .logout(let message) = await loadReservationList(showHUD: false) {
            handleSessionExpired(message: message)
            return
        }
        if case .logout(let message) = await loadWaitlistDetail(showHUD: false) {
            handleSessionExpired(message: message)
            return
        }
    }

    // 點開車位清單時背景抓最新清單（不開 HUD、失敗不提示，沿用舊清單）
    fileprivate func refreshDeviceList() {
        guard !isRefreshingDeviceList else { return }
        isRefreshingDeviceList = true
        Task {
            let result = await dModel.fetchMultipleDevice(showHUD: false)
            isRefreshingDeviceList = false
            if result.isLogout {
                handleSessionExpired(message: result.message)
                return
            }
            if result.isSuccess {
                applyLatestDevices(result.multipleDeviceData?.chargers ?? [])
            } else if result.message == "使用者未綁定電表!" {
                // 後端在沒有任何綁定裝置時回 result:false（同 onAppear 的暫時解法）
                applyLatestDevices([])
            }
        }
    }

    // 套用最新的車位清單，並依目前選擇的車位是否還在做對應處理
    fileprivate func applyLatestDevices(_ chargers: [MultipleChargerData]) {
        devices = chargers
        reservationFlag.isEnabled = chargers.contains { $0.reservation_enabled == true }

        // 目前車位已不在清單（被移除或清單為空）時會關清單、切車位或切畫面，
        // 只在清單還開著時做；使用者已關閉清單（可能已進入其他頁）就先不動，留到下次點開清單或 onAppear 處理
        let isCurrentDeviceRemoved = !chargers.contains { $0.device_code == currentSelectDeviceCode }
        if isCurrentDeviceRemoved && !isShowingBottomSheet { return }

        // 清單為空 → 切到無裝置畫面
        guard let first = chargers.first else {
            isShowingBottomSheet = false
            showTabBar(true)
            hModel.mqttDisconnect()
            isScroll = true
            isHaveDevice = false
            isLoading = false
            UserDefaults.EvInfo.remove(forKey: .E8)
            return
        }

        if let current = chargers.first(where: { $0.device_code == currentSelectDeviceCode }) {
            // 仍存在 → 同步資料
            let macAddress = current.mac_address ?? ""
            let spaceID = current.space_id ?? 0
            let chargerName = current.charger_name ?? ""
            if macAddress != currentSelectMacAddress || spaceID != currentSelectSpaceID {
                // MQTT topic 或預約/候補依據變了 → 重新訂閱並重抓
                switchSelectedDevice(deviceCode: currentSelectDeviceCode, chargerName: chargerName, macAddress: macAddress, spaceID: spaceID)
                reloadSelectedDeviceData()
            } else if chargerName != currentSelectChargerName {
                // 只有名稱變 → 更新標題
                currentSelectChargerName = chargerName
                persistSelectedDevice()
            }
        } else {
            // 已被移除 → 自動切到第一台（A 方案），流程同手動選擇
            isShowingBottomSheet = false
            showTabBar(true)
            startSwitchingLoading()
            switchSelectedDevice(deviceCode: first.device_code ?? "",
                                 chargerName: first.charger_name ?? "",
                                 macAddress: first.mac_address ?? "",
                                 spaceID: first.space_id ?? 0)
            reloadSelectedDeviceData()
        }
    }

    // 重抓目前車位的資料（用量紀錄、車位、預約、候補）
    // next-event 由各狀態區塊的 onChange(of: currentSelectDeviceCode) 負責
    fileprivate func reloadSelectedDeviceData() {
        fetchSummaryHistory(deviceCode: currentSelectDeviceCode)
        fetchSpaceData(deviceCode: currentSelectDeviceCode)
        fetchReservationData()
        waitlistDetail()
    }

    // MARK: - 預約 / 候補 / next-event
    //
    // 分兩層：
    // - load*()：async，只負責打 API 與寫入資料，不跳 Alert，結果用 HomeFetchOutcome 回報（給之後的靜默刷新共用）
    // - fetch*() / waitlistDetail()：原本的呼叫入口，行為不變（失敗跳 Alert、token 過期登出）

    fileprivate enum HomeFetchOutcome {
        case applied            // 成功並已寫入
        case discarded          // 回來時已切換到別的車位，結果丟棄
        case failed(String)     // API 失敗
        case logout(String)     // Refresh Token 過期
    }

    // 我的預約（依 space_id）
    fileprivate func loadReservationList(showHUD: Bool = true) async -> HomeFetchOutcome {
        let spaceID = currentSelectSpaceID
        let result = await rModel.fetchMyReservationList(aSpaceID: spaceID, showHUD: showHUD)
        if result.isLogout { return .logout(result.message) }
        guard spaceID == currentSelectSpaceID else { return .discarded }
        guard result.isSuccess else { return .failed(result.message) }
        reservationList = result.reservationListData?.reservations ?? []
        return .applied
    }

    // next-event（依 device_code），用 no_show_deadline 做未到場倒數、充電結束時間
    fileprivate func loadNextEvent(showHUD: Bool = true) async -> HomeFetchOutcome {
        let deviceCode = currentSelectDeviceCode
        let result = await rModel.fetchNextEvent(aDeviceCode: deviceCode, showHUD: showHUD)
        if result.isLogout { return .logout(result.message) }
        guard deviceCode == currentSelectDeviceCode else { return .discarded }
        guard result.isSuccess else { return .failed(result.message) }
        nextReservation = result.nextEventData?.next_reservation
        return .applied
    }

    // 候補（依 space_id）
    // 判斷依據是 waitlist（沒候補時後端回 null）；space_waitlist 不論有無候補都會有值
    fileprivate func loadWaitlistDetail(showHUD: Bool = true) async -> HomeFetchOutcome {
        let spaceID = currentSelectSpaceID
        let result = await rModel.fetchWaitlistDetail(aSpaceID: spaceID, showHUD: showHUD)
        if result.isLogout { return .logout(result.message) }
        guard spaceID == currentSelectSpaceID else { return .discarded }
        guard result.isSuccess else { return .failed(result.message) }
        waitlistData = result.waitlistDetailData?.waitlist
        return .applied
    }

    // 原本的入口：失敗跳 Alert
    fileprivate func handleFetchOutcome(_ outcome: HomeFetchOutcome) {
        switch outcome {
        case .applied, .discarded:
            break
        case .failed(let message):
            showAlertView = true
            showAlertViewMsg = message
            // 1.5秒後自動關閉
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                withAnimation {
                    showAlertView = false
                }
            }
        case .logout(let message):
            handleSessionExpired(message: message)
        }
    }

    // Refresh Token 過期 → 登出；多支 API 同時過期時只處理一次
    fileprivate func handleSessionExpired(message: String) {
        guard !isHandlingSessionExpired else { return }
        isHandlingSessionExpired = true
        Task {
            let aRtoken = authManager.getRefreshToken() ?? ""
            let aEmail = authManager.getUserName() ?? ""
            _ = await TokenManager.shared.performLogout(rToken: aRtoken, aEmail: aEmail)
            showAlertView = true
            showAlertViewMsg = message
            // 1.5秒後自動關閉
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                withAnimation {
                    showAlertView = false
                    session.logout()
                    isHandlingSessionExpired = false
                }
            }
        }
    }

    fileprivate func fetchReservationData() {
        Task { handleFetchOutcome(await loadReservationList()) }
    }

    fileprivate func fetchNextEventData() {
        Task { handleFetchOutcome(await loadNextEvent()) }
    }

    //候補查詢
    fileprivate func waitlistDetail() {
        Task { handleFetchOutcome(await loadWaitlistDetail()) }
    }
    
    fileprivate func fetchSpaceData(deviceCode: String) {
        Task {
            // <-----我的車位----->
            let spaceResult = await rModel.fetchMyParkingSpaceByDeviceCode(aDeviceCode: deviceCode)
            if spaceResult.isLogout {
                // true -> Refresh Token 過期 -> 重新登入
                let aRtoken = authManager.getRefreshToken() ?? ""
                let aEmail = authManager.getUserName() ?? ""
                _ = await TokenManager.shared.performLogout(rToken: aRtoken, aEmail: aEmail)
                showAlertView = true
                showAlertViewMsg = spaceResult.message
                // 1.5秒後自動關閉
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    withAnimation {
                        showAlertView = false
                        session.logout()
                    }
                }
            }else{
                if spaceResult.isSuccess == true {
                    var groupedSpaceResult: [GroupedSpace] = []
                    //案場
                    let groupArrar = spaceResult.myParkingSpaceData?.groups ?? []
                    if groupArrar.count > 0 {
                        
                        for group in groupArrar {
                            let groupName = group.group_name ?? ""
                            let siteName = group.site_name ?? ""
                            let spaces = group.spaces ?? []
                            
                            for space in spaces {
                                groupedSpaceResult.append(GroupedSpace(groupName: groupName, siteName: siteName, space: space))
                            }
                        }
                        groupedSpaces = groupedSpaceResult
                        
                    }
                }else{
                    showAlertView = true
                    showAlertViewMsg = spaceResult.message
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
    
    fileprivate func fetchSummaryHistory(deviceCode: String) {
        Task {
            // 用量紀錄
            let summaryResult = await hyModel.fetchUseSummaryHistory(aDeviceCode: deviceCode)
            if summaryResult.isLogout {
                // true -> Refresh Token 過期 -> 重新登入
                let aRtoken = authManager.getRefreshToken() ?? ""
                let aEmail = authManager.getUserName() ?? ""
                _ = await TokenManager.shared.performLogout(rToken: aRtoken, aEmail: aEmail)
                showAlertView = true
                showAlertViewMsg = summaryResult.message
                // 1.5秒後自動關閉
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    withAnimation {
                        showAlertView = false
                        session.logout()
                    }
                }
            }else{
                if summaryResult.isSuccess {
                    todayValue = summaryResult.summaryData?.today?.total_kwh ?? ""
                    todayAmount = summaryResult.summaryData?.today?.total_amount ?? ""
                    yesterdayValue = summaryResult.summaryData?.yesterday?.total_kwh ?? ""
                    yesterdayAmount = summaryResult.summaryData?.yesterday?.total_amount ?? ""
                    currentMonthValue = summaryResult.summaryData?.current_month?.total_kwh ?? ""
                    currentMonthAmount = summaryResult.summaryData?.current_month?.total_amount ?? ""
                    lastMonthValue = summaryResult.summaryData?.last_month?.total_kwh ?? ""
                    lastMonthAmount = summaryResult.summaryData?.last_month?.total_amount ?? ""
                    totalValue = summaryResult.summaryData?.total?.total_kwh ?? ""
                    totalAmount = summaryResult.summaryData?.total?.total_amount ?? ""
                }else{
                    showAlertView = true
                    showAlertViewMsg = summaryResult.message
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
    
    fileprivate func computeElapsedTime(at currentDate: Date) -> TimeInterval {
        if let startTime = hModel.chagerStartTime, hModel.isRunning {
            return currentDate.timeIntervalSince(startTime) + accumulatedTime
        }
        return accumulatedTime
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
    
    fileprivate func timeString(from timeInterval: TimeInterval) -> String {
        let hours = Int(timeInterval) / 3600
        let minutes = Int(timeInterval) % 3600 / 60
        let seconds = Int(timeInterval) % 60
//        let milliseconds = Int((timeInterval.truncatingRemainder(dividingBy: 1)) * 100)
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }
    
    fileprivate func dateFormatToStr(inputDateSt: String) -> String {
        // Step 1：先建立輸入格式 DateFormatter
        let inputFormatter = DateFormatter()
        inputFormatter.locale = Locale(identifier: "en_US_POSIX")
        inputFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSXXXXX"

        var finalSt: String = ""
        // Step 2：轉成 Date
        if let date = inputFormatter.date(from: inputDateSt) {

            // Step 3：建立輸出格式 DateFormatter
            let outputFormatter = DateFormatter()
            outputFormatter.locale = Locale(identifier: "zh_TW")
            outputFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"

            // Step 4：轉成指定字串格式
            let result = outputFormatter.string(from: date)
            finalSt = result
            print(result) // 👉 2025-11-27 11:14:51
        }
        
        return finalSt
    }
    
    fileprivate func formatAmount(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        formatter.maximumFractionDigits = 2
        formatter.minimumFractionDigits = 0
        return formatter.string(from: NSNumber(value: value)) ?? "\(value)"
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
    
    //取得昨日日期
    fileprivate func getYesterday() -> String {
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: Date())!
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let yesterdayString = formatter.string(from: yesterday)
        return yesterdayString
    }
    
    //取得當月第一天
    fileprivate func getMonthFirstDay() -> String {
        let calendar = Calendar.current
        let now = Date()
        let firstDay = calendar.date(from: calendar.dateComponents([.year, .month], from: now))!
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let firstDayString = formatter.string(from: firstDay)
        return firstDayString
    }
    
    //取得當月最後一天
    fileprivate func getMonthLastDay() -> String {
        let calendar = Calendar.current
        let now = Date()
        let firstDay = calendar.date(from: calendar.dateComponents([.year, .month], from: now))!
        let lastDay = calendar.date(byAdding: DateComponents(month: 1, day: -1), to: firstDay)!
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let lastDayString = formatter.string(from: lastDay)
        return lastDayString
    }
}

#Preview {
    HomeInfoView { value in
        
    }
}
