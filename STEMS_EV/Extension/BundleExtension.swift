//
//  BundleExtension.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/7/23.
//

import Foundation

extension Bundle{
    private static var bundle: Bundle!
    
    public static func localizedBundle() -> Bundle! {
        if  bundle == nil {
//            let appLang = UserDefaults.AccountInfo.string(forKey: .languageCode) ?? "zh-Hant"
            let appLang =  "zh-Hant"
            print("applanguage:\(appLang)")
//            let bundle: Bundle
            if let path = Bundle.main.path(forResource: appLang, ofType: "lproj") {
                print("path:\(path)")
                bundle = Bundle(path: path)
            }else{
                let path = Bundle.main.path(forResource: "zh-Hant", ofType: "lproj")
                bundle = Bundle(path: path!)
            }
        }
        return bundle;
    }
    
    public static func setLanguage(lang: String) -> Bool {
        if let path = Bundle.main.path(forResource: lang, ofType: "lproj") {
            bundle = Bundle(path: path)
            print("lang code :\(lang)")
//            UserDefaults.AccountInfo.save(value: lang, forKey: .languageCode)
            return true
        }else {
            return false
        }
    }
}
