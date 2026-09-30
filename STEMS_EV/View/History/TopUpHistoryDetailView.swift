//
//  TopUpHistoryDetailView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/3/5.
//

import SwiftUI

struct TopUpHistoryDetailView: View {
    
    @State var content: RecordsData?
    @Environment(\.dismiss) private var dismiss
    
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
                    Text("儲值紀錄")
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
                    .frame(height: 30)
                
                HStack {
                    Spacer()
                        .frame(width: 20)
                    Text(content?.channel_name ?? "")
                        .foregroundStyle(.white)
                        .font(.title2)
                        .bold()
                    Spacer()
                }
                .onTapGesture {
                    
                    
                }
                Spacer()
                    .frame(height: 50)
                HStack {
                    Spacer()
                        .frame(width: 20)
                    Text(formatISODate(content?.tx_timestamp ?? ""))
                        .foregroundStyle(.white)
                        .font(.callout)
                    Spacer()
                }
                
                if content?.tx_type == "admin" {
                    adminView()
                }else if content?.tx_type == "kiosk" {
                    kioskView()
                }else if content?.tx_type == "pay" {
                    mobilePayView()
                }
                
                if content?.tx_state == 3 {
                    HStack {
                        Spacer()
                            .frame(width: 20)
                        Text("*失敗原因：儲值機斷線")
                            .font(.body)
                            .foregroundStyle(Color(red: 245/255, green: 84/255, blue: 84/255))
                        Spacer()
                    }
                }
                Spacer()
            }
        }
        .toolbar(.hidden, for: .navigationBar) // 隱藏 NavigationBar
    }
    
    //MARK: -Subviews
    
    fileprivate func adminView() -> some View {
        VStack {
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(grayColorHalfOpacity)
                    .frame(height: 220)
                VStack {
                    HStack (){
                        Spacer()
                            .frame(width: 20)
                        Text("TransactionType")
                            .font(.title3)
                            .foregroundStyle(Color.white)
                            .frame(width: 105,alignment: .leading)
                        Spacer()
                        Text(content?.tx_type_name ?? "")
                            .foregroundStyle(Color.white)
                            .font(.title3)
                            .frame(width: 105,alignment: .leading)
                        Spacer()
                    }
                    .padding(.bottom,10)
                    HStack {
                        Spacer()
                            .frame(width: 20)
                        Text("TopUpAmount")
                            .font(.title3)
                            .foregroundStyle(Color.white)
                            .frame(width: 105,alignment: .leading)
                        Spacer()
                        Text("+\(formatAmount(Double(content?.amount ?? "") ?? 0.0))")
                            .foregroundStyle(Color.white)
                            .font(.title3)
                            .frame(width: 105,alignment: .leading)
                        Spacer()
                    }
                    .padding(.bottom,10)
                    HStack {
                        Spacer()
                            .frame(width: 20)
                        Text("Balance")
                            .font(.title3)
                            .foregroundStyle(Color.white)
                            .frame(width: 105,alignment: .leading)
                        Spacer()
                        Text(formatAmount(Double(content?.balance_after ?? "") ?? 0.0))
                            .foregroundStyle(Color.white)
                            .font(.title3)
                            .frame(width: 105,alignment: .leading)
                        Spacer()
                    }
                    .padding(.bottom,10)
                    HStack {
                        Spacer()
                            .frame(width: 20)
                        Text("Status")
                            .font(.title3)
                            .foregroundStyle(Color.white)
                            .frame(width: 105,alignment: .leading)
                        Spacer()
                        Text(content?.tx_state_name ?? "")
                            .foregroundStyle(content?.tx_state == 3 ? Color(red: 245/255, green: 84/255, blue: 84/255) : .white)
                            .font(.title3)
                            .frame(width: 105,alignment: .leading)
                        Spacer()
                    }
                    .padding(.bottom,10)
                }
            }
            .padding(EdgeInsets(top: 0, leading: 12, bottom: 5, trailing: 12))
            .onTapGesture {
                withAnimation {
                   
                   
                }
            }
        }
    }
    
    fileprivate func kioskView() -> some View {
        VStack {
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(grayColorHalfOpacity)
                    .frame(height: 320)
                VStack {
                    HStack (){
                        Spacer()
                            .frame(width: 20)
                        Text("TransactionType")
                            .font(.title3)
                            .foregroundStyle(Color.white)
                            .frame(width: 105,alignment: .leading)
                        Spacer()
                        Text(content?.tx_type_name ?? "")
                            .foregroundStyle(Color.white)
                            .font(.title3)
                            .frame(width: 105,alignment: .leading)
                        Spacer()
                    }
                    .padding(.bottom,10)
                    HStack {
                        Spacer()
                            .frame(width: 20)
                        Text("TopUpMachineName")
                            .font(.title3)
                            .foregroundStyle(Color.white)
                            .frame(width: 105,alignment: .leading)
                        Spacer()
                        Text(content?.deposit_name ?? "")
                            .foregroundStyle(Color.white)
                            .font(.title3)
                            .frame(width: 105,alignment: .leading)
                        Spacer()
                    }
                    .padding(.bottom,10)
                    HStack {
                        Spacer()
                            .frame(width: 20)
                        Text("PaymentMethod")
                            .font(.title3)
                            .foregroundStyle(Color.white)
                            .frame(width: 105,alignment: .leading)
                        Spacer()
                        Text(content?.payment_type_name ?? "")
                            .foregroundStyle(Color.white)
                            .font(.title3)
                            .frame(width: 105,alignment: .leading)
                        Spacer()
                    }
                    .padding(.bottom,10)
                    HStack {
                        Spacer()
                            .frame(width: 20)
                        Text("TopUpAmount")
                            .font(.title3)
                            .foregroundStyle(Color.white)
                            .frame(width: 105,alignment: .leading)
                        Spacer()
                        Text("+\(formatAmount(Double(content?.amount ?? "") ?? 0.0))")
                            .foregroundStyle(Color.white)
                            .font(.title3)
                            .frame(width: 105,alignment: .leading)
                        Spacer()
                    }
                    .padding(.bottom,10)
                    HStack {
                        Spacer()
                            .frame(width: 20)
                        Text("Balance")
                            .font(.title3)
                            .foregroundStyle(Color.white)
                            .frame(width: 105,alignment: .leading)
                        Spacer()
                        Text(formatAmount(Double(content?.balance_after ?? "") ?? 0.0))
                            .foregroundStyle(Color.white)
                            .font(.title3)
                            .frame(width: 105,alignment: .leading)
                        Spacer()
                    }
                    .padding(.bottom,10)
                    HStack {
                        Spacer()
                            .frame(width: 20)
                        Text("Status")
                            .font(.title3)
                            .foregroundStyle(Color.white)
                            .frame(width: 105,alignment: .leading)
                        Spacer()
                        Text(content?.tx_state_name ?? "")
                            .foregroundStyle(content?.tx_state == 3 ? Color(red: 245/255, green: 84/255, blue: 84/255) : .white)
                            .font(.title3)
                            .frame(width: 105,alignment: .leading)
                        Spacer()
                    }
                    .padding(.bottom,10)
                }
            }
            .padding(EdgeInsets(top: 0, leading: 12, bottom: 5, trailing: 12))
            .onTapGesture {
                withAnimation {
                   
                   
                }
            }
        }
    }
    
    fileprivate func mobilePayView() -> some View {
        VStack {
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(grayColorHalfOpacity)
                    .frame(height: 320)
                VStack {
                    HStack (){
                        Spacer()
                            .frame(width: 20)
                        Text("TransactionType")
                            .font(.title3)
                            .foregroundStyle(Color.white)
                            .frame(width: 105,alignment: .leading)
                        Spacer()
                        Text(content?.tx_type_name ?? "")
                            .foregroundStyle(Color.white)
                            .font(.title3)
                            .frame(width: 105,alignment: .leading)
                        Spacer()
                    }
                    .padding(.bottom,10)
                    HStack {
                        Spacer()
                            .frame(width: 20)
                        Text("TopUpMachineName")
                            .font(.title3)
                            .foregroundStyle(Color.white)
                            .frame(width: 105,alignment: .leading)
                        Spacer()
                        Text(content?.deposit_name ?? "")
                            .foregroundStyle(Color.white)
                            .font(.title3)
                            .frame(width: 105,alignment: .leading)
                        Spacer()
                    }
                    .padding(.bottom,10)
                    HStack {
                        Spacer()
                            .frame(width: 20)
                        Text("BalanceBeforeTopUp")
                            .font(.title3)
                            .foregroundStyle(Color.white)
                            .frame(width: 105,alignment: .leading)
                        Spacer()
                        Text(formatAmount(Double(content?.balance_before ?? "") ?? 0.0))
                            .foregroundStyle(Color.white)
                            .font(.title3)
                            .frame(width: 105,alignment: .leading)
                        Spacer()
                    }
                    .padding(.bottom,10)
                    HStack {
                        Spacer()
                            .frame(width: 20)
                        Text("TopUpAmount")
                            .font(.title3)
                            .foregroundStyle(Color.white)
                            .frame(width: 105,alignment: .leading)
                        Spacer()
                        Text("+\(formatAmount(Double(content?.amount ?? "") ?? 0.0))")
                            .foregroundStyle(Color.white)
                            .font(.title3)
                            .frame(width: 105,alignment: .leading)
                        Spacer()
                    }
                    .padding(.bottom,10)
                    HStack {
                        Spacer()
                            .frame(width: 20)
                        Text("Balance")
                            .font(.title3)
                            .foregroundStyle(Color.white)
                            .frame(width: 105,alignment: .leading)
                        Spacer()
                        Text(formatAmount(Double(content?.balance_after ?? "") ?? 0.0))
                            .foregroundStyle(Color.white)
                            .font(.title3)
                            .frame(width: 105,alignment: .leading)
                        Spacer()
                    }
                    .padding(.bottom,10)
                    HStack {
                        Spacer()
                            .frame(width: 20)
                        Text("Status")
                            .font(.title3)
                            .foregroundStyle(Color.white)
                            .frame(width: 105,alignment: .leading)
                        Spacer()
                        Text(content?.tx_state_name ?? "")
                            .foregroundStyle(content?.tx_state == 3 ? Color(red: 245/255, green: 84/255, blue: 84/255) : .white)
                            .font(.title3)
                            .frame(width: 105,alignment: .leading)
                        Spacer()
                    }
                    .padding(.bottom,10)
                }
            }
            .padding(EdgeInsets(top: 0, leading: 12, bottom: 5, trailing: 12))
            .onTapGesture {
                withAnimation {
                   
                   
                }
            }
        }
    }
    
    
    //MARK: -
    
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
    
    
    fileprivate func formatAmount(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        formatter.maximumFractionDigits = 0
        formatter.minimumFractionDigits = 0
        return formatter.string(from: NSNumber(value: value)) ?? "\(value)"
    }
}

#Preview {
    TopUpHistoryDetailView()
}
