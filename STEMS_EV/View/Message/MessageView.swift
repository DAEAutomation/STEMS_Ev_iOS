//
//  MessageView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/7/24.
//

import SwiftUI

struct MessageView: View {
    
    @State private var showNextPage = false
    @State var isShowingBottomSheet = false
    @Binding var isTabBarHidden: Bool
    
    
    var body: some View {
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
                            isTabBarHidden = true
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
                                showNextPage = true
                                isTabBarHidden = true
                            }
                        }
                    }
                }
            }

            // 跳轉至『Message Detail』頁面
            if showNextPage {
                MessageDetailView(showSelfPage: $showNextPage, dismissAction: {
                    isTabBarHidden = false
                })
                    .transition(.move(edge: .trailing))
                    .zIndex(1) // 確保在上層
            }
            
            BottomSheet(isShowing: $isShowingBottomSheet, content: AnyView(ListBottomSheet(listDataArray: ["LastWeek".localized(),"LastMonth".localized(),"LastThreeMonths".localized()])), onDismiss: {
                withAnimation {
                    isTabBarHidden = false
                }
            })
        }
    }
}

#Preview {
    MessageView(isTabBarHidden: .constant(true))
}
