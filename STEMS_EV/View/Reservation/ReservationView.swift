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
    case time
    case confirm
}

struct ReservationView: View {
    
    @State private var goReservationPage = false
    @State private var goNextReservationDetailPage = false
    @State private var goNextReservationRecordsDetailPage = false
    @State private var showAlertView: Bool = false
    @State private var showAlertViewMsg: String = ""
    @State private var path: [reservationPage] = []
    let showTabBar: (Bool) -> Void
    @State private var currentIndex = 0
    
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
                            Text("請選擇車位(3)")
                                .font(.body)
                                .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255).opacity(1))
                            Spacer()
                        }
                        .padding(.leading,20)
                        .padding(.top,30)
                        .padding(.bottom,15)
                        LazyVStack {
                            ForEach(0..<3, id: \.self) { index in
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
                                            Text("FFFFFF")
                                                .font(.callout)
                                                .foregroundStyle(Color.white)
                                            Spacer()
                                                .frame(height: 10)
                                            Text("XXXX")
                                                .foregroundStyle(Color.white)
                                                .font(.title3)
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
                                    path.append(.info)
                                    showTabBar(false)
                                }
                            }
                            
                        }
                        
                        Text("AAAA")
                            .font(.body)
                            .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255).opacity(1))
                            .underline()
                            .padding(.top,20)
                            .padding(.bottom,30)
                        
                        //<-----我的預約----->
                        let itemWidth: CGFloat = 280
                        let spacing: CGFloat = 20
                        let sidePadding: CGFloat = 20
                        let totalItems =  3
                        HStack {
                            Text("我的預約(3)")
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
                                    ForEach(0..<totalItems, id: \.self) { index in
                                        VStack {
                                            Spacer()
                                                .frame(height:30)
                                                
                                            HStack {
                                                Text("2025/12/13 (二) 10:30")
                                                    .foregroundStyle(.white)
                                                    .padding(.leading,20)
                                                Spacer()
                                            }
                                            HStack {
                                                Image("ChargingStation 1")
                                                    .foregroundStyle(Color.white)
                                                    .padding(.leading,20)
                                                Text("XXXXXX")
                                                    .foregroundStyle(.white)
                                                Spacer()
                                            }
                                            HStack {
                                                Image("Alarm")
                                                    .foregroundStyle(Color.white)
                                                    .padding(.leading,20)
                                                Text("XXXXXX")
                                                    .foregroundStyle(.white)
                                                Spacer()
                                            }.padding(.bottom,10)
                                            
                                            HStack {
                                                Text("詳情")
                                                    .foregroundStyle(.white)
                                                    .padding(.leading,20)
                                                    .underline()
                                                Image("CaretRight_s")
                                                Spacer()
                                                Text("1")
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
                                            showTabBar(false)
                                        }
                                    }
                                }
                                .padding(.leading, currentIndex == 0 ? sidePadding :
                                            currentIndex == totalItems - 1 ? geometry.size.width - itemWidth - sidePadding :
                                            sidePadding)
                                .padding(.trailing, currentIndex == totalItems - 1 ? sidePadding : 60)
                            }
                            .content.offset(x: -CGFloat(currentIndex) * (itemWidth + spacing))
                            .animation(.spring(response: 0.4, dampingFraction: 0.75), value: currentIndex)
                            .gesture(
                                DragGesture()
                                    .onEnded { value in
                                        let offset = value.translation.width
                                        let newIndex = offset > 50 ? max(currentIndex - 1, 0) :
                                        offset < -50 ? min(currentIndex + 1, totalItems - 1) :
                                        currentIndex
                                        currentIndex = newIndex
                                    }
                            )//處理手勢滑動邏輯
                        }
                        .frame(height: 150)
                        Spacer()
                            .frame(height: 30)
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
                        
                        ForEach (0..<5, id: \.self) { index in
                            HStack {
                                Spacer()
                                    .frame(width: 20)
                                Text("2024-02-16 14:24:41")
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
                                    Image("CheckCircle")
                                    Spacer()
                                        .frame(width : 10)
                                    Text("自動儲值機")
                                        .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255))
                                        .font(.title3)
                                    Spacer()
                                        
                                    Text("$1000")
                                        .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255))
                                        .font(.title3)
                                    
                                    Spacer()
                                        .frame(width : 20)
                                    Image("CaretRight")
                                    Spacer()
                                        .frame(width : 20)
                                }
                            }
                            .padding(EdgeInsets(top: 0, leading: 20, bottom: 5, trailing: 20))
                            .onTapGesture {
                                goNextReservationRecordsDetailPage = true
                                showTabBar(false)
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
                    Task {
                        
                    }
                }
                .navigationDestination(isPresented: $goReservationPage) {
                    
                }
                .navigationDestination(isPresented: $goNextReservationDetailPage) {
                    ReservationDetailView(dismissAction: {
                        showTabBar(true) //顯示TabBar
                    })
                }
                .navigationDestination(for: reservationPage.self) { page in
                    switch page {
                    case .info:
                        ReservationInfoView(path: $path)
                    case .date:
                        ReservationSelectDateView(path: $path)
                    case .time:
                        ReservationSelectTimeView(path: $path)
                    case .confirm:
                        ConfirmReservation(path: $path)
                    }
                }
                .navigationDestination(isPresented: $goNextReservationRecordsDetailPage) {
                    ReservationRecordsDetailView(dismissAction: {
                        showTabBar(true) //顯示TabBar
                    })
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
}

#Preview {
    ReservationView{ value in
        
    }
}
