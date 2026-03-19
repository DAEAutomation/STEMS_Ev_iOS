//
//  ReservationInfoView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/1/19.
//

import SwiftUI

struct ReservationInfoView: View {
    @State var spaceDetail:Spaces?
    @State private var isChargeNowBottomSheet = false
    @State private var isSelectChargeEndTimeBottomSheet = false
    @Binding var path: [reservationPage]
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
                
                combinationAllStateViewSwitch(status: ReservationStatus(rawValue: spaceDetail?.status_name ?? "available") ?? .available, detail: spaceDetail)
                
                Spacer()
            }
            
            BottomSheet(isShowing: $isChargeNowBottomSheet, content: AnyView(ConnectorPluggedInBottomSheet(oneBtnAction: {
                isChargeNowBottomSheet = false
                isSelectChargeEndTimeBottomSheet = true
            })), onDismiss: {
                isChargeNowBottomSheet = false
            })
            
            BottomSheet(isShowing: $isSelectChargeEndTimeBottomSheet, content: AnyView(TimeBottomSheet(bottomTitle: "請選擇充電結束時間", contenTilte: "", oneBtnText: "開始充電", oneBtnAction: {
                isSelectChargeEndTimeBottomSheet = false
            })), onDismiss: {
                isSelectChargeEndTimeBottomSheet = false
            })
        }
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
                            isChargeNowBottomSheet = true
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
                            isChargeNowBottomSheet = true
                            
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
}

#Preview {
    ReservationInfoView(path: .constant([]))
}
