//
//  VerificationCodeView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/8/7.
//

import SwiftUI

struct VerificationCodeView: View {
    
    enum Field: Hashable {
        case field1, field2, field3, field4
    }
    
    @State var email: String
    @StateObject private var suModel = SignUpViewModel()
    @FocusState private var focusedField: Field?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.horizontalSizeClass) var horizontalSizeClass
    @Binding var path: [registerPage]
    @Binding var registerDoneTag: Bool
    @State private var showAlertView: Bool = false
    @State private var showAlertViewMsg: String = ""
    @State private var isInputError: Bool = false
    @State private var isInputErrorMsg: String = "InvalidVerificationCode".localized()
    @State private var remainingTime: Int = 0
    @State private var task: Task<Void, Never>?
    
    var body: some View {
        Group {
            if horizontalSizeClass == .regular {
                // iPad 佈局
                iPadLayout
            } else {
                // iPhone 佈局
                iPhoneLayout
            }
        }
    }
    
    // MARK: - iPhone 佈局
    fileprivate var iPhoneLayout: some View {
        ZStack {
            Color.black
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
                    Text("PleaseEnterVerificationCode")
                        .font(.title)
                        .bold()
                        .foregroundStyle(.white)
                    Spacer()
                }.padding(.bottom,5)
                HStack {
                    Spacer()
                        .frame(width: 60)
                    Text("VerificationCodeSent")
                        .font(.callout)
                        .bold()
                        .foregroundStyle(Color(red: 151/255, green: 151/255, blue: 151/255))
                    Spacer()
                }
                Spacer()
                    .frame(height: 30)
                VStack {
                    Spacer()
                        .frame(height: 45)
                    VStack {
                        HStack {
                            Spacer()
                                .frame(width: 35)
                            VStack {
                                // <-----第一碼----->
                                ZStack (alignment: .center){
                                    if suModel.oneNumberTf.isEmpty{
                                        Text("")
                                            .font(.title)
                                            .bold()
                                            .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                    }
                                    TextField("",text:$suModel.oneNumberTf)
                                        .font(.title)
                                        .bold()
                                        .focused($focusedField, equals: .field1)
                                        .foregroundColor(.white)
                                        .keyboardType(.numberPad) // 顯示數字鍵盤
                                        .textContentType(.oneTimeCode) // 鍵盤上方建議驗證碼（自動帶入）
                                        .onChange(of: focusedField) { newFocus in
                                            // 當焦點移到 field1 時
                                            if newFocus == .field1 {
                                                isInputError = false
                                            }
                                        }
                                        .onChange(of: suModel.oneNumberTf) { newValue in
                                            // 過濾非數字並限制一位數
                                            let filtered = newValue.filter { $0.isNumber }
                                            if filtered.count == 1 {
                                                focusedField = .field2
                                                
                                            }else if filtered.count > 1 {
                                                if filtered.count >= 4 {
                                                    // 自動帶入（來自郵件）或貼上整組驗證碼 → 分配到四格
                                                    fillVerificationCode(filtered)
                                                } else {
                                                    suModel.oneNumberTf = String(filtered.prefix(1))
                                                }
                                            }else if filtered.isEmpty {
                                                //清空 → 回到上一個 TextField
                                                focusedField = .field1
                                            }else {
                                                suModel.oneNumberTf = filtered
                                            }
                                        }
                                        .multilineTextAlignment(.center)
                                    
                                }
                                Spacer()
                                    .frame(height: 10)
                                if isInputError {
                                    Rectangle()
                                        .frame(height: 1)
                                        .foregroundColor(Color(red: 245/255, green: 84/255, blue: 84/255))
                                        .padding(.leading, 5)
                                        .padding(.trailing, 5)
                                }else{
                                    Rectangle()
                                        .frame(height: 1)
                                        .foregroundColor(.white)
                                        .padding(.leading, 5)
                                        .padding(.trailing, 5)
                                }
                            }
                            VStack {
                                // <-----第二碼----->
                                ZStack (alignment: .center){
                                    if suModel.twoNumberTf.isEmpty{
                                        Text("")
                                            .font(.title)
                                            .bold()
                                            .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                    }
                                    TextField("",text:$suModel.twoNumberTf)
                                        .font(.title)
                                        .bold()
                                        .focused($focusedField, equals: .field2)
                                        .foregroundColor(.white)
                                        .keyboardType(.numberPad) // 顯示數字鍵盤
                                        .onChange(of: focusedField) { newFocus in
                                            // 當焦點移到 field2 時
                                            if newFocus == .field2 {
                                                isInputError = false
                                            }
                                        }
                                        .onChange(of: suModel.twoNumberTf) { newValue in
                                            // 過濾非數字並限制一位數
                                            let filtered = newValue.filter { $0.isNumber }
                                            if filtered.count == 1 {
                                                focusedField = .field3
                                                
                                            }else if filtered.count > 1 {
                                                if filtered.count >= 4 {
                                                    // 自動帶入（來自郵件）或貼上整組驗證碼 → 分配到四格
                                                    fillVerificationCode(filtered)
                                                } else {
                                                    suModel.twoNumberTf = String(filtered.prefix(1))
                                                }
                                            }else if filtered.isEmpty {
                                                focusedField = .field1
                                            }else {
                                                suModel.twoNumberTf = filtered
                                            }
                                        }
                                        .multilineTextAlignment(.center)
                                    
                                }
                                Spacer()
                                    .frame(height: 10)
                                if isInputError {
                                    Rectangle()
                                        .frame(height: 1)
                                        .foregroundColor(Color(red: 245/255, green: 84/255, blue: 84/255))
                                        .padding(.leading, 5)
                                        .padding(.trailing, 5)
                                }else{
                                    Rectangle()
                                        .frame(height: 1)
                                        .foregroundColor(.white)
                                        .padding(.leading, 5)
                                        .padding(.trailing, 5)
                                }
                                
                            }
                            
                            VStack {
                                // <-----第三碼----->
                                ZStack (alignment: .center){
                                    if suModel.threeNumberTf.isEmpty{
                                        Text("")
                                            .font(.title)
                                            .bold()
                                            .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                    }
                                    TextField("",text:$suModel.threeNumberTf)
                                        .font(.title)
                                        .bold()
                                        .focused($focusedField, equals: .field3)
                                        .foregroundColor(.white)
                                        .keyboardType(.numberPad) // 顯示數字鍵盤
                                        .onChange(of: focusedField) { newFocus in
                                            // 當焦點移到 field3 時
                                            if newFocus == .field3 {
                                                isInputError = false
                                            }
                                        }
                                        .onChange(of: suModel.threeNumberTf) { newValue in
                                            // 過濾非數字並限制一位數
                                            let filtered = newValue.filter { $0.isNumber }
                                            if filtered.count == 1 {
                                                focusedField = .field4
                                                
                                            }else if filtered.count > 1 {
                                                if filtered.count >= 4 {
                                                    // 自動帶入（來自郵件）或貼上整組驗證碼 → 分配到四格
                                                    fillVerificationCode(filtered)
                                                } else {
                                                    suModel.threeNumberTf = String(filtered.prefix(1))
                                                }
                                            }else if filtered.isEmpty {
                                                focusedField = .field2
                                            }else {
                                                suModel.threeNumberTf = filtered
                                            }
                                        }
                                        .multilineTextAlignment(.center)
                                    
                                }
                                Spacer()
                                    .frame(height: 10)
                                if isInputError {
                                    Rectangle()
                                        .frame(height: 1)
                                        .foregroundColor(Color(red: 245/255, green: 84/255, blue: 84/255))
                                        .padding(.leading, 5)
                                        .padding(.trailing, 5)
                                }else{
                                    Rectangle()
                                        .frame(height: 1)
                                        .foregroundColor(.white)
                                        .padding(.leading, 5)
                                        .padding(.trailing, 5)
                                }
                                
                            }
                            
                            VStack {
                                // <-----第四碼----->
                                ZStack (alignment: .center){
                                    if suModel.fourNumberTf.isEmpty{
                                        Text("")
                                            .font(.title)
                                            .bold()
                                            .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                    }
                                    TextField("",text:$suModel.fourNumberTf)
                                        .font(.title)
                                        .bold()
                                        .focused($focusedField, equals: .field4)
                                        .foregroundColor(.white)
                                        .keyboardType(.numberPad) // 顯示數字鍵盤
                                        .onChange(of: focusedField) { newFocus in
                                            // 當焦點移到 field4 時
                                            if newFocus == .field4 {
                                                isInputError = false
                                            }
                                        }
                                        .onChange(of: suModel.fourNumberTf) { newValue in
                                            // 過濾非數字並限制一位數
                                            let filtered = newValue.filter { $0.isNumber }
                                            if filtered.count > 1 {
                                                if filtered.count >= 4 {
                                                    // 自動帶入（來自郵件）或貼上整組驗證碼 → 分配到四格
                                                    fillVerificationCode(filtered)
                                                } else {
                                                    suModel.fourNumberTf = String(filtered.prefix(1))
                                                }
                                            }else if filtered.isEmpty {
                                                focusedField = .field3
                                            }else {
                                                suModel.fourNumberTf = filtered
                                            }
                                        }
                                        .multilineTextAlignment(.center)
                                    
                                }
                                Spacer()
                                    .frame(height: 10)
                                if isInputError {
                                    Rectangle()
                                        .frame(height: 1)
                                        .foregroundColor(Color(red: 245/255, green: 84/255, blue: 84/255))
                                        .padding(.leading, 5)
                                        .padding(.trailing, 5)
                                }else{
                                    Rectangle()
                                        .frame(height: 1)
                                        .foregroundColor(.white)
                                        .padding(.leading, 5)
                                        .padding(.trailing, 5)
                                }
                                
                            }
                            Spacer()
                                .frame(width: 35)
                        }
                    }
                    Spacer()
                        .frame(height: 15)
                    if isInputError {
                        HStack {
                            Spacer()
                                .frame(width: 35)
                            Text(isInputErrorMsg)
                                .font(.body)
                                .bold()
                                .foregroundStyle(Color(red: 245/255, green: 84/255, blue: 84/255))
                            Spacer()
                        }
                    }
                    
                    Spacer()
                        .frame(height: 55)
                    
                    HStack {
                        Spacer()
                            .frame(width: 25)
                        Button(action: {
                            Task {
                                let result = await suModel.verifyCode(mParameter: "register", aEmail: email)
                                if result.isSuccess {
                                    showAlertView = true
                                    showAlertViewMsg = "EmailVerifySuccess".localized()
                                    // 三秒後自動關閉
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                        withAnimation {
                                            showAlertView = false
                                            path.append(.third)
                                        }
                                    }
                                }else{
                                    isInputError = true
                                    isInputErrorMsg = result.message
                                }
                            }
                            
                        }, label: {
                            Text("Verify")
                                .frame(maxWidth: .infinity)
                                .frame(height: 35) // 改用固定高度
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
                    .frame(height: 30)
                HStack {
                    Button(action: {
                        if remainingTime == 0 {
                            Task {
                                let result = await suModel.reSendVerifyCode(mParameter: "register", aEmail: email)
                                if result.isSuccess {
                                    showAlertView = true
                                    showAlertViewMsg = "VerificationCodeSent".localized()
                                    // 1.5秒後自動關閉
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                        withAnimation {
                                            showAlertView = false
                                        }
                                    }
                                }else{
                                    showAlertView = true
                                    showAlertViewMsg = result.message
                                    // 1.5秒後自動關閉
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                        withAnimation {
                                            showAlertView = false
                                        }
                                    }
                                }
                            }
                            startCountdown()
                        }
                        
                        
                    }, label: {
                        if remainingTime > 0 {
                            Text("\(remainingTime)" + "Second".localized())
                                .font(.callout)
                                .bold()
                                .foregroundStyle(Color.white)
                        }else{
                            Text("ResendVerificationCode")
                                .font(.callout)
                                .bold()
                                .underline()
                                .foregroundStyle(Color.white)
                        }
                        
                    })
                }
                
                Spacer()
                
            }
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        focusedField = nil
                    }
                }
            }
            
            HStack {
                Circle()
                    .frame(width: 10, height: 10)
                    .foregroundColor(Color(red: 110/255, green: 114/255, blue: 227/255))
                Circle()
                    .frame(width: 10, height: 10)
                    .foregroundColor(Color(red: 78/255, green: 53/255, blue: 169/255))
                Circle()
                    .frame(width: 10, height: 10)
                    .foregroundColor(Color(red: 182/255, green: 182/255, blue: 182/255))
            }.frame(maxHeight: .infinity, alignment: .bottom)
            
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
    
    // MARK: - iPad 佈局
    private var iPadLayout: some View {
        ZStack {
            Color.black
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
                    .frame(height: 150)
                HStack {
                    Spacer()
                        .frame(width: 180)
                    Text("PleaseEnterVerificationCode")
                        .font(.title)
                        .bold()
                        .foregroundStyle(.white)
                    Spacer()
                }.padding(.bottom,5)
                HStack {
                    Spacer()
                        .frame(width: 180)
                    Text("VerificationCodeSent")
                        .font(.callout)
                        .bold()
                        .foregroundStyle(Color(red: 151/255, green: 151/255, blue: 151/255))
                    Spacer()
                }
                Spacer()
                    .frame(height: 30)
                VStack {
                    Spacer()
                        .frame(height: 45)
                    VStack {
                        HStack {
                            Spacer()
                                .frame(width: 35)
                            VStack {
                                // <-----第一碼----->
                                ZStack (alignment: .center){
                                    if suModel.oneNumberTf.isEmpty{
                                        Text("")
                                            .font(.title)
                                            .bold()
                                            .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                    }
                                    TextField("",text:$suModel.oneNumberTf)
                                        .font(.title)
                                        .bold()
                                        .focused($focusedField, equals: .field1)
                                        .foregroundColor(.white)
                                        .keyboardType(.numberPad) // 顯示數字鍵盤
                                        .textContentType(.oneTimeCode) // 鍵盤上方建議驗證碼（自動帶入）
                                        .onChange(of: focusedField) { newFocus in
                                            // 當焦點移到 field1 時
                                            if newFocus == .field1 {
                                                isInputError = false
                                            }
                                        }
                                        .onChange(of: suModel.oneNumberTf) { newValue in
                                            // 過濾非數字並限制一位數
                                            let filtered = newValue.filter { $0.isNumber }
                                            if filtered.count == 1 {
                                                focusedField = .field2
                                                
                                            }else if filtered.count > 1 {
                                                if filtered.count >= 4 {
                                                    // 自動帶入（來自郵件）或貼上整組驗證碼 → 分配到四格
                                                    fillVerificationCode(filtered)
                                                } else {
                                                    suModel.oneNumberTf = String(filtered.prefix(1))
                                                }
                                            }else if filtered.isEmpty {
                                                //清空 → 回到上一個 TextField
                                                focusedField = .field1
                                            }else {
                                                suModel.oneNumberTf = filtered
                                            }
                                        }
                                        .multilineTextAlignment(.center)
                                    
                                }
                                Spacer()
                                    .frame(height: 10)
                                if isInputError {
                                    Rectangle()
                                        .frame(height: 1)
                                        .foregroundColor(Color(red: 245/255, green: 84/255, blue: 84/255))
                                        .padding(.leading, 5)
                                        .padding(.trailing, 5)
                                }else{
                                    Rectangle()
                                        .frame(height: 1)
                                        .foregroundColor(.white)
                                        .padding(.leading, 5)
                                        .padding(.trailing, 5)
                                }
                            }
                            VStack {
                                // <-----第二碼----->
                                ZStack (alignment: .center){
                                    if suModel.twoNumberTf.isEmpty{
                                        Text("")
                                            .font(.title)
                                            .bold()
                                            .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                    }
                                    TextField("",text:$suModel.twoNumberTf)
                                        .font(.title)
                                        .bold()
                                        .focused($focusedField, equals: .field2)
                                        .foregroundColor(.white)
                                        .keyboardType(.numberPad) // 顯示數字鍵盤
                                        .onChange(of: focusedField) { newFocus in
                                            // 當焦點移到 field2 時
                                            if newFocus == .field2 {
                                                isInputError = false
                                            }
                                        }
                                        .onChange(of: suModel.twoNumberTf) { newValue in
                                            // 過濾非數字並限制一位數
                                            let filtered = newValue.filter { $0.isNumber }
                                            if filtered.count == 1 {
                                                focusedField = .field3
                                                
                                            }else if filtered.count > 1 {
                                                if filtered.count >= 4 {
                                                    // 自動帶入（來自郵件）或貼上整組驗證碼 → 分配到四格
                                                    fillVerificationCode(filtered)
                                                } else {
                                                    suModel.twoNumberTf = String(filtered.prefix(1))
                                                }
                                            }else if filtered.isEmpty {
                                                focusedField = .field1
                                            }else {
                                                suModel.twoNumberTf = filtered
                                            }
                                        }
                                        .multilineTextAlignment(.center)
                                    
                                }
                                Spacer()
                                    .frame(height: 10)
                                if isInputError {
                                    Rectangle()
                                        .frame(height: 1)
                                        .foregroundColor(Color(red: 245/255, green: 84/255, blue: 84/255))
                                        .padding(.leading, 5)
                                        .padding(.trailing, 5)
                                }else{
                                    Rectangle()
                                        .frame(height: 1)
                                        .foregroundColor(.white)
                                        .padding(.leading, 5)
                                        .padding(.trailing, 5)
                                }
                                
                            }
                            
                            VStack {
                                // <-----第三碼----->
                                ZStack (alignment: .center){
                                    if suModel.threeNumberTf.isEmpty{
                                        Text("")
                                            .font(.title)
                                            .bold()
                                            .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                    }
                                    TextField("",text:$suModel.threeNumberTf)
                                        .font(.title)
                                        .bold()
                                        .focused($focusedField, equals: .field3)
                                        .foregroundColor(.white)
                                        .keyboardType(.numberPad) // 顯示數字鍵盤
                                        .onChange(of: focusedField) { newFocus in
                                            // 當焦點移到 field3 時
                                            if newFocus == .field3 {
                                                isInputError = false
                                            }
                                        }
                                        .onChange(of: suModel.threeNumberTf) { newValue in
                                            // 過濾非數字並限制一位數
                                            let filtered = newValue.filter { $0.isNumber }
                                            if filtered.count == 1 {
                                                focusedField = .field4
                                                
                                            }else if filtered.count > 1 {
                                                if filtered.count >= 4 {
                                                    // 自動帶入（來自郵件）或貼上整組驗證碼 → 分配到四格
                                                    fillVerificationCode(filtered)
                                                } else {
                                                    suModel.threeNumberTf = String(filtered.prefix(1))
                                                }
                                            }else if filtered.isEmpty {
                                                focusedField = .field2
                                            }else {
                                                suModel.threeNumberTf = filtered
                                            }
                                        }
                                        .multilineTextAlignment(.center)
                                    
                                }
                                Spacer()
                                    .frame(height: 10)
                                if isInputError {
                                    Rectangle()
                                        .frame(height: 1)
                                        .foregroundColor(Color(red: 245/255, green: 84/255, blue: 84/255))
                                        .padding(.leading, 5)
                                        .padding(.trailing, 5)
                                }else{
                                    Rectangle()
                                        .frame(height: 1)
                                        .foregroundColor(.white)
                                        .padding(.leading, 5)
                                        .padding(.trailing, 5)
                                }
                                
                            }
                            
                            VStack {
                                // <-----第四碼----->
                                ZStack (alignment: .center){
                                    if suModel.fourNumberTf.isEmpty{
                                        Text("")
                                            .font(.title)
                                            .bold()
                                            .foregroundColor(Color(red: 151/255, green: 151/255, blue: 151/255))
                                    }
                                    TextField("",text:$suModel.fourNumberTf)
                                        .font(.title)
                                        .bold()
                                        .focused($focusedField, equals: .field4)
                                        .foregroundColor(.white)
                                        .keyboardType(.numberPad) // 顯示數字鍵盤
                                        .onChange(of: focusedField) { newFocus in
                                            // 當焦點移到 field4 時
                                            if newFocus == .field4 {
                                                isInputError = false
                                            }
                                        }
                                        .onChange(of: suModel.fourNumberTf) { newValue in
                                            // 過濾非數字並限制一位數
                                            let filtered = newValue.filter { $0.isNumber }
                                            if filtered.count > 1 {
                                                if filtered.count >= 4 {
                                                    // 自動帶入（來自郵件）或貼上整組驗證碼 → 分配到四格
                                                    fillVerificationCode(filtered)
                                                } else {
                                                    suModel.fourNumberTf = String(filtered.prefix(1))
                                                }
                                            }else if filtered.isEmpty {
                                                focusedField = .field3
                                            }else {
                                                suModel.fourNumberTf = filtered
                                            }
                                        }
                                        .multilineTextAlignment(.center)
                                    
                                }
                                Spacer()
                                    .frame(height: 10)
                                if isInputError {
                                    Rectangle()
                                        .frame(height: 1)
                                        .foregroundColor(Color(red: 245/255, green: 84/255, blue: 84/255))
                                        .padding(.leading, 5)
                                        .padding(.trailing, 5)
                                }else{
                                    Rectangle()
                                        .frame(height: 1)
                                        .foregroundColor(.white)
                                        .padding(.leading, 5)
                                        .padding(.trailing, 5)
                                }
                                
                            }
                            Spacer()
                                .frame(width: 35)
                        }
                    }
                    Spacer()
                        .frame(height: 15)
                    if isInputError {
                        HStack {
                            Spacer()
                                .frame(width: 35)
                            Text(isInputErrorMsg)
                                .font(.body)
                                .bold()
                                .foregroundStyle(Color(red: 245/255, green: 84/255, blue: 84/255))
                            Spacer()
                        }
                    }
                    
                    Spacer()
                        .frame(height: 55)
                    
                    HStack {
                        Spacer()
                            .frame(width: 25)
                        Button(action: {
                            Task {
                                let result = await suModel.verifyCode(mParameter: "register", aEmail: email)
                                if result.isSuccess {
                                    showAlertView = true
                                    showAlertViewMsg = "EmailVerifySuccess".localized()
                                    // 三秒後自動關閉
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                        withAnimation {
                                            showAlertView = false
                                            path.append(.third)
                                        }
                                    }
                                }else{
                                    isInputError = true
                                    isInputErrorMsg = result.message
                                }
                            }
                            
                        }, label: {
                            Text("Verify")
                                .frame(maxWidth: .infinity)
                                .frame(height: 35) // 改用固定高度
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
                        .frame(height: 60)
                }
                .background(Color(red: 44/255, green: 44/255, blue: 44/255))
                .cornerRadius(30)
                .padding(.leading,180)
                .padding(.trailing,180)
                
                Spacer()
                    .frame(height: 30)
                HStack {
                    Button(action: {
                        if remainingTime == 0 {
                            Task {
                                let result = await suModel.reSendVerifyCode(mParameter: "register", aEmail: email)
                                if result.isSuccess {
                                    showAlertView = true
                                    showAlertViewMsg = "VerificationCodeSent".localized()
                                    // 1.5秒後自動關閉
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                        withAnimation {
                                            showAlertView = false
                                        }
                                    }
                                }else{
                                    showAlertView = true
                                    showAlertViewMsg = result.message
                                    // 1.5秒後自動關閉
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                        withAnimation {
                                            showAlertView = false
                                        }
                                    }
                                }
                            }
                            startCountdown()
                        }
                        
                        
                    }, label: {
                        if remainingTime > 0 {
                            Text("\(remainingTime)" + "Second".localized())
                                .font(.callout)
                                .bold()
                                .foregroundStyle(Color.white)
                        }else{
                            Text("ResendVerificationCode")
                                .font(.callout)
                                .bold()
                                .underline()
                                .foregroundStyle(Color.white)
                        }
                        
                    })
                }
                
                Spacer()
                
            }
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        focusedField = nil
                    }
                }
            }
            
            HStack {
                Circle()
                    .frame(width: 10, height: 10)
                    .foregroundColor(Color(red: 110/255, green: 114/255, blue: 227/255))
                Circle()
                    .frame(width: 10, height: 10)
                    .foregroundColor(Color(red: 78/255, green: 53/255, blue: 169/255))
                Circle()
                    .frame(width: 10, height: 10)
                    .foregroundColor(Color(red: 182/255, green: 182/255, blue: 182/255))
            }.frame(maxHeight: .infinity, alignment: .bottom)
            
        }
        .toolbar(.hidden, for: .navigationBar) // 隱藏 NavigationBar
        // 用 overlay 蓋在最上層
        .overlay {
            if showAlertView {
                // Alert 本體
                AlertView_iPad(alertMessage: showAlertViewMsg)
                    .transition(.opacity) // 動畫效果
                    .zIndex(1) // 確保在最上層
            }
        }
        .animation(.easeInOut, value: showAlertView)
    }
    
    // MARK: -
    
    // 自動帶入或貼上整組驗證碼時，依序分配到四格
    private func fillVerificationCode(_ digits: String) {
        let code = Array(digits.prefix(4)).map(String.init)
        suModel.oneNumberTf = code[0]
        suModel.twoNumberTf = code[1]
        suModel.threeNumberTf = code[2]
        suModel.fourNumberTf = code[3]
        focusedField = .field4
    }
    
    private func startCountdown() {
        task?.cancel()
        
        task = Task {
            remainingTime = 30
            
            while remainingTime > 0 {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                if !Task.isCancelled {
                    remainingTime -= 1
                }
            }
        }
    }
}

#Preview {
    VerificationCodeView(email: "", path: .constant([]), registerDoneTag: .constant(false))
}
