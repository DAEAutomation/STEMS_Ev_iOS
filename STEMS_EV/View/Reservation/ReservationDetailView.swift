//
//  ReservationDetailView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/1/19.
//

import SwiftUI

struct ReservationDetailView: View {
    
    @Environment(\.dismiss) private var dismiss
    var dismissAction: () -> Void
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
                    Text("ReserveDetail")
                        .foregroundStyle(.white)
                        .font(.title3)
                        .bold()
                    HStack {
                        Button(action: {
                            dismiss()
                            dismissAction()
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
                
                Button(action: {
                    
                }, label: {
                    Text("ReserveCancel")
                        .frame(maxWidth: .infinity)
                        .frame(height: 40)
                        .foregroundStyle(Color.white)
                    
                        .background(
                            Gradient(colors: [Color(red: 238/255, green: 103/255, blue: 103/255), Color(red: 228/255, green: 83/255, blue: 83/255)]),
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
        }
        .toolbar(.hidden, for: .navigationBar) // 隱藏 NavigationBar
    }
}

#Preview {
    ReservationDetailView(dismissAction: {})
}
