//
//  UserDefaultsExt.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/9/24.
//

import Foundation

extension UserDefaults {
    struct EvInfo: UserDefaultsSettable {
        enum defaultKeys: String {
            case E1
            case E2
            case E3
            case E4
            case E5
            case E6
            case E7
            case E8
            case E9
            case E10
            case E11
            case E12
            case E13
            case E14
            case E15
            case E16
            case E17
        }
    }
    
}

protocol UserDefaultsSettable {
    associatedtype defaultKeys: RawRepresentable
}

extension UserDefaultsSettable where defaultKeys.RawValue == String {
    
    static func save<T>(value: T?, forKey key: defaultKeys) {
        let akey = key.rawValue
        UserDefaults.standard.set(value, forKey: akey)
    }
    
    static func string(forKey key: defaultKeys) -> String? {
        let aKey = key.rawValue
        return UserDefaults.standard.string(forKey: aKey)
    }
    
    static func intValue(for key: defaultKeys) -> Int? {
        let akey = key.rawValue
        return UserDefaults.standard.integer(forKey: akey)
    }
    
    static func boolValue(for key: defaultKeys) -> Bool? {
        let akey = key.rawValue
        return UserDefaults.standard.bool(forKey: akey)
    }
    
    static func dictValue(for key: defaultKeys) -> Dictionary<String, String>? {
        let aKey = key.rawValue
        return UserDefaults.standard.dictionary(forKey: aKey) as? Dictionary<String, String>
    }
    
    static func remove(forKey key: defaultKeys){
        let aKey = key.rawValue
        UserDefaults.standard.removeObject(forKey: aKey)
    }
    
    static func stringArrayValue(for key: defaultKeys) -> [String]? {
        let aKey = key.rawValue
        return UserDefaults.standard.stringArray(forKey: aKey)
    }
    
    
    static func saveJson<T: Codable>(value: T?, forKey key: defaultKeys){
        let akey = key.rawValue
        let data = try? JSONEncoder().encode(value)
        UserDefaults.standard.set(data, forKey: akey)
    }
    
    static func jsonObject<T>(type: T.Type, forKey key: defaultKeys) -> T? where T : Decodable {
        let akey = key.rawValue
        guard let encodedData = UserDefaults.standard.data(forKey: akey) else { return nil }
        return try! JSONDecoder().decode(type, from: encodedData)
    }
        
    static func saveJsonArray<T: Codable>(value: [T], forKey key: defaultKeys){
        let akey = key.rawValue
        let data = value.map { try? JSONEncoder().encode($0) }
        UserDefaults.standard.set(data, forKey: akey)
    }
    
    static func jsonArray<T>(type: T.Type, forKey key: defaultKeys) -> [T] where T : Decodable {
        let akey = key.rawValue
        guard let encodedData = UserDefaults.standard.array(forKey: akey) as? [Data] else { return [] }
        return encodedData.map { try! JSONDecoder().decode(type, from: $0) }
    }
    
}
