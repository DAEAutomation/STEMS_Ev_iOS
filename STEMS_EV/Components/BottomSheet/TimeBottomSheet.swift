//
//  TimeBottomSheet.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/1/22.
//

import SwiftUI

struct TimeBottomSheet: View {

    var bottomTitle: String
    var contenTilte:String
    var oneBtnText: String
    var oneBtnAction: ((String) -> ())
    var optionsData: [OptionsData]?

    // 選中的結束時間(存 end_datetime，直接送後端)
    @State private var selectedEndDatetime: String = ""

    // 「最長時間」= duration_minutes 最大的那格
    private var longestEndDatetime: String? {
        optionsData?.max(by: { ($0.duration_minutes ?? 0) < ($1.duration_minutes ?? 0) })?.end_datetime
    }

    // 標題日期跟著當前選中的那格走，滾到隔天就顯示隔天(尚未選定時退回第一筆)
    private var headerDateText: String {
        let raw = selectedEndDatetime.isEmpty
            ? (optionsData?.first?.end_datetime ?? "")
            : selectedEndDatetime
        return Self.formatDate(raw)
    }

    // "2026-07-20 12:15:00" -> "2026/07/20 (一)"
    private static func formatDate(_ raw: String) -> String {
        let inFormatter = DateFormatter()
        inFormatter.locale = Locale(identifier: "en_US_POSIX")
        inFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        guard let date = inFormatter.date(from: raw) else {
            // 後端格式意外時，至少把日期部分切出來顯示
            return String(raw.prefix(10)).replacingOccurrences(of: "-", with: "/")
        }
        let weekdays = ["日", "一", "二", "三", "四", "五", "六"]
        let weekday = Calendar(identifier: .gregorian).component(.weekday, from: date) // 1 = 週日
        let outFormatter = DateFormatter()
        outFormatter.locale = Locale(identifier: "en_US_POSIX")
        outFormatter.dateFormat = "yyyy/MM/dd"
        return "\(outFormatter.string(from: date)) (\(weekdays[weekday - 1]))"
    }

    // 每一列：時間置中；最長那格的「最長時間」獨立靠右
    // 用固定寬度(整個滾輪寬)讓列撐滿，否則 .wheel 的列只有內容寬、Spacer 推不到右緣
    private func pickerRow(_ option: OptionsData, width: CGFloat) -> some View {
        ZStack {
            Text(option.end_time ?? "")
            if let longest = longestEndDatetime, option.end_datetime == longest {
                HStack {
                    Spacer()
                    Text("最長時間")
                        .font(.footnote)
                        .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                        .padding(.trailing, 24)
                }
            }
        }
        .frame(width: width)
    }

    @ViewBuilder
    private func endDatetimePicker() -> some View {
        GeometryReader { geo in
            Picker("", selection: $selectedEndDatetime) {
                ForEach(optionsData ?? [], id: \.end_datetime) { option in
                    pickerRow(option, width: geo.size.width)
                        .tag(option.end_datetime ?? "")
                }
            }
            .pickerStyle(.wheel)
            .labelsHidden()
        }
        .frame(height: 180)
        .onAppear {
            if selectedEndDatetime.isEmpty,
               let longest = longestEndDatetime {
                selectedEndDatetime = longest
            }
        }
    }

    var body: some View {
        VStack {
            HStack {
                Text(bottomTitle)
                    .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                    .font(.callout)
                Spacer()
            }
            .padding(.top,30)
            .padding(.leading,30)
            Spacer()
                .frame(height: 24)
            Rectangle()
                .frame(height: 1)
                .foregroundColor(Color(red: 65/255, green: 65/255, blue: 65/255))
                .padding(.leading, 16)
                .padding(.trailing, 16)

            Spacer()
                .frame(height: 20)
            Text(headerDateText)
                .font(.title2)
                .foregroundStyle(.white)
                .animation(.easeInOut(duration: 0.15), value: headerDateText)
            Spacer()
                .frame(height: 10)
            endDatetimePicker()
            Spacer()
                .frame(height: 35)
            Button(action: {
                oneBtnAction(selectedEndDatetime)
            }, label: {
                Text(oneBtnText)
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
            Spacer()
                .frame(height: 30)

            Spacer()
                .frame(height: 30)
        }
        .background(grayColor)
    }
}

#Preview {
    TimeBottomSheet(
        bottomTitle: "請選擇充電結束時間",
        contenTilte: "",
        oneBtnText: "開始充電",
        oneBtnAction: { _ in },
        // 跨日假資料：22:50 開始，選項從當日 23:00 一路跨到隔日
        optionsData: [
            OptionsData(end_datetime: "2026-07-20 23:00:00", end_time: "23:00", duration_minutes: 10, label: "10 分鐘"),
            OptionsData(end_datetime: "2026-07-20 23:15:00", end_time: "23:15", duration_minutes: 25, label: "25 分鐘"),
            OptionsData(end_datetime: "2026-07-20 23:30:00", end_time: "23:30", duration_minutes: 40, label: "40 分鐘"),
            OptionsData(end_datetime: "2026-07-20 23:45:00", end_time: "23:45", duration_minutes: 55, label: "55 分鐘"),
            OptionsData(end_datetime: "2026-07-21 00:00:00", end_time: "00:00", duration_minutes: 70, label: "70 分鐘"),
            OptionsData(end_datetime: "2026-07-21 00:15:00", end_time: "00:15", duration_minutes: 85, label: "85 分鐘"),
            OptionsData(end_datetime: "2026-07-21 00:30:00", end_time: "00:30", duration_minutes: 100, label: "100 分鐘"),
            OptionsData(end_datetime: "2026-07-21 01:00:00", end_time: "01:00", duration_minutes: 130, label: "130 分鐘"),
            OptionsData(end_datetime: "2026-07-21 03:45:00", end_time: "03:45", duration_minutes: 295, label: "295 分鐘")
        ]
    )
}
