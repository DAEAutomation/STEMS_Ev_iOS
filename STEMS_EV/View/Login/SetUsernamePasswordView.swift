//
//  SetUsernamePasswordView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/8/7.
//

import SwiftUI

struct SetUsernamePasswordView: View {
    
    @Binding var showSelfPage: Bool
    @FocusState var isInputActive: Bool
    @State private var text: String = ""
    @State private var isShowingPassword: Bool = false
    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()
            
            VStack {
                Spacer()
                    .frame(height: 10)
                HStack {
                    Button(action: {
                        withAnimation {
                            showSelfPage = false
                        }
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
                            if text.isEmpty{
                                Text("PleaseEnterUsername")
                                    .font(.callout)
                                    .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                    .padding(.leading,20)
                            }
                            TextField("",text:$text)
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
                                if isShowingPassword {
                                    VStack {
                                        ZStack (alignment: .leading){
                                            if text.isEmpty{
                                                Text("Password")
                                                    .font(.callout)
                                                    .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                                    .padding(.leading,20)
                                            }
                                            TextField("".localized(),text:$text)
                                                .focused($isInputActive)
                                                .foregroundColor(.white)
                                                .padding(.leading,20)
                                                .toolbar {
                                                    ToolbarItemGroup(placement: .keyboard) {
                                                        Spacer()
                                                        Button("Done") {
                                                            isInputActive = false
                                                        }
                                                    }
                                                }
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
                                            if text.isEmpty{
                                                Text("Password")
                                                    .font(.callout)
                                                    .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                                    .padding(.leading,20)
                                            }
                                            SecureField("".localized(),text:$text)
                                                .focused($isInputActive)
                                                .foregroundColor(.white)
                                                .padding(.leading,20)
                                                .toolbar {
                                                    ToolbarItemGroup(placement: .keyboard) {
                                                        Spacer()
                                                        Button("Done") {
                                                            isInputActive = false
                                                        }
                                                    }
                                                }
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
                                isShowingPassword.toggle()
                            }) {
                                Image(systemName: self.isShowingPassword ? "eye" : "eye.slash")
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
                            if isShowingPassword {
                                VStack {
                                    ZStack (alignment: .leading){
                                        if text.isEmpty{
                                            Text("ReenterPassword")
                                                .font(.callout)
                                                .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                                .padding(.leading,20)
                                        }
                                        TextField("".localized(),text:$text)
                                            .focused($isInputActive)
                                            .foregroundColor(.white)
                                            .padding(.leading,20)
                                            .toolbar {
                                                ToolbarItemGroup(placement: .keyboard) {
                                                    Spacer()
                                                    Button("Done") {
                                                        isInputActive = false
                                                    }
                                                }
                                            }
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
                                        if text.isEmpty{
                                            Text("ReenterPassword")
                                                .font(.callout)
                                                .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                                .padding(.leading,20)
                                        }
                                        SecureField("".localized(),text:$text)
                                            .focused($isInputActive)
                                            .foregroundColor(.white)
                                            .padding(.leading,20)
                                            .toolbar {
                                                ToolbarItemGroup(placement: .keyboard) {
                                                    Spacer()
                                                    Button("Done") {
                                                        isInputActive = false
                                                    }
                                                }
                                            }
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
                            isShowingPassword.toggle()
                        }) {
                            Image(systemName: self.isShowingPassword ? "eye" : "eye.slash")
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
    }
}

#Preview {
    SetUsernamePasswordView(showSelfPage: .constant(false))
}
