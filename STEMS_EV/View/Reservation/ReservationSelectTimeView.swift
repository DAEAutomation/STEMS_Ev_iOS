//
//  ReservationSelectTimeView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/1/21.
//

import SwiftUI

// MARK: - SlotIndex（用於記錄選取位置）
struct SlotIndex: Equatable {
    let dateKey: String
    let time: String
}

struct ReservationSelectTimeView: View {
    @State var selectSpaceID: Int = 0
    @State var selectDateTime: String = ""
    @State var minDurationMinutes: Int = 0
    @State var maxDurationMinutes: Int = 0
    @StateObject private var rModel = ReservationViewModel()
    @State private var goNextRateScheduleOverviewPage = false

    @State private var datesDict: [String: Dates] = [:]
    @State private var spaceID: Int = 0
    @State private var spaceName: String = ""
    @State private var groupName: String = ""
    @State private var deviceCode: String = ""

    @State private var showAlertView: Bool = false
    @State private var showAlertViewMsg: String = ""
    
    @State private var showTimeWarning: Bool = false

    // MARK: 選取狀態
    @State private var selectedStart: SlotIndex? = nil
    @State private var selectedEnd: SlotIndex? = nil

    @Binding var path: [reservationPage]
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var session: SessionManager
    private let authManager = AuthenticationManager.shared

    // 設定四欄的 GridItem 配置
    let columns = [
        GridItem(.flexible(), spacing: 5),
        GridItem(.flexible(), spacing: 5),
        GridItem(.flexible(), spacing: 5),
        GridItem(.flexible())
    ]

    // MARK: - 攤平所有 slot 成有序陣列
    var flatSlots: [(dateKey: String, slot: TimeSlot)] {
        let sortedDates = datesDict.keys.sorted()
        return sortedDates.flatMap { dateKey in
            (datesDict[dateKey]?.slots ?? []).map { (dateKey, $0) }
        }
    }

    // MARK: - 判斷某個 slot 是否在選取範圍內
    func isInRange(dateKey: String, time: String) -> Bool {
        guard let start = selectedStart else { return false }

        // 只有起點，尚未選終點
        if selectedEnd == nil {
            return start.dateKey == dateKey && start.time == time
        }

        guard let end = selectedEnd else { return false }

        let flat = flatSlots
        guard
            let si = flat.firstIndex(where: { $0.dateKey == start.dateKey && $0.slot.time == start.time }),
            let ei = flat.firstIndex(where: { $0.dateKey == end.dateKey   && $0.slot.time == end.time }),
            let ci = flat.firstIndex(where: { $0.dateKey == dateKey       && $0.slot.time == time })
        else { return false }

        let lo = min(si, ei), hi = max(si, ei)
        return ci >= lo && ci <= hi
    }

    // MARK: - 點擊處理
    func handleTap(dateKey: String, time: String, status: String) {
        // full / past 不可點擊
        if status == "full" || status == "past" { return }

        if selectedStart == nil {
            // 第一次點擊 → 設起點
            selectedStart = SlotIndex(dateKey: dateKey, time: time)
            selectedEnd = nil
            return
        }

        let tapped = SlotIndex(dateKey: dateKey, time: time)

        // 再次點擊同一格 → 取消全部選取
        if tapped == selectedStart {
            selectedStart = nil
            selectedEnd = nil
            return
        }

        // 計算範圍
        let flat = flatSlots
        guard
            let si = flat.firstIndex(where: {
                $0.dateKey == selectedStart!.dateKey && $0.slot.time == selectedStart!.time
            }),
            let ti = flat.firstIndex(where: {
                $0.dateKey == dateKey && $0.slot.time == time
            })
        else { return }

        let lo = min(si, ti), hi = max(si, ti)
        let rangeSlots = flat[lo...hi]

        // 範圍內有 full / past → 不允許，靜默忽略
        let hasBlocked = rangeSlots.contains {
            $0.slot.status == "full" || $0.slot.status == "past"
        }
        if hasBlocked { return }

        // 全部 available → 確認選取(依時間先後排序,逆向點擊也會校正)
        let loSlot = flat[lo]
        let hiSlot = flat[hi]
        selectedStart = SlotIndex(dateKey: loSlot.dateKey, time: loSlot.slot.time ?? "")
        selectedEnd = SlotIndex(dateKey: hiSlot.dateKey, time: hiSlot.slot.time ?? "")
    }

