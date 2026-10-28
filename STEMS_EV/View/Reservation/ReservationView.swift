//
//  ReservationView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/1/19.
//

import SwiftUI

enum reservationPage: Hashable {
    case info
    case date
    case time(selectedDate: String, seleectSpaceID: Int, selectMinDuration: Int, selectMaxDuration: Int)
    case confirm(startDate: String, startTime: String, endDate: String, endTime: String, totalTime: String, spaceID: Int, groupName: String)
}

struct ReservationView: View {
    @StateObject private var rModel = ReservationViewModel()
    @StateObject private var hModel = HistoryViewModel()
    @State private var goReservationPage = false
    @State private var goNextReservationDetailPage = false
    @State private var goNextReservationHistoryDetailPage = false
    
    @State private var groupedSpaces: [GroupedSpace] = []
    @State private var groupClickIndex: Int = -1
    @State private var reservationList:[ReservationListDetail] = []
    @State private var clickIndex: Int = -1
    @State private var reservationHistory:[ReservationsData] = []
    @State private var historyClickIndex: Int = -1
    
    @State private var showAlertView: Bool = false
    @State private var showAlertViewMsg: String = ""
    @State private var path: [reservationPage] = []
    let showTabBar: (Bool) -> Void
    @State private var currentIndex = 0
    @EnvironmentObject var session: SessionManager
    private let authManager = AuthenticationManager.shared
    var body: some View {
        NavigationStack (path: $path){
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
                VStack(alignment: .leading, spacing: 0) {
                    HStack {
                        Text("ReserveNow")
                            .font(.largeTitle)
                            .foregroundStyle(.white)
                            .bold()
                        Spacer()
                    
                    }
                    .padding(.top, 52)
                    .padding(.horizontal)
  
                    ScrollView {
                        //<-----選擇車位----->
                        HStack {
                            Text("請選擇車位(\(groupedSpaces.count))")
                                .font(.body)
                                .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255).opacity(1))
                            Spacer()
                        }
                        .padding(.leading,20)
                        .padding(.top,30)
                        .padding(.bottom,15)
                        LazyVStack {
                            ForEach(0..<groupedSpaces.count, id: \.self) { index in
                                ZStack {
                                    RoundedRectangle(cornerRadius: 20)
                                        .fill(grayColorHalfOpacity)
                                        .frame(height: 80)
                                    HStack {
                                        Spacer()
                                            .frame(width: 30)
                                        VStack (alignment: .leading){
                                            Spacer()
                                                .frame(height: 15)
                                            Text("\(groupedSpaces[index].siteName) \(groupedSpaces[index].space.space_name ?? "")")
                                                .font(.title3)
                                                .foregroundStyle(Color.white)
                                            Spacer()
                                                .frame(height: 10)
                                            Text("\(groupedSpaces[index].space.device_mode_name ?? "")|\(groupedSpaces[index].space.next_slot ?? "")")
                                                .foregroundStyle(groupedSpaces[index].space.device_mode == 2 || groupedSpaces[index].space.device_mode == 4 ? Color(red: 245/255, green: 84/255, blue: 84/255) : Color(red: 196/255, green: 196/255, blue: 196/255))
                                                .font(.callout)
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
                                    if groupedSpaces[index].space.device_mode == 2 || groupedSpaces[index].space.device_mode == 4 || groupedSpaces[index].space.device_mode == 5{
                                        showAlertView = true
                                        showAlertViewMsg = "\(groupedSpaces[index].space.device_mode_name ?? "")，無法進行預約"
                                        // 1.5秒後自動關閉
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                            withAnimation {
                                                showAlertView = false
                                            }
                                        }
                                    }else{
                                        path.append(.info)
                                        groupClickIndex = index
                                        showTabBar(false)
                                    }
                                    
                                }
                            }
                            
                        }
                        
//                        Text("AAAA")
//                            .font(.body)
//                            .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255).opacity(1))
//                            .underline()
//                            .padding(.top,20)
//                            .padding(.bottom,30)
                        
                        //<-----我的預約----->
                        if reservationList.count != 0 {
                            let itemWidth: CGFloat = 280
                            let spacing: CGFloat = 20
                            let sidePadding: CGFloat = 20
                            
                            HStack {
                                Text("我的預約(\(reservationList.count))")
                                    .font(.body)
                                    .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255).opacity(1))
                                Spacer()
                            }
                            .padding(.leading,20)
                            .padding(.top,30)
                            .padding(.bottom,15)
                            GeometryReader { geometry in
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: spacing) {
                                        ForEach(0..<reservationList.count, id: \.self) { index in
                                            VStack {
                                                Spacer()
                                                    .frame(height:30)
                                                    
                                                HStack {
                                                    Text("\(reservationList[index].date ?? "") \(reservationList[index].start_time ?? "")")
                                                        .foregroundStyle(.white)
                                                        .padding(.leading,20)
                                                    Spacer()
                                                }
                                                HStack {
                                                    Image("ChargingStation 1")
                                                        .foregroundStyle(Color.white)
                                                        .padding(.leading,20)
                                                    Text("\(reservationList[index].site_name ?? "") \(reservationList[index].space_name ?? "")")
                                                        .foregroundStyle(.white)
                                                    Spacer()
                                                }
                                                HStack {
                                                    Image("Alarm")
                                                        .foregroundStyle(Color.white)
                                                        .padding(.leading,20)
                                                    Text("\(calculateDuration(start: reservationList[index].start_time ?? "", end: reservationList[index].end_time ?? "") ?? "")")
                                                        .foregroundStyle(.white)
                                                    Spacer()
                                                }.padding(.bottom,10)
                                                
                                                HStack {
                                                    Text("Detail")
                                                        .foregroundStyle(.white)
                                                        .padding(.leading,20)
                                                        .underline()
                                                    Image("CaretRight_s")
                                                    Spacer()
                                                    Text("\(index + 1)")
                                                        .font(.system(size: 50))
                                                        .bold()
                                                    Spacer()
                                                        .frame(width:40)
                                                }
                                                Spacer()
                                                    

                                            }
                                            .frame(width: itemWidth, height: 180)
                                            .background(LinearGradient(
                                                gradient: Gradient(colors: [
                                                    Color(red: 98/255, green: 86/255, blue: 228/255).opacity(0.5),Color(red:  62/255, green: 162/255, blue: 192/255).opacity(0.5)
                                                    
                                                ]),
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            ))
                                            .cornerRadius(30)
                                            .onTapGesture {
                                                goNextReservationDetailPage = true
                                                clickIndex = index
                                                showTabBar(false)
                                            }
                                        }
                                    }
                                    .padding(.leading, currentIndex == 0 ? sidePadding :
                                                currentIndex == reservationList.count - 1 ? geometry.size.width - itemWidth - sidePadding :
                                                sidePadding)
                                    .padding(.trailing, currentIndex == reservationList.count - 1 ? sidePadding : 60)
                                }
                                .content.offset(x: -CGFloat(currentIndex) * (itemWidth + spacing))
                                .animation(.spring(response: 0.4, dampingFraction: 0.75), value: currentIndex)
                                .gesture(
                                    DragGesture()
                                        .onEnded { value in
                                            let offset = value.translation.width
                                            let newIndex = offset > 50 ? max(currentIndex - 1, 0) :
                                            offset < -50 ? min(currentIndex + 1, reservationList.count - 1) :
                                            currentIndex
                                            currentIndex = newIndex
                                        }
                                )//處理手勢滑動邏輯
                            }
                            .frame(height: 150)
                            Spacer()
                                .frame(height: 30)
                        }
                        
                        
                        //<-----歷史紀錄----->
                        HStack {
                            Text("近5筆歷史紀錄")
                                .font(.body)
                                .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255).opacity(1))
                            Spacer()
                        }
                        .padding(.leading,20)
                        .padding(.top,30)
                        .padding(.bottom,15)
                        let displayCount = min(5, reservationHistory.count)
                        ForEach (0..<displayCount, id: \.self) { index in
                            if displayCount - 1 == index {
                                //為了達到最後一則訊息不會被tab bar擋住，製作一筆空白資料，用黑色底
                                ZStack {
                                    RoundedRectangle(cornerRadius: 20)
                                        .fill(Color.clear)
                                        .frame(height: 80)
                                }
                                .padding(EdgeInsets(top: 0, leading: 5, bottom: 5, trailing: 5))
                                
                            }else{
                                HStack {
                                    Spacer()
                                        .frame(width: 20)
                                    Text("\(reservationHistory[index].date ?? "") \(reservationHistory[index].start_time ?? "")")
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
                                        
                                        switch reservationHistory[index].status ?? 0 {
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
                                        Text(reservationHistory[index].status_name ?? "")
                                            .foregroundStyle(reservationHistory[index].status == 2 ? Color(red: 245/255, green: 84/255, blue: 84/255) : Color(red: 196/255, green: 196/255, blue: 196/255))
                                            .font(.title3)
                                        Spacer()
                                            
                                        Text("\(calculateDuration(start: reservationHistory[index].start_time ?? "", end: reservationHistory[index].end_time ?? "") ?? "")")
                                            .foregroundStyle(reservationHistory[index].status == 2 ? Color(red: 245/255, green: 84/255, blue: 84/255) : Color(red: 196/255, green: 196/255, blue: 196/255))
                                            .font(.title3)
                                        
                                        Spacer()
                                            .frame(width : 10)
                                        Image("CaretRight")
                                        Spacer()
                                            .frame(width : 20)
                                    }
                                }
                                .padding(EdgeInsets(top: 0, leading: 20, bottom: 5, trailing: 20))
                                .onTapGesture {
                                    goNextReservationHistoryDetailPage = true
                                    historyClickIndex = index
                                    showTabBar(false)
                                }
                            }
                        }
                    }
                }
                .onChange(of: path) { newValue in
                    if newValue.isEmpty  {
                        // 回到首頁了！可以在這裡觸發 action
                        showTabBar(true)
                    }
                }
                .onAppear {
                    fetchReservationData()
                }
                .navigationDestination(isPresented: $goReservationPage) {
                    
                }
                .navigationDestination(isPresented: $goNextReservationDetailPage) {
                    if clickIndex != -1 {
                        ReservationDetailView(detail: reservationList[clickIndex] ,dismissAction: {
                            showTabBar(true) //顯示TabBar
                            clickIndex = -1
                        })
                    }
                }
                .navigationDestination(for: reservationPage.self) { page in
                    switch page {
                    case .info:
                        if groupClickIndex != -1 {
                            ReservationInfoView(spaceDetail: groupedSpaces[groupClickIndex].space, path: $path)
                        }
                    case .date:
                        if groupClickIndex != -1 {
                            ReservationSelectDateView(spaceDetail: groupedSpaces[groupClickIndex].space, path: $path)
                        }
                    case .time(let selectedDate, let selectSpaceID, let selectMinDuration, let selectMaxDuration):
                        ReservationSelectTimeView(selectSpaceID: selectSpaceID, selectDateTime: selectedDate, minDurationMinutes: selectMinDuration, maxDurationMinutes: selectMaxDuration, path: $path)
                    case .confirm(let startDate, let startTime, let endDate, let endTime, let totalTime, let spaceID, let groupName):
                        ConfirmReservation(startDate: startDate, startTime: startTime, endDate: endDate, endTime: endTime, totalTime: totalTime , spaceID: spaceID, groupName: groupName, path: $path)
                    }
                }
                .navigationDestination(isPresented: $goNextReservationHistoryDetailPage) {
                    if historyClickIndex != -1 {
                        ReservationHistoryDetailView(detail: reservationHistory[historyClickIndex],dismissAction: {
                            showTabBar(true) //顯示TabBar
                        })
                    }
                    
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
        }
    }
    
    //MARK: - Assistant Methods
    
    fileprivate func fetchReservationData() {
        Task {
            // <-----我的車位----->
            let spaceResult = await rModel.fetchMyParkingSpaceList()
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
                            // 只顯示有開啟預約的車位
                            let spaces = (group.spaces ?? []).filter { $0.reservation_enabled == true }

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
            
            
            // <-----我的預約----->
            let result = await rModel.fetchMyReservationList()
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
                    reservationList = result.reservationListData?.reservations ?? []
                    currentIndex = 0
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
            
            // <-----預約紀錄----->
            let historyResult = await hModel.fetchReservationHistory()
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
                    reservationHistory = historyResult.reservationHistoryData?.reservations ?? []
                    //為了達到最後一則訊息不會被tab bar擋住，製作一筆空白資料
                    reservationHistory.append(ReservationsData(reservation_id: -1,space_id: 0,space_name: "",group_name: "",date:  "",start_time: "", end_time: "", status: -1,status_name: "",rate_period: "",rate_period_name: "" ))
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
    ReservationView{ value in
        
    }
}
