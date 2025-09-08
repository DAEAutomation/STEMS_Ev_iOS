//
//  MessageView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/7/24.
//

import SwiftUI

struct MessageView: View {
    
    @State private var goNextDetailPage = false
    @State var isShowingBottomSheet = false
    
    let showTabBar: (Bool) -> Void
    
    var body: some View {
        NavigationStack {
            ZStack {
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
                VStack(alignment: .leading, spacing: 0) {
                    HStack {
                        Text("Message")
                            .font(.largeTitle)
                            .foregroundStyle(.white)
                            .bold()
                        Spacer()
                        Button(action: {
                            withAnimation {
                                isShowingBottomSheet = true
                                showTabBar(false)
                            }
                        }) {
                            Image("SlidersHorizontal")
                        }
                    }
                    .padding(.top, 52)
                    .padding(.horizontal)
                    Spacer()
                        .frame(height: 20)
                    HStack {
                        Spacer()
                            .frame(width: 20)
                        Text("B1-132")
                            .font(.title)
                            .bold()
                            .foregroundStyle(Color.white)
                        Spacer()
                    }
                    
                    ScrollView {
                        LazyVStack {
                            Spacer()
                                .frame(height: 30)
                            // Section Header
                            HStack {
                                Text("2025-02")
                                    .foregroundColor(.white)
                                    .padding()
                                    .background(Color.black)
                                Spacer()
                            }
                           
                            // Section Rows
                            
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
                                        Text("2025-02-16 14:24:41")
                                            .font(.callout)
                                            .foregroundStyle(Color.white)
                                        Spacer()
                                            .frame(height: 10)
                                        Text("模式切換通知")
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
                            .padding(EdgeInsets(top: 0, leading: 5, bottom: 5, trailing: 5))
                            .onTapGesture {
                                withAnimation {
                                    goNextDetailPage = true
                                    showTabBar(false)
                                }
                            }
                        }
                    }
                }
                .navigationDestination(isPresented: $goNextDetailPage) {
                    MessageDetailView(dismissAction: {
                        showTabBar(true) //顯示TabBar
                    })
                }

                BottomSheet(isShowing: $isShowingBottomSheet, content: AnyView(ListBottomSheet(listDataArray: ["LastWeek".localized(),"LastMonth".localized(),"LastThreeMonths".localized()])), onDismiss: {
                    withAnimation {
                        showTabBar(true)
                    }
                })
            }
        }
    }
}

#Preview {
    MessageView { value in
        
    }
}
