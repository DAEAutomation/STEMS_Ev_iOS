//
//  HomeInfoView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/7/24.
//

import SwiftUI

struct HomeInfoView: View {
    @StateObject private var hModel = HomeInfoViewModel()
    @State private var goNextBindingPage = false
    @State private var goNextCreditPage = false
    @State var isShowingBottomSheet = false

    let showTabBar: (Bool) -> Void
    // 設定兩欄的 GridItem 配置
    let columns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible())
    ]
    
    
    var body: some View {
        NavigationStack {
            ZStack (alignment: .top){
                Color.black.ignoresSafeArea()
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
                        Text("Hi 台科電")
                            .font(.largeTitle)
                            .foregroundStyle(.white)
                            .bold()
                        Spacer()
                        Button(action: {
                            withAnimation {
                                goNextBindingPage = true
                                showTabBar(false)
                                hModel.getInfo()
                            }
                        }) {
                            Image("AddProject")
                        }
                    }
                    .padding(.top, 52)
                    .padding(.horizontal)
                    Spacer()
                        .frame(height: 40)
                    
                    
                    ScrollView {
                        VStack {
                            Spacer()
                                .frame(height: 30)
                            HStack {
                                Spacer()
                                    .frame(width: 20)
                                Text("B1-111")
                                    .foregroundStyle(.white)
                                Spacer()
                            }
                            Spacer()
                                .frame(height: 30)
                            
                            Group {
                                
                                //充電中
                                // <-----充電狀態----->
                                HStack (alignment: .lastTextBaseline){
                                    Spacer()
                                        .frame(width: 10)
                                    Text("充電中")
                                        .foregroundStyle(.white)
                                        .font(.system(size: 50, weight: .medium))
                                        .bold()
                                    Spacer()
                                }
                                Spacer()
                                    .frame(height: 20)
                                
                                // <-----金額及儲值----->
                                HStack {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 30)
                                            .fill(grayColorHalfOpacity)
                                            .frame(height: 60)
                                        HStack {
                                            Spacer()
                                                .frame(width: 25)
                                            Image("MainPiggyBank")
                                                .foregroundStyle(Color.white)
                                            Spacer()
                                                .frame(width: 15)
                                            Text("$9000")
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
                                                    .frame(maxWidth: .infinity, maxHeight: .infinity)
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
                                        .frame(width: 150)
                                }
                                Spacer()
                                    .frame(height: 50)
                                
                                
                                // <-----用電資訊----->
                                HStack {
                                    Spacer()
                                        .frame(width: 20)
                                    Text("當前費率")
                                        .foregroundStyle(.white)
                                    Text("$4.2")
                                        .foregroundStyle(.white)
                                    Text("元/度")
                                        .foregroundStyle(.white)
                                    Spacer()
                                }
                                chargingPowerInfoView()
                                Spacer()
                                    .frame(height: 50)
                                // <-----歷史用電資訊----->
                                HStack {
                                    Spacer()
                                        .frame(width: 20)
                                    Text("歷史用電")
                                        .foregroundStyle(.white)
                                    Spacer()
                                }
                                historyPowerInfoView()
                            }
                            
                            Group {
                                //異常中
                                // <-----充電狀態----->
                                HStack (alignment: .lastTextBaseline){
                                    Spacer()
                                        .frame(width: 10)
                                    Text("異常中")
                                        .foregroundStyle(Color(red: 249/255, green: 122/255, blue: 122/255))
                                        .font(.system(size: 50, weight: .medium))
                                        .bold()
                                    Spacer()
                                }
                                Spacer()
                                    .frame(height: 20)
                                
                                // <-----金額及儲值----->
                                HStack {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 30)
                                            .fill(grayColorHalfOpacity)
                                            .frame(height: 60)
                                        HStack {
                                            Spacer()
                                                .frame(width: 25)
                                            Image("MainPiggyBank")
                                                .foregroundStyle(Color.white)
                                            Text("$5000")
                                                .foregroundStyle(.white)
                                                .font(.title3)
                                            Spacer()
                                                .frame(width: 30)
                                            Button(action: {
                                                
                                            }, label: {
                                                Text("Credit")
                                                    .frame(maxWidth: .infinity)
                                                    .foregroundStyle(Color.white)
                                                    .background(
                                                        Color(red: 123/255, green: 88/255, blue: 219/255),
                                                        in: RoundedRectangle(
                                                            cornerRadius: 16,
                                                            style: .continuous
                                                        )
                                                    )
                                            })
                                            Spacer()
                                                .frame(width: 30)
                                        }
                                    }
                                    Spacer()
                                        .frame(width: 150)
                                }
                                Spacer()
                                    .frame(height: 50)
                                // <-----用電資訊----->
                                HStack {
                                    Spacer()
                                        .frame(width: 20)
                                    Text("當前費率")
                                        .foregroundStyle(.white)
                                    Text("$4.2")
                                        .foregroundStyle(.white)
                                    Text("元/度")
                                        .foregroundStyle(.white)
                                    Spacer()
                                }
                                
                                errorPowerInfoView()
                                Spacer()
                                    .frame(height: 50)
                                // <-----歷史用電資訊----->
                                HStack {
                                    Spacer()
                                        .frame(width: 20)
                                    Text("歷史用電")
                                        .foregroundStyle(.white)
                                    Spacer()
                                }
                                historyPowerInfoView()
                            }
                            
                            Group {
                                //待機中
                                
                                // <-----充電狀態----->
                                HStack (alignment: .lastTextBaseline){
                                    Spacer()
                                        .frame(width: 10)
                                    Text("待機中")
                                        .foregroundStyle(.white)
                                        .font(.system(size: 50, weight: .medium))
                                        .bold()
                                    Spacer()
                                }
                                Spacer()
                                    .frame(height: 20)
                                
                                // <-----金額及儲值----->
                                HStack {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 30)
                                            .fill(grayColorHalfOpacity)
                                            .frame(height: 60)
                                        HStack {
                                            Spacer()
                                                .frame(width: 25)
                                            Image("MainPiggyBank")
                                                .foregroundStyle(Color.white)
                                            Text("$5000")
                                                .foregroundStyle(.white)
                                                .font(.title3)
                                            Spacer()
                                                .frame(width: 30)
                                            Button(action: {
                                                
                                            }, label: {
                                                Text("Credit")
                                                    .frame(maxWidth: .infinity)
                                                    .foregroundStyle(Color.white)
                                                    .background(
                                                        Color(red: 123/255, green: 88/255, blue: 219/255),
                                                        in: RoundedRectangle(
                                                            cornerRadius: 16,
                                                            style: .continuous
                                                        )
                                                    )
                                            })
                                            Spacer()
                                                .frame(width: 30)
                                        }
                                    }
                                    Spacer()
                                        .frame(width: 150)
                                }
                                Spacer()
                                    .frame(height: 50)
                                // <-----用電資訊----->
                                HStack {
                                    Spacer()
                                        .frame(width: 20)
                                    Text("當前費率")
                                        .foregroundStyle(.white)
                                    Text("$4.2")
                                        .foregroundStyle(.white)
                                    Text("元/度")
                                        .foregroundStyle(.white)
                                    Spacer()
                                }
                                
                                standbyPowerInfoView()
                                Spacer()
                                    .frame(height: 50)
                                // <-----歷史用電資訊----->
                                HStack {
                                    Spacer()
                                        .frame(width: 20)
                                    Text("歷史用電")
                                        .foregroundStyle(.white)
                                    Spacer()
                                }
                                historyPowerInfoView()
                                
                            }
                            
                            Group {
                                //維護中
                                // <-----充電狀態----->
                                HStack (alignment: .lastTextBaseline){
                                    Spacer()
                                        .frame(width: 10)
                                    Text("維護中")
                                        .foregroundStyle(Color(red: 249/255, green: 122/255, blue: 122/255))
                                        .font(.system(size: 50, weight: .medium))
                                        .bold()
                                    Spacer()
                                }
                                Spacer()
                                    .frame(height: 20)
                                
                                // <-----金額及儲值----->
                                HStack {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 30)
                                            .fill(grayColorHalfOpacity)
                                            .frame(height: 60)
                                        HStack {
                                            Spacer()
                                                .frame(width: 25)
                                            Image("MainPiggyBank")
                                                .foregroundStyle(Color.white)
                                            Text("$5000")
                                                .foregroundStyle(.white)
                                                .font(.title3)
                                            Spacer()
                                                .frame(width: 30)
                                            Button(action: {
                                                
                                            }, label: {
                                                Text("Credit")
                                                    .frame(maxWidth: .infinity)
                                                    .foregroundStyle(Color.white)
                                                    .background(
                                                        Color(red: 123/255, green: 88/255, blue: 219/255),
                                                        in: RoundedRectangle(
                                                            cornerRadius: 16,
                                                            style: .continuous
                                                        )
                                                    )
                                            })
                                            Spacer()
                                                .frame(width: 30)
                                        }
                                    }
                                    Spacer()
                                        .frame(width: 150)
                                }
                                Spacer()
                                    .frame(height: 50)
                                
                                VStack {
                                    Spacer()
                                        .frame(height: 80)
                                    HStack {
                                        Text("設備維護中")
                                            .foregroundStyle(Color.white)
                                    }
                                    HStack {
                                        Text("請耐心等待")
                                            .foregroundStyle(Color.white)
                                    }
                                }
                                
                            }
                            
                            Group {
                                //關機
                                // <-----充電狀態----->
                                HStack (alignment: .lastTextBaseline){
                                    Spacer()
                                        .frame(width: 10)
                                    Text("關機")
                                        .foregroundStyle(.white)
                                        .font(.system(size: 50, weight: .medium))
                                        .bold()
                                    Spacer()
                                }
                                Spacer()
                                    .frame(height: 20)
                                
                                // <-----金額及儲值----->
                                HStack {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 30)
                                            .fill(grayColorHalfOpacity)
                                            .frame(height: 60)
                                        HStack {
                                            Spacer()
                                                .frame(width: 25)
                                            Image("MainPiggyBank")
                                                .foregroundStyle(Color.white)
                                            Text("$5000")
                                                .foregroundStyle(.white)
                                                .font(.title3)
                                            Spacer()
                                        }
                                    }
                                    Spacer()
                                        .frame(width: 150)
                                }
                                Spacer()
                                    .frame(height: 50)
                                VStack {
                                    Spacer()
                                        .frame(height: 100)
                                    Button(action: {
                                        
                                    }, label: {
                                        Image("PowerOn")
                                    })
                                }
                            }
                            Group {
                                //未綁定裝置
                                Spacer()
                                    .frame(height: 50)
                                VStack {
                                    Spacer()
                                        .frame(height: 100)
                                    Button(action: {
                                        
                                    }, label: {
                                        Image("ip")
                                    })
                                }
                            }
                            
                        }
                    }
                    .padding(.bottom)
                }
                .navigationDestination(isPresented: $goNextCreditPage) {
                    CreditInfoView(dismissAction: {
                        showTabBar(true) //顯示TabBar
                    })
                }
                .navigationDestination(isPresented: $goNextBindingPage) {
                    BindingView(dismissAction: {
                        showTabBar(true) //顯示TabBar
                    })
                }
            }
        }
    }
    
    //MARK: - Subviews
    
    //充電中 用電資訊View
    fileprivate func chargingPowerInfoView () -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 30)
                .fill(grayColorHalfOpacity)
                .frame(height: 300)
            
            LazyVGrid(columns: columns, spacing: 20) {
                ZStack {
                    VStack (alignment: .leading){
                        HStack {
                            Spacer()
                                .frame(width: 25)
                            Text("RealTimePower")
                                .foregroundColor(.white)
                                .bold()
                        }
                        Spacer()
                            .frame(height: 30)
                        HStack (alignment: .lastTextBaseline){
                            Spacer()
                                .frame(width: 25)
                            Text("7.5")
                                .foregroundStyle(.white)
                                .font(.largeTitle)
                            Spacer()
                                .frame(width: 25)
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
                            Text("01:20:30")
                                .foregroundStyle(.white)
                                .font(.largeTitle)
                           
                            Spacer()
                        }
                    }
                    
                }
                ZStack {
                    VStack (alignment: .leading){
                        HStack {
                            Spacer()
                                .frame(width: 25)
                            Text("ThisElectricity")
                                .foregroundColor(.white)
                                .bold()
                        }
                        Spacer()
                            .frame(height: 30)
                        HStack (alignment: .lastTextBaseline){
                            Spacer()
                                .frame(width: 25)
                            Text("180")
                                .foregroundStyle(.white)
                                .font(.largeTitle)
                            Spacer()
                                .frame(width: 25)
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
                            Text("180")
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
    
    
    fileprivate func errorPowerInfoView () -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 30)
                .fill(grayColorHalfOpacity)
                .frame(height: 150)
            
            HStack {
                Spacer()
                    .frame(width: 30)
                VStack (alignment: .leading){
                    Text("本次用電")
                        .foregroundStyle(.white)
                    Spacer()
                        .frame(height: 20)
                    HStack (alignment: .lastTextBaseline){
                        Text("44.1")
                            .foregroundStyle(.white)
                            .font(.largeTitle)
                        Text("度")
                            .foregroundStyle(.white)
                            .font(.callout)
                    }
                }
                Spacer()
                    .frame(width: 100)
                VStack (alignment: .leading){
                    Text("本次預估金額")
                        .foregroundStyle(.white)
                    Spacer()
                        .frame(height: 20)
                    HStack (alignment: .lastTextBaseline){
                        Text("180")
                            .foregroundStyle(.white)
                            .font(.largeTitle)
                        Text("元")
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
                        Text("44.1")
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
                        Text("180")
                            .foregroundStyle(.white)
                            .font(.largeTitle)
                        Text("元")
                            .foregroundStyle(.white)
                            .font(.callout)
                    }
                }
                Spacer()
                    .frame(width: 30)
            }
        }.padding(EdgeInsets(top: 0, leading: 15, bottom: 0, trailing: 15))
    }
    
    fileprivate func historyPowerInfoView() -> some View {
        
        LazyVGrid(columns: columns, spacing: 20) {
            ZStack {
                RoundedRectangle(cornerRadius: 30)
                    .fill(Color(red: 44/255, green: 44/255, blue: 44/255).opacity(0.5))
                    .frame(height: 128)
                VStack (alignment: .leading){
                    HStack {
                        Spacer()
                            .frame(width: 25)
                        Text("YesterdayElectricity")
                            .foregroundColor(.white)
                            .bold()
                    }
                    Spacer()
                        .frame(height: 30)
                    HStack (alignment: .lastTextBaseline){
                        Spacer()
                            .frame(width: 25)
                        Text("180")
                            .foregroundStyle(.white)
                            .font(.largeTitle)
                        Spacer()
                            .frame(width: 25)
                        Text("ElectricityUnit")
                            .foregroundStyle(.white)
                            .font(.callout)
                        Spacer()
                    }
                }
                
            }
            ZStack {
                RoundedRectangle(cornerRadius: 30)
                    .fill(Color(red: 44/255, green: 44/255, blue: 44/255).opacity(0.5))
                    .frame(height: 128)
                VStack (alignment: .leading){
                    HStack {
                        Spacer()
                            .frame(width: 25)
                        Text("ThisMonthCumulativeElectricity")
                            .foregroundColor(.white)
                            .bold()
                    }
                    Spacer()
                        .frame(height: 30)
                    HStack (alignment: .lastTextBaseline){
                        Spacer()
                            .frame(width: 25)
                        Text("180")
                            .foregroundStyle(.white)
                            .font(.largeTitle)
                        Spacer()
                            .frame(width: 25)
                        Text("ElectricityUnit")
                            .foregroundStyle(.white)
                            .font(.callout)
                        Spacer()
                    }
                }
                
            }
            ZStack {
                RoundedRectangle(cornerRadius: 30)
                    .fill(Color(red: 44/255, green: 44/255, blue: 44/255).opacity(0.5))
                    .frame(height: 128)
                VStack (alignment: .leading){
                    HStack {
                        Spacer()
                            .frame(width: 25)
                        Text("YesterdayAmount")
                            .foregroundColor(.white)
                            .bold()
                    }
                    Spacer()
                        .frame(height: 30)
                    HStack (alignment: .lastTextBaseline){
                        Spacer()
                            .frame(width: 25)
                        Text("180")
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
            ZStack {
                RoundedRectangle(cornerRadius: 30)
                    .fill(Color(red: 44/255, green: 44/255, blue: 44/255).opacity(0.5))
                    .frame(height: 128)
                VStack (alignment: .leading){
                    HStack {
                        Spacer()
                            .frame(width: 25)
                        Text("ThisMonthCumulativeAmount")
                            .foregroundColor(.white)
                            .bold()
                    }
                    Spacer()
                        .frame(height: 30)
                    HStack (alignment: .lastTextBaseline){
                        Spacer()
                            .frame(width: 25)
                        Text("180")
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
        .padding()
    }
    
}

#Preview {
    HomeInfoView { value in
        
    }
}
