//
//  NotificationDetailView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/10/13.
//

import SwiftUI

struct NotificationDetailView: View {
    
    @Environment(\.dismiss) private var dismiss
    @State var subject:String = ""
    @State var content:String = ""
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
                    Text(subject)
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
                        Spacer()
                            .frame(height: 30)
                        HStack {
                            Spacer()
                                .frame(width: 10)
                            Text(content)
                                .foregroundStyle(Color.white)
                                .font(.title3)
                            Spacer()
                           
                        }
                        .padding()
                        .background(grayColorHalfOpacity)
                        .cornerRadius(20)
                    }
                    .padding(.leading,12)
                    .padding(.trailing,12)
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar) // 隱藏 NavigationBar
    }
}

#Preview {
    NotificationDetailView(dismissAction: {})
}
