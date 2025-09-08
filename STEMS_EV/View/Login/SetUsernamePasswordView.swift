//
//  SetUsernamePasswordView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/8/7.
//

import SwiftUI

struct SetUsernamePasswordView: View {
    
    @StateObject private var suModel = SignUpViewModel()
    @FocusState private var isInputActive: Bool
    @State private var text: String = ""
    @State private var isShowingPw: Bool = false
    @State private var isShowingConfirmPw: Bool = false
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()
            
            VStack {
                Spacer()
                    .frame(height: 10)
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
                Spacer()
                    .frame(height: 70)
                HStack {
                    Spacer()
                        .frame(width: 60)
                    Text("SetUsernameAndPassword")
                        .font(.title)
                        .bold()
                        .foregroundStyle(.white)
                    Spacer()
                }.padding(.bottom,5)
         
                Spacer()
                    .frame(height: 20)
                VStack {
                    Spacer()
                        .frame(height: 45)
                    VStack {
                        ZStack (alignment: .leading){
                            if suModel.userNameTf.isEmpty{
                                Text("PleaseEnterUsername")
                                    .font(.callout)
                                    .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                    .padding(.leading,20)
                            }
                            TextField("",text:$suModel.userNameTf)
                                .focused($isInputActive)
                                .foregroundColor(.white)
                                .padding(.leading,20)
                                
                        }
                        Spacer()
                            .frame(height: 10)
                        Rectangle()
                            .frame(height: 1)
                            .foregroundColor(.white)
                            .padding(.leading, 16)
                            .padding(.trailing, 16)
                    }
                    
                    Spacer()
                        .frame(height: 30)
                    
                    VStack {
                        ZStack(alignment: .trailing) {
                            Group {
                                if isShowingPw {
                                    VStack {
                                        ZStack (alignment: .leading){
                                            if suModel.pwTf.isEmpty{
                                                Text("Password")
                                                    .font(.callout)
                                                    .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                                    .padding(.leading,20)
                                            }
                                            TextField("".localized(),text:$suModel.pwTf)
                                                .focused($isInputActive)
                                                .foregroundColor(.white)
                                                .padding(.leading,20)
                                        }
                                        
                                        Spacer()
                                            .frame(height: 10)
                                        Rectangle()
                                            .frame(height: 1)
                                            .foregroundColor(.white)
                                            .padding(.leading, 16)
                                            .padding(.trailing, 16)
                                    }
                                    
                                }else{
                                    VStack {
                                        ZStack (alignment: .leading){
                                            if suModel.pwTf.isEmpty{
                                                Text("Password")
                                                    .font(.callout)
                                                    .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                                    .padding(.leading,20)
                                            }
                                            SecureField("".localized(),text:$suModel.pwTf)
                                                .focused($isInputActive)
                                                .foregroundColor(.white)
                                                .padding(.leading,20)
                                                
                                        }
                                        
                                        Spacer()
                                            .frame(height: 10)
                                        Rectangle()
                                            .frame(height: 1)
                                            .foregroundColor(.white)
                                            .padding(.leading, 16)
                                            .padding(.trailing, 16)
                                    }
                                }
                            }
                            
                            Button(action: {
                                isShowingPw.toggle()
                            }) {
                                Image(systemName: self.isShowingPw ? "eye" : "eye.slash")
                                    .accentColor(.gray)
                            }
                            .padding(.trailing, 25)
                        }
                        HStack {
                            Spacer()
                                .frame(width: 20)
                            Text("PasswordRule")
                                .foregroundStyle(Color(red: 151/255, green: 151/255, blue: 151/255))
                                .font(.caption)
                            Spacer()
                        }
                        
                    }
                    
                    
                    ZStack(alignment: .trailing) {
                        Group {
                            if isShowingConfirmPw {
                                VStack {
                                    ZStack (alignment: .leading){
                                        if suModel.confirmPwTf.isEmpty{
                                            Text("ReenterPassword")
                                                .font(.callout)
                                                .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                                .padding(.leading,20)
                                        }
                                        TextField("".localized(),text:$suModel.confirmPwTf)
                                            .focused($isInputActive)
                                            .foregroundColor(.white)
                                            .padding(.leading,20)
                                    }
                                    
                                    Spacer()
                                        .frame(height: 10)
                                    Rectangle()
                                        .frame(height: 1)
                                        .foregroundColor(.white)
                                        .padding(.leading, 16)
                                        .padding(.trailing, 16)
                                }
                                
                            }else{
                                VStack {
                                    ZStack (alignment: .leading){
                                        if suModel.confirmPwTf.isEmpty{
                                            Text("ReenterPassword")
                                                .font(.callout)
                                                .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                                .padding(.leading,20)
                                        }
                                        SecureField("".localized(),text:$suModel.confirmPwTf)
                                            .focused($isInputActive)
                                            .foregroundColor(.white)
                                            .padding(.leading,20)
                                    }
                                    
                                    Spacer()
                                        .frame(height: 10)
                                    Rectangle()
                                        .frame(height: 1)
                                        .foregroundColor(.white)
                                        .padding(.leading, 16)
                                        .padding(.trailing, 16)
                                    
                                }
                            }
                        }
                        
                        Button(action: {
                            isShowingConfirmPw.toggle()
                        }) {
                            Image(systemName: self.isShowingConfirmPw ? "eye" : "eye.slash")
                                .accentColor(.gray)
                        }
                        .padding(25)
                    }
                    
                    Spacer()
                        .frame(height: 50)
                    HStack {
                        Spacer()
                            .frame(width: 25)
                        Button(action: {
                            suModel.registerInfo()
                        }, label: {
                            Text("StartGreenLife")
                                .frame(maxWidth: .infinity, maxHeight: 35)
                                .foregroundStyle(.white)
                                .font(.headline)
                                .background(Gradient(colors: [Color(red: 123/255, green: 88/255, blue: 219/255), Color(red: 123/255, green: 53/255, blue: 127/255)]),
                                            in: RoundedRectangle(
                                                cornerRadius: 16,
                                                style: .continuous
                                            ))
                        })
                        
                        
                        Spacer()
                            .frame(width: 25)
                    }

                    Spacer()
                        .frame(height: 30)
                }
                .background(Color(red: 44/255, green: 44/255, blue: 44/255))
                .cornerRadius(30)
                .padding(.leading,30)
                .padding(.trailing,30)
                
                Spacer()
                
            }
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        isInputActive = false
                    }
                }
            }
            
            HStack {
                Circle()
                    .frame(width: 10, height: 10)
                    .foregroundColor(Color(red: 110/255, green: 114/255, blue: 227/255))
                Circle()
                    .frame(width: 10, height: 10)
                    .foregroundColor(Color(red: 110/255, green: 114/255, blue: 227/255))
                Circle()
                    .frame(width: 10, height: 10)
                    .foregroundColor(Color(red: 78/255, green: 53/255, blue: 169/255))
            }.frame(maxHeight: .infinity, alignment: .bottom)
        }
        .toolbar(.hidden, for: .navigationBar) // 隱藏 NavigationBar
    }
}

#Preview {
    SetUsernamePasswordView()
}