    // MARK: - Body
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
                        .frame(width: 200)
                        .padding(.top, 0)
                        .padding(.trailing, 0)
                }
                Spacer()
            }

            VStack {
                Spacer()
                    .frame(height: 10)

                // 頂部導覽列
                ZStack {
                    Text(spaceName)
                        .foregroundStyle(.white)
                        .font(.title3)
                        .bold()
                    HStack {
                        Button(action: {
                            dismiss()
                        }, label: {
                            Image("ArrowBendUpLeft")
                        })
                        Spacer()
                    }
                    .padding(.leading, 10)
                }

                Spacer()
                    .frame(height: 20)

                // 標題
                HStack {
                    Text("請選擇預約時段")
                        .font(.body)
                        .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255))
                    Spacer()
                }
                .padding(.leading, 20)
                .padding(.top, 30)
                .padding(.bottom, 15)

                // 圖例
                HStack {
                    Spacer()
                        .frame(width: 20)
                    Rectangle()
                        .fill(Color(red: 192/255, green: 50/255, blue: 50/255))
                        .frame(width: 10, height: 10)
                        .cornerRadius(2)
                    Text("額滿")
                        .font(.callout)
                        .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255))

                    Rectangle()
                        .fill(Color(red: 44/255, green: 44/255, blue: 44/255))
                        .frame(width: 10, height: 10)
                        .cornerRadius(2)
                    Text("不可選")
                        .font(.callout)
                        .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255))

                    Rectangle()
                        .fill(LinearGradient(
                            gradient: Gradient(colors: [
                                Color(red: 123/255, green: 88/255, blue: 219/255),
                                Color(red: 123/255, green: 53/255, blue: 127/255)
                            ]),
                            startPoint: .top,
                            endPoint: .bottom
                        ))
                        .frame(width: 10, height: 10)
                        .cornerRadius(2)
                    Text("已選")
                        .font(.callout)
                        .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255))

                    Spacer()

                    Text("費率時段")
                        .font(.callout)
                        .foregroundStyle(Color.white)
                        .underline()
                        .onTapGesture {
                            goNextRateScheduleOverviewPage = true
                        }
                    Spacer()
                        .frame(width: 20)
                }

                Spacer()
                    .frame(height: 20)

                // 日期排序
                let sortedDates = datesDict.keys.sorted()

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {

                        ForEach(sortedDates, id: \.self) { dateKey in
                            let schedule = datesDict[dateKey]!

                            // 日期標題
                            HStack {
                                Text(dateKey)
                                    .font(.body)
                                    .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255))
                                Spacer()
                            }

                            // Slot Grid
                            LazyVGrid(columns: columns, spacing: 5) {
                                ForEach(schedule.slots ?? [], id: \.time) { slot in
                                    let time = slot.time ?? ""
                                    let status = slot.status ?? ""
                                    let inRange = isInRange(dateKey: dateKey, time: time)

                                    ZStack {
                                        // 基底背景
                                        RoundedRectangle(cornerRadius: 13)
                                            .fill(slotBkColor(status))
                                            .frame(height: 40)

                                        // 選取高亮 overlay
                                        if inRange {
                                            RoundedRectangle(cornerRadius: 13)
                                                .fill(LinearGradient(
                                                    gradient: Gradient(colors: [
                                                        Color(red: 123/255, green: 88/255, blue: 219/255),
                                                        Color(red: 123/255, green: 53/255, blue: 127/255)
                                                    ]),
                                                    startPoint: .top,
                                                    endPoint: .bottom
                                                ))
                                        }

                                        Text(time)
                                            .foregroundColor(inRange ? .white : slotTextColor(status))
                                            .bold()
                                    }
                                    .onTapGesture {
                                        withAnimation(.easeInOut(duration: 0.15)) {
                                            handleTap(dateKey: dateKey, time: time, status: status)
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .padding()
                }

                Spacer()
                    .frame(height: 20)

                // 時長顯示
                HStack {
                    Text("選擇時長")
                        .font(.body)
                        .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255))
                    Spacer()
                    Text(calculateDuration(start: selectedStart, end: selectedEnd) ?? "")
                        .font(.title2)
                }
                .padding(.leading, 20)
                .padding(.trailing, 20)
                .padding(.top, 30)
                .padding(.bottom, 5)

                if showTimeWarning {
                    HStack {
                        Spacer()
                        Text("*時長需介於 \(minDurationMinutes/60) 到 \(maxDurationMinutes/60) 小時之間")
                            .font(.caption)
                            .foregroundStyle(Color(red: 245/255, green: 84/255, blue: 84/255))
                    }
                    .padding(.trailing, 20)
                }
                

                // 下一步按鈕
                Button(action: {
                    guard let start = selectedStart, let end = selectedEnd else {
                        // 尚未完成選取，可以在這裡提示用戶
                        showAlertView = true
                        showAlertViewMsg = "尚未完成選取"
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            withAnimation {
                                showAlertView = false
                            }
                        }
                        return
                    }
                    print("開始：\(start.dateKey) \(start.time)")
                    print("結束：\(end.dateKey) \(end.time)")
                    
                    let result = isDurationInRange(start: start, end: end, minMinutes: minDurationMinutes, maxMinutes: maxDurationMinutes)
                    if result {
                        showTimeWarning = false
                        path.append(.confirm(startDate: start.dateKey, startTime: start.time, endDate: end.dateKey, endTime: end.time, totalTime: calculateDuration(start: selectedStart, end: selectedEnd) ?? "", spaceID: spaceID, groupName: groupName))
                    }else{
                        showTimeWarning = true
                    }
                    
                    
                }, label: {
                    Text("NextStep")
                        .frame(maxWidth: .infinity)
                        .frame(height: 40)
                        .foregroundStyle(Color.white)
                        .background(
                            Gradient(colors: [
                                Color(red: 96/255, green: 188/255, blue: 229/255),
                                Color(red: 114/255, green: 83/255, blue: 199/255)
                            ]),
                            in: RoundedRectangle(cornerRadius: 7, style: .continuous)
                        )
                        .padding(.leading, 12)
                        .padding(.trailing, 12)
                        .cornerRadius(30)
                })
                .padding(.top, 35)

                Spacer()
            }
            .onAppear {
                Task {
                    var dateSt:String = ""
                    var timeSt:String = ""
                    let inputFormatter = DateFormatter()
                    inputFormatter.dateFormat = "yyyy-MM-dd HH:mm"

                    if let date = inputFormatter.date(from: selectDateTime) {
                        let dateFormatter = DateFormatter()
                        dateFormatter.dateFormat = "yyyy-MM-dd"
                        dateSt = dateFormatter.string(from: date) // "2026-03-23"

                        let timeFormatter = DateFormatter()
                        timeFormatter.dateFormat = "HH:mm"
                        timeSt = timeFormatter.string(from: date) // "12:00"
                    }
                    
                    
                    let result = await rModel.fetchAvailableTimeSlot(
                        aSpaceID: selectSpaceID,
                        selectDate: dateSt,
                        selectTime: timeSt
                    )
                    if result.isLogout {
                        let aRtoken = authManager.getRefreshToken() ?? ""
                        let aEmail = authManager.getUserName() ?? ""
                        _ = await TokenManager.shared.performLogout(rToken: aRtoken, aEmail: aEmail)
                        showAlertView = true
                        showAlertViewMsg = result.message
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            withAnimation {
                                showAlertView = false
                                session.logout()
                            }
                        }
                    } else {
                        if result.isSuccess == true {
                            spaceID = result.availableTimeSlotData?.space_id ?? 0
                            spaceName = result.availableTimeSlotData?.space_name ?? ""
                            groupName = result.availableTimeSlotData?.group_name ?? ""
                            deviceCode = result.availableTimeSlotData?.device_code ?? ""
                            guard let dates = result.availableTimeSlotData?.dates else { return }
                            datesDict = dates
                            for (dateKey, schedule) in dates {
                                print("日期：\(dateKey)")
                                print("營業時間：\(schedule.operating_start ?? "") ~ \(schedule.operating_end ?? "")")
                                for slot in schedule.slots ?? [] {
                                    print("  \(slot.time ?? "") - \(slot.status ?? "")")
                                }
                            }
                        } else {
                            showAlertView = true
                            showAlertViewMsg = result.message
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                withAnimation {
                                    showAlertView = false
                                }
                            }
                        }
                    }
                }
            }
            .navigationDestination(isPresented: $goNextRateScheduleOverviewPage) {
                RateScheduleOverview(deviceCode: deviceCode)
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
        .toolbar(.hidden, for: .navigationBar)
    }
    
    //MARK: - Assistant Methods

    //背景顏色（未選取狀態）
    func slotBkColor(_ status: String) -> Color {
        switch status {
        case "available":
            return Color(red: 44/255, green: 44/255, blue: 44/255).opacity(0.5)
        case "full":
            return Color(red: 245/255, green: 84/255, blue: 84/255).opacity(0.2)
        case "past":
            return Color(red: 44/255, green: 44/255, blue: 44/255).opacity(0.3)
        default:
            return Color(red: 44/255, green: 44/255, blue: 44/255).opacity(0.5)
        }
    }

    //文字顏色（未選取狀態）
    func slotTextColor(_ status: String) -> Color {
        switch status {
        case "available":
            return Color.white
        case "full":
            return Color(red: 245/255, green: 84/255, blue: 84/255)
        case "past":
            return Color.white.opacity(0.3)
        default:
            return Color(red: 44/255, green: 44/255, blue: 44/255).opacity(0.5)
        }
    }
    
    //計算時間
    fileprivate func calculateDuration(start: SlotIndex?, end: SlotIndex?) -> String? {
        guard let start, let end else { return nil }
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm"

        guard let startDate = formatter.date(from: "\(start.dateKey) \(start.time)"),
              let endDate = formatter.date(from: "\(end.dateKey) \(end.time)") else { return nil }

        let diff = abs(endDate.timeIntervalSince(startDate))
        let hours = Int(diff) / 3600
        let minutes = (Int(diff) % 3600) / 60

        return "\(hours) 小時 \(minutes) 分鐘"
    }

    //比對時長
    func isDurationInRange(start: SlotIndex?, end: SlotIndex?, minMinutes: Int, maxMinutes: Int) -> Bool {
        guard let start, let end else { return false }
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm"

        guard let startDate = formatter.date(from: "\(start.dateKey) \(start.time)"),
              let endDate = formatter.date(from: "\(end.dateKey) \(end.time)") else { return false }

        let diff = abs(endDate.timeIntervalSince(startDate))
        let totalMinutes = Int(diff) / 60

        return totalMinutes >= minMinutes && totalMinutes <= maxMinutes
    }
}

#Preview {
    ReservationSelectTimeView(path: .constant([]))
}
