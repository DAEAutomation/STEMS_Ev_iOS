//
//  DeviceManagementView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/8/1.
//

import SwiftUI

struct DeviceManagementView: View {

    @Binding var showSelfPage: Bool
    @State var isShowingBottomSheet = false
    @Environment(\.dismiss) var dismiss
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
                    Text("DeviceManagement")
                        .foregroundStyle(.white)
                        .font(.title3)
                        .bold()
                    HStack {
                        Button(action: {
                            withAnimation {
                                showSelfPage = false
                            }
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
                                    Text("充電樁編號")
                                        .foregroundStyle(Color(red: 196/255, green: 196/255, blue: 196/255))
                                    Spacer()
                                        .frame(height: 10)
                                    Text("Item1 ")
                                        .foregroundStyle(Color.white)
                                        .font(.title)
                                    Spacer()
                                        .frame(height: 15)
                                }
                                Spacer()
                                
                            }
                            
                        }
                        .padding(EdgeInsets(top: 0, leading: 5, bottom: 0, trailing: 5))
                        .onTapGesture {
                            
                        }
                        ZStack {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(grayColorHalfOpacity)
                                .frame(height: 80)
                            HStack {
                                Spacer()
                                    .frame(width: 30)
                                Text("Unbind")
                                    .foregroundStyle(Color.red)
                                    .font(.title3)
                                Spacer()
                                Image("CaretRight")
                                Spacer()
                                    .frame(width : 20)
                            }
                            
                        }
                        .padding(EdgeInsets(top: 0, leading: 5, bottom: 0, trailing: 5))
                        .onTapGesture {
                            isShowingBottomSheet.toggle()
                        }
                    }
                }
            }

            BottomSheet(isShowing: $isShowingBottomSheet, content: AnyView(TextAndTwoBtnBottomSheet(titleContent: "XXXX", oneBtnText: "Unbind", twoBtnText: "Cancel", oneBtnColor: Color.red, oneBtnAction: {
                
            }, twoBtnAction: {
                isShowingBottomSheet.toggle()
            })), onDismiss: {})
        }
        .toolbar(.hidden, for: .tabBar)
    }
}

#Preview {
    DeviceManagementView(showSelfPage: .constant(true), dismissAction: {})
}
