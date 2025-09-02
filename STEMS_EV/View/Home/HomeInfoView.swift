//
//  HomeInfoView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/7/24.
//

import SwiftUI

struct HomeInfoView: View {
    
    @State private var showNextBindingPage = false
    @State private var showNextCreditPage = false
    @State var isShowingBottomSheet = false

    let showTabBar: (Bool) -> Void
    // 設定兩欄的 GridItem 配置
    let columns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible())
    ]
    
    
    var body: some View {
        ZStack (alignment: .top){
            Color.black.ignoresSafeArea()
            VStack (alignment: .leading, spacing: 0){
                HStack {
                    Text("Hi 台科電")
                        .font(.largeTitle)
                        .foregroundStyle(.white)
                        .bold()
                    Spacer()
                    Button(action: {
                        withAnimation {
                            showNextBindingPage = true
                            showTabBar(false)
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
                                        Text("$5000")
                                            .foregroundStyle(.white)
                                            .font(.title3)
                                        Spacer()
                                            .frame(width: 30)
                                        Button(action: {
                                            withAnimation {
                                                showNextCreditPage = true
                                                
                                                showTabBar(false)
                                            }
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
                        
                    }
                }
                .padding(.bottom)
            }
            
            if showNextBindingPage {
                BindingView(showSelfPage: $showNextBindingPage, dismissAction: {
                    showTabBar(true)
                })
                    .transition(.move(edge: .trailing))
                    .zIndex(1) // 確保在上層
            }
            if showNextCreditPage {
                CreditInfoView(showSelfPage: $showNextCreditPage, dismissAction: {
                    showTabBar(true)
                })
                    .transition(.move(edge: .trailing))
                    .zIndex(1) // 確保在上層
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
            VStack {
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
                Spacer()
                    .frame(height: 45)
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
                        Text("昨日用電")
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
                        Text("度")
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
                        Text("昨日用電")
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
                        Text("度")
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
                        Text("昨日用電")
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
                        Text("度")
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
                        Text("昨日用電")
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
                        Text("度")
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
