//
//  MobilePaymentView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/1/8.
//

import SwiftUI

struct MobilePaymentView: View {
    
    @StateObject private var dModel = DeviceViewModel()
    @Environment(\.dismiss) private var dismiss
    @State private var isShowingPayBottomSheet = false
    @State var chargerName: String = ""
    @State var amountArray:[MobilePaymentAmount] = [MobilePaymentAmount(amount: 100,select: false),MobilePaymentAmount(amount: 200,select: false),MobilePaymentAmount(amount: 300,select: false),MobilePaymentAmount(amount: 400,select: false),MobilePaymentAmount(amount: 500,select: false),MobilePaymentAmount(amount: 600,select: false)]
    
    // 設定兩欄的 GridItem 配置
    let columns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible())
    ]
    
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
                    Text("行動支付儲值")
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
                
                ScrollView {
                    HStack {
                        Spacer()
                            .frame(width: 20)
                        Text(chargerName)
                            .foregroundStyle(.white)
                            .font(.title3)
                            .bold()
                        Spacer()
                    }
                    .padding(.top,20)
                    
                    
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
                                Text("$\(processAmount(valueString: dModel.creditValue))")
                                    .foregroundStyle(.white)
                                    .font(.title3)
                               
                                Spacer()
                                
                            }
                        }
                        Spacer()
                            .frame(width: 190)
                    }
                    .padding(.bottom,20)

                    HStack {
                        Spacer()
                            .frame(width: 10)
                        Text("支付方式")
                            .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                        Spacer()
                    }.padding(.bottom,20)
                    
                    ZStack {
                        RoundedRectangle(cornerRadius: 9)
                            .fill(grayColorHalfOpacity)
                            .frame(height: 50)
                        HStack {
                            Spacer()
                                .frame(width: 30)
                            VStack (alignment: .leading){
                                Spacer()
                                    .frame(height: 1)
                                HStack {
                                    Image("EasyWallet")
                                    Spacer()
                                }
                                
                                Spacer()
                                    .frame(height: 1)
                            }
                            Spacer()
                            Image("CaretDown")
                            Spacer()
                                .frame(width : 20)
                        }
                        
                    }
                    .padding(EdgeInsets(top: 0, leading: 12, bottom: 5, trailing: 12))
                    .onTapGesture {
                        isShowingPayBottomSheet = true
                    }
                    .padding(.bottom,20)
                    
                    HStack {
                        Spacer()
                            .frame(width: 10)
                        Text("儲值金額")
                            .foregroundStyle(Color(red: 170/255, green: 170/255, blue: 170/255))
                        Spacer()
                    }
                    
                    
                    LazyVGrid(columns: columns, spacing: 20) {
                        ForEach(0..<amountArray.count, id: \.self) { index in
                            
                            ZStack {
                                RoundedRectangle(cornerRadius: 30)
                                    .fill(amountArray[index].select ?? false ? AnyShapeStyle(LinearGradient(
                                        gradient: Gradient(colors: [Color(red: 123/255, green: 88/255, blue: 219/255), Color(red: 123/255, green: 53/255, blue: 127/255)]),
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )) : AnyShapeStyle(Color(red: 48/255, green: 50/255, blue: 54/255)))
                                    
                                    .frame(height: 35)
                                HStack {
                                    Text("$\(String(amountArray[index].amount ?? 0))")
                                        .foregroundColor(.white)
                                        .bold()
                                }
                                
                            }
                            .onTapGesture {
                                print(index)
                                for i in 0..<amountArray.count {
                                    if index == i {
                                        amountArray[i].select = true
                                    }else{
                                        amountArray[i].select = false
                                    }
                                }
                            }
                        }
                    }
                    .padding(.leading,30)
                    .padding(.top,0)
                    .padding(.trailing,30)
                    .padding(.bottom,40)
                    
                    
                    HStack {
                        ZStack {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(red: 44/255, green: 44/255, blue: 44/255).opacity(0.5))
                                .frame(height: 160)
                            
                            VStack {
                                HStack {
                                    Text("目前餘額")
                                        .foregroundStyle(.white)
                                        .font(.callout)
                                    Spacer()
                                }
                                .padding(.leading,25)
                                .padding(.bottom,5)
                                
                                HStack {
                                    Text("$\(processAmount(valueString: dModel.creditValue))")
                                        .foregroundStyle(.white)
                                        .font(.body)
                                    Spacer()
                                }
                                .padding(.leading,25)
                                
                                Rectangle()
                                    .frame(height: 2)
                                    .foregroundColor(Color(red: 65/255, green: 65/255, blue: 65/255))
                                    
                                HStack {
                                    Text("儲值後餘額")
                                        .foregroundStyle(.white)
                                        .font(.callout)
                                    Text("(隨著持續用電而有所差異)")
                                        .foregroundStyle(.white)
                                        .font(.footnote)
                                    Spacer()
                                }
                                .padding(.top,5)
                                .padding(.leading,25)
                                .padding(.bottom,5)
                                
                                HStack {
                                    Text("$\(computeCreditAfterAmount(currentAmount: dModel.creditValue))")
                                        .foregroundStyle(.white)
                                        .font(.body)
                                    Spacer()
                                }
                                .padding(.leading,25)
                            }
                        }
                    }
                    .padding(.leading,15)
                    .padding(.trailing,15)
                    
                    
                    Button(action: {
                        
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
                            .padding(.leading,30)
                            .padding(.trailing,30)
                    })
                    .padding(.top,25)
                    
                }
                
                
//                Spacer()
            }
            .onAppear {
                
            }
            BottomSheet(isShowing: $isShowingPayBottomSheet, content: AnyView(ImageListBottomSheet(listDataArray: ["EasyWallet","LINEPay"])), onDismiss: {
                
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
    
    fileprivate func computeCreditAfterAmount(currentAmount:String) -> String {
        var amount:Double = Double(currentAmount) ?? 0
        for i in 0..<amountArray.count {
            if amountArray[i].select == true {
                amount = amount + Double(amountArray[i].amount ?? 0)
            }
        }
        return processAmount(valueString: String(amount))
    }
}

#Preview {
    MobilePaymentView()
}
