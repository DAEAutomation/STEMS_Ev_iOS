//
//  ReservationSelectDateView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/1/21.
//

import SwiftUI

struct ReservationSelectDateView: View {
    @State var spaceDetail:Spaces?
    @StateObject private var rModel = ReservationViewModel()
    @State private var selectedDate = Date()
    @State private var selectedDateString: String = ""
    
    @State private var minDate: Date? = nil
    @State private var maxDate: Date? = nil
    @State private var displayMonth: Date = Date()
    
    @State private var selectMinDurationMinutes: Int = 0
    @State private var selectMaxDurationMinutes: Int = 0
    
    private let calendar = Calendar.current
    private let columns = Array(repeating: GridItem(.flexible()), count: 7)
    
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
                    Text(spaceDetail?.space_name ?? "")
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
                    .frame(height: 20)
                HStack {
                    Text("請選擇預約日期")
                        .font(.body)
                        .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255).opacity(1))
                    Spacer()
                }
                .padding(.leading,20)
                .padding(.top,30)
                .padding(.bottom,15)
                Spacer()
                    .frame(height: 20)

                // <-----自定義日期選擇器----->
                VStack {
                    // 月份切換
                    HStack {
                        Button("<") { changeMonth(-1) }
                        Spacer()
                        Text(displayMonth.formatted(.dateTime.year().month()))
                            .foregroundStyle(.white)
                            .bold()
                        Spacer()
                        Button(">") { changeMonth(1) }
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal)
                    .padding(.bottom,5)
                    
                    // 星期標題
                    LazyVGrid(columns: columns) {
                        ForEach(["日","一","二","三","四","五","六"], id: \.self) { day in
                            Text(day)
                                .foregroundStyle(.gray)
                                .font(.caption)
                        }
                    }
                    
                    // 日期格子
                    LazyVGrid(columns: columns, spacing: 8) {
                        ForEach(Array(daysInMonth().enumerated()), id: \.offset) { _, date in
                            if let date = date {
                                let isSelected = calendar.isDate(date, inSameDayAs: selectedDate)
                                let isToday = calendar.isDateInToday(date)
                                let isEnabled: Bool = {
                                    guard let minDate, let maxDate else { return false }
                                    return date >= calendar.startOfDay(for: minDate)
                                        && date <= calendar.startOfDay(for: maxDate)
                                }()
                                
                                Button(action: {
                                    if isEnabled {
                                            if calendar.isDateInToday(date) {
                                                // 今天 -> 用當下時間
                                                selectedDate = Date()
                                            } else {
                                                // 其他天 -> 00:00
                                                selectedDate = calendar.startOfDay(for: date)
                                            }
                                        }
                                }) {
                                    Text("\(calendar.component(.day, from: date))")
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 36)
                                        .background(
                                            Circle()
                                                .fill(isSelected
                                                      ? Color(red: 96/255, green: 188/255, blue: 229/255)
                                                      : isToday ? Color.white.opacity(0.2)
                                                      : Color.clear)
                                        )
                                        .foregroundStyle(isEnabled ? .white : .gray.opacity(0.4))
                                }
                                .disabled(!isEnabled)
                            } else {
                                Text("")
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 36)
                            }
                        }
                    }
                }
                
                Spacer()
                    .frame(height: 20)
                
                Button(action: {
                    path.append(.time(selectedDate: selectedDateString, seleectSpaceID: spaceDetail?.space_id ?? 0, selectMinDuration: selectMinDurationMinutes, selectMaxDuration: selectMaxDurationMinutes))
                }, label: {
                    Text("NextStep")
                        .frame(maxWidth: .infinity)
                        .frame(height: 40)
                        .foregroundStyle(Color.white)
                    
                        .background(
                            Gradient(colors: [Color(red: 96/255, green: 188/255, blue: 229/255), Color(red: 114/255, green: 83/255, blue: 199/255)]),
                            in: RoundedRectangle(
                                cornerRadius: 7,
                                style: .continuous
                            )
                        )
                        .padding(.leading,12)
                        .padding(.trailing,12)
                        .cornerRadius(30)
                })
                .padding(.top,25)
                Spacer()
            }
            .onAppear {
                Task {
                    let result = await rModel.fetchAvailableDates(aSpaceID: spaceDetail?.space_id ?? 0)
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
                            
                            let minDateSt: String = result.availableDatesData?.min_date ?? ""
                            let maxDateSt: String = result.availableDatesData?.max_date ?? ""
                            let formatter = DateFormatter()
                            formatter.dateFormat = "yyyy-MM-dd"

                            let minD = formatter.date(from: minDateSt) ?? Date()
                            let maxD = formatter.date(from: maxDateSt) ?? Date()
                            minDate = minD
                            maxDate = maxD
                            selectedDate = minD
                            displayMonth = minD
                            selectMinDurationMinutes = result.availableDatesData?.min_duration_minutes ?? 0
                            selectMaxDurationMinutes = result.availableDatesData?.max_duration_minutes ?? 0
                            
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
            .onChange(of: selectedDate) { newDate in
                let formatter = DateFormatter()
                formatter.dateFormat = "yyyy-MM-dd HH:mm"
                if calendar.isDateInToday(newDate) {
                    selectedDateString = formatter.string(from: Date()) // 今天用當下時間
                } else {
                    selectedDateString = formatter.string(from: newDate) // 其他天已是 00:00
                }
                print("選擇的日期：\(selectedDateString)")
            }
        }
        .toolbar(.hidden, for: .navigationBar) // 隱藏 NavigationBar
    }
    
    func changeMonth(_ value: Int) {
            displayMonth = calendar.date(byAdding: .month, value: value, to: displayMonth) ?? displayMonth
        }
        
        func daysInMonth() -> [Date?] {
            let range = calendar.range(of: .day, in: .month, for: displayMonth)!
            let firstDay = calendar.date(from: calendar.dateComponents([.year, .month], from: displayMonth))!
            let weekday = calendar.component(.weekday, from: firstDay) - 1
            
            var days: [Date?] = Array(repeating: nil, count: weekday)
            for day in range {
                days.append(calendar.date(byAdding: .day, value: day - 1, to: firstDay))
            }
            return days
        }
}

#Preview {
    ReservationSelectDateView(path: .constant([]))
}
