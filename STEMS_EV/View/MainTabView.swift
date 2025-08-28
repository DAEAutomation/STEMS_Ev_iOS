//
//  MainTabView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/7/24.
//

import SwiftUI

enum TabbedItems: Int, CaseIterable{
    case home = 0
    case message
    case function
    
    var title: String{
        switch self {
        case .home:
            return "Home".localized()
        case .message:
            return "Message".localized()
        case .function:
            return "More".localized()
        }
    }
    
    var iconName: String{
        switch self {
        case .home:
            return "BatteryChargingVertical_ligh"
        case .message:
            return "BellRinging_ligh"
        case .function:
            return "DotsThreeCircle_ligh"
        }
    }
}


struct MainTabView: View {
    
    @State var selectedTab = 0
    @State var isTabBarHidden: Bool = false
    
    var body: some View {
        
        ZStack(alignment: .bottom){
            TabView(selection: $selectedTab) {
                HomeInfoView(isTabBarHidden: $isTabBarHidden)
                    .tag(0)
                
                MessageView(isTabBarHidden: $isTabBarHidden)
                    .tag(1)
                
                FunctionInfoView(isTabBarHidden: $isTabBarHidden)
                    .tag(2)
            }
            
            if !isTabBarHidden {
                ZStack{
                    HStack{
                        ForEach((TabbedItems.allCases), id: \.self){ item in
                            Button{
                                selectedTab = item.rawValue
                            } label: {
                                CustomTabItem(imageName: item.iconName, title: item.title, isActive: (selectedTab == item.rawValue))
                            }
                        }
                    }
                    .padding(6)
                }
                .frame(height: 60)
                .background(Color(red: 146/255, green: 146/255, blue: 146/255).opacity(0.3))
                .cornerRadius(35)
                .padding(.horizontal, 50)
            }
        }
    }
}

#Preview {
    MainTabView()
}

extension MainTabView{
    func CustomTabItem(imageName: String, title: String, isActive: Bool) -> some View{
        HStack(spacing: 10){
            Spacer()
            Image(imageName)
                .resizable()
                .renderingMode(.template)
                .foregroundColor(isActive ? .black : .gray)
                .frame(width: 25, height: 25)
            if isActive{
                Text(title)
                    .font(.system(size: 14))
                    .foregroundColor(isActive ? .black : .gray)
            }
            Spacer()
        }
        .frame(width: isActive ? .infinity : 60, height: 60)
        .background(isActive ? Color(red: 217/255, green: 217/255, blue: 217/255) : .clear)
        .cornerRadius(30)
    }
}

