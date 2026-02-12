//
//  TopUpRecordsDetailView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/2/5.
//

import SwiftUI

struct TopUpRecordsDetailView: View {
    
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
                    Text("B1-1111")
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
                    Text("2024-02-16 14:24:41")
                        .foregroundStyle(.white)
                        .font(.callout)
                    Spacer()
                }
                ZStack {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(grayColorHalfOpacity)
                        .frame(height: 320)
                    VStack {
                        HStack {
                            Spacer()
                                .frame(width: 20)
                            Text("FFFFFF")
                                .font(.callout)
                                .foregroundStyle(Color.white)
                            Spacer()
                            Text("XXXX")
                                .foregroundStyle(Color.white)
                                .font(.title3)
                            Spacer()
                        }
                        .padding(.bottom,10)
                        HStack {
                            Spacer()
                                .frame(width: 20)
                            Text("FFFFFF")
                                .font(.callout)
                                .foregroundStyle(Color.white)
                            Spacer()
                            Text("XXXX")
                                .foregroundStyle(Color.white)
                                .font(.title3)
                            Spacer()
                        }
                        .padding(.bottom,10)
                        HStack {
                            Spacer()
                                .frame(width: 20)
                            Text("FFFFFF")
                                .font(.callout)
                                .foregroundStyle(Color.white)
                            Spacer()
                            Text("XXXX")
                                .foregroundStyle(Color.white)
                                .font(.title3)
                            Spacer()
                        }
                        .padding(.bottom,10)
                        HStack {
                            Spacer()
                                .frame(width: 20)
                            Text("FFFFFF")
                                .font(.callout)
                                .foregroundStyle(Color.white)
                            Spacer()
                            Text("XXXX")
                                .foregroundStyle(Color.white)
                                .font(.title3)
                            Spacer()
                        }
                        .padding(.bottom,10)
                        HStack {
                            Spacer()
                                .frame(width: 20)
                            Text("FFFFFF")
                                .font(.callout)
                                .foregroundStyle(Color.white)
                            Spacer()
                            Text("XXXX")
                                .foregroundStyle(Color.white)
                                .font(.title3)
                            Spacer()
                        }
                        .padding(.bottom,10)
                        HStack {
                            Spacer()
                                .frame(width: 20)
                            Text("FFFFFF")
                                .font(.callout)
                                .foregroundStyle(Color.white)
                            Spacer()
                            Text("XXXX")
                                .foregroundStyle(Color.white)
                                .font(.title3)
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
        
                Spacer()
            }
        }
        .toolbar(.hidden, for: .navigationBar) // 隱藏 NavigationBar
    }
}

#Preview {
    TopUpRecordsDetailView()
}
