//
//  TopUpRecordsView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/2/5.
//

import SwiftUI

struct TopUpRecordsView: View {
    
    @State private var goNextTopUpRecordsDetailPage = false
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
                    Text("TopUpRecord")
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
                
                HStack {
                    Spacer()
                        .frame(width: 20)
                    Text("B1-1111")
                        .foregroundStyle(.white)
                        .font(.title2)
                        .bold()
                    Image("CaretDown")
                    Spacer()
                }
                .onTapGesture {
                    
                }
                Spacer()
                    .frame(height: 30)
                
                ScrollView {
                    ForEach (0..<15, id: \.self) { index in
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
                        .onTapGesture {
                            goNextTopUpRecordsDetailPage = true
                        }
                        .padding(EdgeInsets(top: 0, leading: 20, bottom: 5, trailing: 20))
                    }
                }
                Spacer()
            }
            .navigationDestination(isPresented: $goNextTopUpRecordsDetailPage) {
                TopUpRecordsDetailView()
            }
            
        }
        .toolbar(.hidden, for: .navigationBar) // 隱藏 NavigationBar
    }
}

#Preview {
    TopUpRecordsView(dismissAction: {})
}
