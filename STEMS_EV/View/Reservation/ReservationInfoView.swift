//
//  ReservationInfoView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/1/19.
//

import SwiftUI

struct ReservationInfoView: View {
    @StateObject private var rModel = ReservationViewModel()
    @State var spaceDetail:Spaces?
    @State private var optionData:[OptionsData]?
    //黑名單檢查結果（is_blocked == true 表示被封鎖預約）
    @State private var blacklistData: BlacklistCheckData?
    @State private var isChargeNowBottomSheet = false
    @State private var isSelectChargeEndTimeBottomSheet = false
    @State private var isBlackCheckInfoByAdminBottomSheet = false
    @State private var isBlackCheckInfoByAutoBottomSheet = false
    @State private var isWaitNowBottomSheet = false
    @State private var isSelectWaitEndTimeBottomSheet = false
    @State private var goNextWaitingListPage = false
    //候補隊伍頁資料（加入候補後也統一透過 waitlist-detail 取得）
    @State private var waitlistData: WaitlistData?
    
    @State private var showAlertView: Bool = false
    @State private var showAlertViewMsg: String = ""
    
    @Binding var path: [reservationPage]
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var session: SessionManager
    private let authManager = AuthenticationManager.shared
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
                    Text("RealTimeUsageStatus")
                        .foregroundStyle(.white)
                        .font(.title3)
                        .bold()
                    HStack {
                        Button(action: {
                            dismiss()
                        },
                               label: {
                            Image("ArrowBendUpLeft")
                        })
                        Spacer()
                        
                    }
                    .padding(.leading,10)
                }
                Spacer()
                    .frame(height: 40)
                HStack {
                    Text(spaceDetail?.space_name ?? "")
                        .font(.callout)
                        .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255).opacity(1))
                    Spacer()
                }
                .padding(.leading,20)
                Spacer()
                    .frame(height: 10)
                
                combinationAllStateViewSwitch(status: ReservationStatus(rawValue: spaceDetail?.status ?? "available") ?? .available, detail: spaceDetail)
                
                Spacer()
            }
            .onAppear {
                fetchBlacklistCheckData()
            }
            
            
            // 立即充電
            BottomSheet(isShowing: $isChargeNowBottomSheet, content: AnyView(ConnectorPluggedInBottomSheet(oneBtnAction: {
                isChargeNowBottomSheet = false
                isSelectChargeEndTimeBottomSheet = true
            })), onDismiss: {
                isChargeNowBottomSheet = false
            })
            
            BottomSheet(isShowing: $isSelectChargeEndTimeBottomSheet, content: AnyView(TimeBottomSheet(bottomTitle: "請選擇充電結束時間", contenTilte: "", oneBtnText: "開始充電", oneBtnAction: { selectedEndDatetime in
                print("selected end_datetime: \(selectedEndDatetime)")
                instantChargeData(endTime: selectedEndDatetime)
                isSelectChargeEndTimeBottomSheet = false
            }, optionsData: optionData)), onDismiss: {
                isSelectChargeEndTimeBottomSheet = false
            })
            
            //黑名單警告:管理員
            BottomSheet(isShowing: $isBlackCheckInfoByAdminBottomSheet, content: AnyView(BlacklistCheckInfoBottomSheet(contentText: formatISODate(blacklistData?.blocked_until ?? ""), contentType: "manual")), onDismiss: {
                isBlackCheckInfoByAdminBottomSheet = false
            })
            
            //黑名單警告:自動
            BottomSheet(isShowing: $isBlackCheckInfoByAutoBottomSheet, content: AnyView(BlacklistCheckInfoBottomSheet(contentText: blacklistData?.reason, contentType: "auto_no_show")), onDismiss: {
                isBlackCheckInfoByAutoBottomSheet = false
            })
            
            // 立即候補
            BottomSheet(isShowing: $isWaitNowBottomSheet, content: AnyView(ConnectorPluggedInBottomSheet(oneBtnAction: {
                isWaitNowBottomSheet = false
                isSelectWaitEndTimeBottomSheet = true
            })), onDismiss: {
                isWaitNowBottomSheet = false
            })
            
            BottomSheet(isShowing: $isSelectWaitEndTimeBottomSheet, content: AnyView(TimeBottomSheet(bottomTitle: "請選擇候補結束時間", contenTilte: "", oneBtnText: "確定後補", oneBtnAction: { selectedEndDatetime in
                // 候補 join 的 end-time 要 HH:mm（當天結束為 "24:00"），由 tag 反查選項的 end_time
                let endTime = optionData?.first(where: { $0.end_datetime == selectedEndDatetime })?.end_time ?? ""
                print("selected waitlist end_time: \(endTime)")
                waitlistJoin(endTime: endTime)
                isSelectWaitEndTimeBottomSheet = false
            }, optionsData: optionData)), onDismiss: {
                isSelectWaitEndTimeBottomSheet = false
            })
        }
        .navigationDestination(isPresented: $goNextWaitingListPage) {
            WaitingListView(waitlistData: waitlistData, dismissAction: {})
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
        .toolbar(.hidden, for: .navigationBar) // 隱藏 NavigationBar
    }
    
    
    //MARK: - Subviews
    
    fileprivate func combinationAllStateViewSwitch(status:ReservationStatus, detail:Spaces?) -> some View  {
        VStack {
            switch status {
            case .full:
                //<-----滿位----->
                Group {
                    HStack {
                        Text("Full")
                            .foregroundStyle(LinearGradient(
                                gradient: Gradient(colors: [
                                    Color(red:  238/255, green: 103/255, blue: 103/255),
                                    Color(red: 228/255, green: 83/255, blue: 83/255)
                                ]),
                                startPoint: .top,
                                endPoint: .bottom
                            ))
                            .font(.system(size: 50, weight: .regular))
                            
                        Spacer()
                    }
                    .padding(.leading,20)
                    Spacer()
                        .frame(height: 10)
                    HStack {
                        Text("場域剩餘可充電位\(detail?.available_count ?? 0)")
                            .font(.body)
                            .foregroundStyle(Color.white)
                        Spacer()
                    }
                    .padding(.leading,20)
                    .padding(.bottom,20)
                    
                    HStack {
                        Text("當所有充電位額滿時，您可以加入候補隊伍")
                            .font(.callout)
                            .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255))
                        Spacer()
                    }
                    .padding(.leading,20)
                    Spacer()
                        .frame(height: 50)
                    HStack {
                        //黑名單檢查
                        if blacklistData?.is_blocked == false {
                            ZStack {
                                RoundedRectangle(cornerRadius: 11)
                                    .fill(Color.clear)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 11)
                                            .stroke(LinearGradient(
                                                gradient: Gradient(colors: [Color(red: 96/255, green: 188/255, blue: 229/255), Color(red: 114/255, green: 83/255, blue: 199/255)]),
                                                startPoint: .top,
                                                endPoint: .bottom
                                            ), lineWidth: 2)
                                    )
                                    .frame(height: 60)
                                
                                HStack {
                                    Text("WaitlistNow")
                                        .foregroundStyle(Color(red: 114/255, green: 198/255, blue: 235/255))
                                        .font(.title3)
                                }
                            }
                            .padding(.leading,20)
                            .onTapGesture {
                                
                                waitlistDetail()
                            }
                        }else{
                            ZStack {
                                RoundedRectangle(cornerRadius: 11)
                                    .fill(Color.clear)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 11)
                                            .stroke(LinearGradient(
                                                gradient: Gradient(colors: [Color(red:  170/255, green: 170/255, blue: 170/255),
                                                                            Color(red: 170/255, green: 170/255, blue: 170/255)]),
                                                startPoint: .top,
                                                endPoint: .bottom
                                            ), lineWidth: 2)
                                    )
                                    .frame(height: 60)
                                
                                HStack {
                                    Text("WaitlistNow")
                                        .foregroundStyle(Color(red:  65/255, green: 65/255, blue: 65/255))
                                        .font(.title3)
                                }
                            }
                            .padding(.leading,20)
                            .onTapGesture {
                                if blacklistData?.block_type == "manual" {
                                    isBlackCheckInfoByAdminBottomSheet = true
                                }else if blacklistData?.block_type == "auto_no_show" {
                                    isBlackCheckInfoByAutoBottomSheet = true
                                }
                            }
                        }
                        
                        Spacer()
                            .frame(width: 25)
                        ZStack {
                            RoundedRectangle(cornerRadius: 11)
                                .fill(LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color(red:  123/255, green: 88/255, blue: 219/255),
                                        Color(red: 123/255, green: 53/255, blue: 127/255)
                                    ]),
                                    startPoint: .top,
                                    endPoint: .bottom
                                ))
                                .frame(height: 60)
                            
                            HStack {
                                Image("CalendarCheck")
                                Text("ReserveMy")
                                    .foregroundStyle(Color.white)
                                    .font(.title3)
                            }
                        }
                        .padding(.trailing,20)
                        .onTapGesture {
                            path.append(.date)
                        }
                    }
                    
                    VStack {
                        Image("parkingSpace1")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 400)
                            .padding(.bottom, -50)
                    }.frame(maxHeight: .infinity, alignment: .bottom)
                }
            case .almostFull:
                //<-----即將滿位----->
                Group {
                    HStack {
                        Text("AlmostFull")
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
                    .padding(.leading,20)
                    Spacer()
                        .frame(height: 10)
                    HStack {
                        Text("場域剩餘可充電位\(detail?.available_count ?? 0)")
                            .font(.body)
                            .foregroundStyle(Color.white)
                        Spacer()
                    }
                    .padding(.leading,20)
                    Spacer()
                        .frame(height: 50)
                    HStack {
                        //黑名單檢查
                        if blacklistData?.is_blocked == false {
                            ZStack {
                                RoundedRectangle(cornerRadius: 11)
                                    .fill(LinearGradient(
                                        gradient: Gradient(colors: [
                                            Color(red:  96/255, green: 188/255, blue: 229/255),
                                            Color(red: 114/255, green: 83/255, blue: 199/255)
                                        ]),
                                        startPoint: .top,
                                        endPoint: .bottom
                                    ))
                                    .frame(height: 60)
                                
                                HStack {
                                    Text("ChargeNow")
                                        .foregroundStyle(Color.white)
                                        .font(.title3)
                                }
                            }
                            .padding(.leading,20)
                            .onTapGesture {
                                fetchInstantChargeOptionsData()
                            }
                        }else{
                            ZStack {
                                RoundedRectangle(cornerRadius: 11)
                                    .fill(LinearGradient(
                                        gradient: Gradient(colors: [
                                            Color(red:  170/255, green: 170/255, blue: 170/255),
                                            Color(red: 170/255, green: 170/255, blue: 170/255)
                                        ]),
                                        startPoint: .top,
                                        endPoint: .bottom
                                    ))
                                    .frame(height: 60)
                                
                                HStack {
                                    Text("ChargeNow")
                                        .foregroundStyle(Color(red:  65/255, green: 65/255, blue: 65/255))
                                        .font(.title3)
                                }
                            }
                            .padding(.leading,20)
                            .onTapGesture {
                                if blacklistData?.block_type == "manual" {
                                    isBlackCheckInfoByAdminBottomSheet = true
                                }else if blacklistData?.block_type == "auto_no_show" {
                                    isBlackCheckInfoByAutoBottomSheet = true
                                }
                            }
                        }
                        
                        Spacer()
                            .frame(width: 25)
                        ZStack {
                            RoundedRectangle(cornerRadius: 11)
                                .fill(LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color(red:  123/255, green: 88/255, blue: 219/255),
                                        Color(red: 123/255, green: 53/255, blue: 127/255)
                                    ]),
                                    startPoint: .top,
                                    endPoint: .bottom
                                ))
                                .frame(height: 60)
                            
                            HStack {
                                Image("CalendarCheck")
                                Text("ReserveMy")
                                    .foregroundStyle(Color.white)
                                    .font(.title3)
                            }
                        }
                        .padding(.trailing,20)
                        .onTapGesture {
                            path.append(.date)
                        }
                    }
                    VStack {
                        Image("parkingSpace2")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 400)
                            .padding(.bottom, -50)
                    }.frame(maxHeight: .infinity, alignment: .bottom)
                }
            case .available:
                //<-----尚有空位----->
                Group {
                    HStack {
                        Text("Available")
                            .foregroundStyle(Color.white)
                            .font(.system(size: 50, weight: .medium))
                            .bold()
                        Spacer()
                    }
                    .padding(.leading,20)
                    Spacer()
                        .frame(height: 10)
                    HStack {
                        Text("場域剩餘可充電位\(detail?.available_count ?? 0)")
                            .font(.body)
                            .foregroundStyle(Color.white)
                        Spacer()
                    }
                    .padding(.leading,20)
                    Spacer()
                        .frame(height: 50)
                    HStack {
                        //黑名單檢查
                        if blacklistData?.is_blocked == false {
                            ZStack {
                                RoundedRectangle(cornerRadius: 11)
                                    .fill(LinearGradient(
                                        gradient: Gradient(colors: [
                                            Color(red:  96/255, green: 188/255, blue: 229/255),
                                            Color(red: 114/255, green: 83/255, blue: 199/255)
                                        ]),
                                        startPoint: .top,
                                        endPoint: .bottom
                                    ))
                                    .frame(height: 60)
                                
                                HStack {
                                    Text("ChargeNow")
                                        .foregroundStyle(Color.white)
                                        .font(.title3)
                                }
                            }
                            .padding(.leading,20)
                            .onTapGesture {
                                fetchInstantChargeOptionsData()
                            }
                        }else{
                            ZStack {
                                RoundedRectangle(cornerRadius: 11)
                                    .fill(LinearGradient(
                                        gradient: Gradient(colors: [
                                            Color(red:  170/255, green: 170/255, blue: 170/255),
                                            Color(red: 170/255, green: 170/255, blue: 170/255)
                                        ]),
                                        startPoint: .top,
                                        endPoint: .bottom
                                    ))
                                    .frame(height: 60)
                                
                                HStack {
                                    Text("ChargeNow")
                                        .foregroundStyle(Color(red:  65/255, green: 65/255, blue: 65/255))
                                        .font(.title3)
                                }
                            }
                            .padding(.leading,20)
                            .onTapGesture {
                                if blacklistData?.block_type == "manual" {
                                    isBlackCheckInfoByAdminBottomSheet = true
                                }else if blacklistData?.block_type == "auto_no_show" {
                                    isBlackCheckInfoByAutoBottomSheet = true
                                }
                            }
                        }
                        
                        Spacer()
                            .frame(width: 25)
                        ZStack {
                            RoundedRectangle(cornerRadius: 11)
                                .fill(LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color(red:  123/255, green: 88/255, blue: 219/255),
                                        Color(red: 123/255, green: 53/255, blue: 127/255)
                                    ]),
                                    startPoint: .top,
                                    endPoint: .bottom
                                ))
                                .frame(height: 60)
                            
                            HStack {
                                Image("CalendarCheck")
                                Text("ReserveMy")
                                    .foregroundStyle(Color.white)
                                    .font(.title3)
                            }
                        }
                        .padding(.trailing,20)
                        .onTapGesture {
                            path.append(.date)
                        }
                    }
                    VStack {
                        Image("parkingSpace2")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 400)
                            .padding(.bottom, -50)
                    }.frame(maxHeight: .infinity, alignment: .bottom)
                }
            }
        }
    }
    
    //MARK: - Assistant Methods

    fileprivate func fetchBlacklistCheckData() {
        Task {
            // <-----黑名單檢查----->
            let blacklistResult = await rModel.fetchBlacklistCheck()
            if blacklistResult.isLogout {
                // true -> Refresh Token 過期 -> 重新登入
                let aRtoken = authManager.getRefreshToken() ?? ""
                let aEmail = authManager.getUserName() ?? ""
                _ = await TokenManager.shared.performLogout(rToken: aRtoken, aEmail: aEmail)
                showAlertView = true
                showAlertViewMsg = blacklistResult.message
                // 1.5秒後自動關閉
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    withAnimation {
                        showAlertView = false
                        session.logout()
                    }
                }
            }else{
                if blacklistResult.isSuccess == true {
                    blacklistData = blacklistResult.blacklistData
                }else{
                    showAlertView = true
                    showAlertViewMsg = blacklistResult.message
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

    fileprivate func fetchInstantChargeOptionsData() {
        Task {
            // <-----立即充電 - 取得結束時間----->
            let instantChargeResult = await rModel.fetchInstantChargeOptions(aSpaceID: spaceDetail?.space_id ?? 0)
            if instantChargeResult.isLogout {
                // true -> Refresh Token 過期 -> 重新登入
                let aRtoken = authManager.getRefreshToken() ?? ""
                let aEmail = authManager.getUserName() ?? ""
                _ = await TokenManager.shared.performLogout(rToken: aRtoken, aEmail: aEmail)
                showAlertView = true
                showAlertViewMsg = instantChargeResult.message
                // 1.5秒後自動關閉
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    withAnimation {
                        showAlertView = false
                        session.logout()
                    }
                }
            }else{
                if instantChargeResult.isSuccess == true {
                    isChargeNowBottomSheet = true
                    optionData = instantChargeResult.instantChargeOptionsData?.options
                }else{
                    showAlertView = true
                    showAlertViewMsg = instantChargeResult.message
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
    
    fileprivate func instantChargeData(endTime: String) {
        Task {
            // <-----立即充電 - 建立預約單進行充電----->
            let instantChargeResult = await rModel.fetchInstantCharge(aSpaceID: spaceDetail?.space_id ?? 0, aEndTime: endTime)
            if instantChargeResult.isLogout {
                // true -> Refresh Token 過期 -> 重新登入
                let aRtoken = authManager.getRefreshToken() ?? ""
                let aEmail = authManager.getUserName() ?? ""
                _ = await TokenManager.shared.performLogout(rToken: aRtoken, aEmail: aEmail)
                showAlertView = true
                showAlertViewMsg = instantChargeResult.message
                // 1.5秒後自動關閉
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    withAnimation {
                        showAlertView = false
                        session.logout()
                    }
                }
            }else{
                if instantChargeResult.isSuccess == true {
                    let endDate:String = instantChargeResult.instantChargeData?.end_datetime ?? ""
                    let encryptEndDate = EvAES.encryptText(value: endDate)
                    showAlertView = true
                    showAlertViewMsg = "送出成功即將啟動電源"
                    // 1.5秒後自動關閉
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        withAnimation {
                            showAlertView = false
                            path.removeAll()
                        }
                    }
                }else{
                    showAlertView = true
                    showAlertViewMsg = instantChargeResult.message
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
    
    /// 依 m=settings 回傳的最晚結束時間，產生候補結束時間選項（每 15 分鐘一格）
    /// - 最晚時間由後端算好（現在+上限時數 / 下一筆預約-15分 / 當天24:00 取最早，已對齊 15 分格）
    /// - 起點：現在之後的第一個 15 分格，終點：waitlist_latest_end_time（含）
    /// - end_time 送後端（HH:mm，當天結束為 "24:00"）；end_datetime 僅供滾輪 tag 與標題日期顯示
    fileprivate func makeWaitlistEndOptions(settings: AvailableDatesData?, now: Date = Date()) -> [OptionsData] {
        guard let latestTime = settings?.waitlist_latest_end_time else { return [] }
        let parts = latestTime.split(separator: ":").compactMap { Int($0) }
        guard parts.count == 2 else { return [] }

        let calendar = Calendar(identifier: .gregorian)
        // 沒帶 date 給 m=settings，候補日 = 今天；候補不跨日，時刻 "24:00" = 今天 00:00 + 1440 分
        let dayStart = calendar.startOfDay(for: now)
        let latestMinutes = min(parts[0] * 60 + parts[1], 24 * 60)
        guard let latestEnd = calendar.date(byAdding: .minute, value: latestMinutes, to: dayStart) else { return [] }

        let grid = 15
        let minutesSinceDayStart = Int(now.timeIntervalSince(dayStart) / 60)
        let firstSlotMinutes = (minutesSinceDayStart / grid + 1) * grid
        guard var slot = calendar.date(byAdding: .minute, value: firstSlotMinutes, to: dayStart) else { return [] }

        let datetimeFormatter = DateFormatter()
        datetimeFormatter.locale = Locale(identifier: "en_US_POSIX")
        datetimeFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        let timeFormatter = DateFormatter()
        timeFormatter.locale = Locale(identifier: "en_US_POSIX")
        timeFormatter.dateFormat = "HH:mm"

        var options: [OptionsData] = []
        while slot <= latestEnd {
            let isDayEnd = !calendar.isDate(slot, inSameDayAs: dayStart)
            // 24:00 用當天 23:59:59 當 tag，讓 TimeBottomSheet 標題日期維持在候補日
            let datetimeText = isDayEnd
                ? datetimeFormatter.string(from: slot.addingTimeInterval(-1))
                : datetimeFormatter.string(from: slot)
            let duration = Int(ceil(slot.timeIntervalSince(now) / 60))
            options.append(OptionsData(end_datetime: datetimeText,
                                       end_time: isDayEnd ? "24:00" : timeFormatter.string(from: slot),
                                       duration_minutes: duration,
                                       label: "\(duration) 分鐘"))
            guard let next = calendar.date(byAdding: .minute, value: grid, to: slot) else { break }
            slot = next
        }
        return options
    }

    fileprivate func fetchWaitNowEndTimeData() {
        Task {
            // <-----立即候補 - 取得結束時間----->
            let waitNowEndDateResult = await rModel.fetchAvailableDates(aSpaceID: spaceDetail?.space_id ?? 0)
            if waitNowEndDateResult.isLogout {
                // true -> Refresh Token 過期 -> 重新登入
                let aRtoken = authManager.getRefreshToken() ?? ""
                let aEmail = authManager.getUserName() ?? ""
                _ = await TokenManager.shared.performLogout(rToken: aRtoken, aEmail: aEmail)
                showAlertView = true
                showAlertViewMsg = waitNowEndDateResult.message
                // 1.5秒後自動關閉
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    withAnimation {
                        showAlertView = false
                        session.logout()
                    }
                }
            }else{
                if waitNowEndDateResult.isSuccess == true {
                    let settings = waitNowEndDateResult.availableDatesData
                    let options = makeWaitlistEndOptions(settings: settings)
                    print("[waitlist] now=\(Date()) max_hours=\(settings?.waitlist_max_hours ?? -1) latest_end=\(settings?.waitlist_latest_end ?? "nil") latest_end_time=\(settings?.waitlist_latest_end_time ?? "nil") options=\(options.compactMap { $0.end_time })")
                    if options.isEmpty {
                        // waitlist_latest_end_time 為 null（今天整天不能候補）或已無可選時段
                        showAlertView = true
                        showAlertViewMsg = "目前無可候補的時段"
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            withAnimation {
                                showAlertView = false
                            }
                        }
                    } else {
                        optionData = options
                        fetchSpaceData(deviceCode: spaceDetail?.device_code ?? "")
                    }
                }else{
                    showAlertView = true
                    showAlertViewMsg = waitNowEndDateResult.message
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
    
    fileprivate func waitlistJoin(endTime: String) {
        Task {
            // <-----加入候補----->
            
            let now = Date()
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd"
            
            let formatterStartTime = DateFormatter()
            formatterStartTime.dateFormat = "HH:mm"
            
            let waitlistJoinResult = await rModel.fetchWaitlistJoin(aSpaceID: spaceDetail?.space_id ?? 0, aDate: formatter.string(from: now), aStartTime: formatterStartTime.string(from: now), aEndTime: endTime)
            if waitlistJoinResult.isLogout {
                // true -> Refresh Token 過期 -> 重新登入
                let aRtoken = authManager.getRefreshToken() ?? ""
                let aEmail = authManager.getUserName() ?? ""
                _ = await TokenManager.shared.performLogout(rToken: aRtoken, aEmail: aEmail)
                showAlertView = true
                showAlertViewMsg = waitlistJoinResult.message
                // 1.5秒後自動關閉
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    withAnimation {
                        showAlertView = false
                        session.logout()
                    }
                }
            }else{
                if waitlistJoinResult.isSuccess == true {
                    showAlertView = true
                    showAlertViewMsg = waitlistJoinResult.waitlistJoinData?.message ?? ""
                    // 1.5秒後自動關閉，再透過候補查詢取得完整資料後進候補隊伍頁
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        withAnimation {
                            showAlertView = false
                        }
                        waitlistDetail(isAfterJoin: true)
                    }
                }else{
                    showAlertView = true
                    showAlertViewMsg = waitlistJoinResult.message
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
    
    //候補查詢
    // isAfterJoin = true：剛加入候補後呼叫，查無候補時只提示，不再重新開啟加入候補流程
    fileprivate func waitlistDetail(isAfterJoin: Bool = false) {
        Task {
            let waitlistDetailResult = await rModel.fetchWaitlistDetail(aSpaceID: spaceDetail?.space_id ?? 0)
            if waitlistDetailResult.isLogout {
                // true -> Refresh Token 過期 -> 重新登入
                let aRtoken = authManager.getRefreshToken() ?? ""
                let aEmail = authManager.getUserName() ?? ""
                _ = await TokenManager.shared.performLogout(rToken: aRtoken, aEmail: aEmail)
                showAlertView = true
                showAlertViewMsg = waitlistDetailResult.message
                // 1.5秒後自動關閉
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    withAnimation {
                        showAlertView = false
                        session.logout()
                    }
                }
            }else{
                if waitlistDetailResult.isSuccess == true {
                    // 判斷依據是 waitlist（沒候補時後端回 null）；space_waitlist 不論有無候補都會有值
                    if let waitlist = waitlistDetailResult.waitlistDetailData?.waitlist {
                        // 有候補 → 直接進候補隊伍頁
                        waitlistData = waitlist
                        goNextWaitingListPage = true
                    } else if isAfterJoin {
                        // 剛加入卻查無候補（理論上不會發生）→ 只提示
                        showAlertView = true
                        showAlertViewMsg = "查無候補資料，請稍後再試"
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            withAnimation {
                                showAlertView = false
                            }
                        }
                    } else {
                        // 沒有候補 → 走加入候補流程
                        fetchWaitNowEndTimeData()
                    }

                    
                }else{
                    showAlertView = true
                    showAlertViewMsg = waitlistDetailResult.message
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
    
    //查詢車位資訊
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
                        
                        //判斷該車位是否正在充電中
                        if groupedSpaceResult[0].space.device_mode ?? 0 == DeviceMode.charging.rawValue {
                            showAlertView = true
                            showAlertViewMsg = "該車位目前已處於通電或充電執行狀態，請稍後再試"
                            // 1.5秒後自動關閉
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                withAnimation {
                                    showAlertView = false
                                }
                            }
                        }else{
                            isWaitNowBottomSheet = true
                        }
                        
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
    ReservationInfoView(path: .constant([]))
}
