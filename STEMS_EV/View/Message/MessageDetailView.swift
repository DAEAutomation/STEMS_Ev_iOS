//
//  MessageDetailView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/8/6.
//

import SwiftUI

struct MessageDetailView: View {

    @Environment(\.dismiss) private var dismiss
    var dismissAction: () -> Void
    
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
            VStack {
                Spacer()
                    .frame(height: 10)
                
                ZStack {
                    Text("模式切換通知")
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
                ScrollView {
                    LazyVStack {
                        HStack {
                            Text("B1-2223")
                                .foregroundStyle(.white)
                                .font(.title)
                                .bold()
                            Spacer()
                        }
                        .padding(.top, 20)
                        .padding(.leading, 20)
                        
                        // Section Header
                        HStack {
                            Text("2025-02-16 14:24:41")
                                .foregroundColor(.white)
                                .font(.callout)
                                .padding()
                                .background(Color.black)
                            Spacer()
                        }
                        ZStack {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(grayColorHalfOpacity)
                                .frame(height: 80)
                            HStack {
                                Spacer()
                                    .frame(width: 30)
                                Text("管理員已將費率修改為每度電3.50元。")
                                    .foregroundStyle(Color.white)
                                    .font(.title3)
                                Spacer()
                               
                            }
                            
                        }
                        .padding(EdgeInsets(top: 0, leading: 5, bottom: 0, trailing: 5))
                        
                    }
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar) // 隱藏 NavigationBar
    }
}

#Preview {
    MessageDetailView(dismissAction: {})
}
