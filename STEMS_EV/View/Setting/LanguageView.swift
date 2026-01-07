//
//  LanguageView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/11/20.
//

import SwiftUI

struct LanguageView: View {
    @StateObject private var sModel = SettingViewModel()

    @Environment(\.dismiss) private var dismiss
    @State private var showAlertView: Bool = false
    @State private var showAlertViewMsg: String = ""
//    @State private var gradientColors: [Color] = [
//        grayColorHalfOpacity,
//        grayColorHalfOpacity
//        ]
    @EnvironmentObject var session: SessionManager
    private let authManager = AuthenticationManager.shared
    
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
                    Text("LanguageSettings")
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
                ScrollView {
                    Spacer()
                        .frame(height: 20)
                    LazyVStack {
                        ForEach(sModel.languageList, id: \.languageCode) { language in
                            let isSelected = language.languageCode == sModel.currentSelectLanguageCode
                                let gradientColors = isSelected ? [
                                    Color(red: 96/255, green: 188/255, blue: 229/255),
                                    Color(red: 114/255, green: 83/255, blue: 199/255)
                                ] : [grayColorHalfOpacity, grayColorHalfOpacity]
                            ZStack {
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(LinearGradient(
                                        gradient: Gradient(colors: gradientColors),
                                        startPoint: .top,
                                        endPoint: .bottom
                                    ))
                                    .frame(height: 60)
                                HStack {
                                    Spacer()
                                        .frame(width: 30)
                                    VStack (alignment: .leading){
                                        Spacer()
                                            .frame(height: 10)
                                        HStack {
                                            Text(language.displayName ?? "")
                                                .foregroundStyle(.white)
                                                .font(.title3)
                                            Spacer()
                                        }
                                        
                                        Spacer()
                                            .frame(height: 10)
                                    }
                                    Spacer()
                                }
                                
                            }
                            .padding(EdgeInsets(top: 0, leading: 12, bottom: 5, trailing: 12))
                            .onTapGesture {
                                UserDefaults.EvInfo.save(value: language.languageCode, forKey: .E13)
                                sModel.getCurrentLanguageCode()
                                if Bundle.setLanguage(lang: sModel.normalizeLanguageCode(language.languageCode ?? "zh_TW")) {
                                    showAlertView = true
                                    showAlertViewMsg = "ChangeSuccess".localized()
                                    // 1.5秒後自動關閉
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                        withAnimation {
                                            showAlertView = false
                                            dismiss()
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
            
        }
        .onAppear {
            sModel.getLanguageList()
            sModel.getCurrentLanguageCode()
        }
        .toolbar(.hidden, for: .navigationBar) // 隱藏 NavigationBar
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

#Preview {
    LanguageView()
}
