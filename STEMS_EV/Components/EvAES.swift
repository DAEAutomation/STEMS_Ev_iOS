//
//  EvAES.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/9/24.
//

import Foundation
import CryptoSwift

struct EvAES {
    
    // AES密鑰（調整為標準 32 字節）
    static private let encryptKey = "DAEDAE@A13093059DAEDAE@A13093059" // 32 bytes
    
    // 固定IV 給進行Key加密做使用（確保16字節）
    static private let iv_Key: [UInt8] = {
        let ivString = "DAE@iv->13093059"
        let ivBytes = Array(ivString.utf8)
        return ivBytes.count == 16 ? ivBytes : Array(ivBytes.prefix(16)) + Array(repeating: 0, count: max(0, 16 - ivBytes.count))
    }()
    
    static func encryptText(value: String) -> String {
        var encryptedText: String = ""
        do {
            // 隨機生成IV
            let iv = AES.randomIV(AES.blockSize)
            let keyBytes = Array(encryptKey.utf8.prefix(32)) // 確保32字節
            let aes = try AES(key: keyBytes, blockMode: CBC(iv: iv), padding: .pkcs7)
            let plainData = Array(value.utf8)
            let encrypted = try aes.encrypt(plainData)
            
            // 將IV與密文結合
            let combinedData = iv + encrypted
            encryptedText = Data(combinedData).base64EncodedString()
        } catch {
            encryptedText = "加密錯誤: \(error.localizedDescription)"
        }
        return encryptedText
    }
    
    static func decryptText(value: String) -> String {
        var decryptedText: String = ""
        do {
            guard let combinedData = Data(base64Encoded: value) else {
                return "Base64 解碼失敗"
            }
            
            let combinedBytes = Array(combinedData)
            
            // 檢查數據長度
            guard combinedBytes.count > AES.blockSize else {
                return "數據格式錯誤"
            }
            
            // 分離出IV與密文
            let iv = Array(combinedBytes[0..<AES.blockSize])
            let encryptedData = Array(combinedBytes[AES.blockSize..<combinedBytes.count])
            
            let keyBytes = Array(encryptKey.utf8.prefix(32)) // 確保32字節
            let aes = try AES(key: keyBytes, blockMode: CBC(iv: iv), padding: .pkcs7)
            let decryptedBytes = try aes.decrypt(encryptedData)
            decryptedText = String(bytes: decryptedBytes, encoding: .utf8) ?? "解密失敗"
        } catch {
            decryptedText = "解密錯誤: \(error.localizedDescription)"
        }
        return decryptedText
    }
    
    static func encryptKeyText(value: String) -> String {
        var encryptedText: String = ""
        do {
            let keyBytes = Array(encryptKey.utf8.prefix(32)) // 確保32字節
            let aes = try AES(key: keyBytes, blockMode: CBC(iv: iv_Key), padding: .pkcs7)
            let plainData = Array(value.utf8)
            let encrypted = try aes.encrypt(plainData)
            
            encryptedText = Data(encrypted).base64EncodedString()
        } catch {
            encryptedText = "加密錯誤: \(error.localizedDescription)"
        }
        return encryptedText
    }
    
    static func decryptKeyText(value: String) -> String {
        var decryptedText: String = ""
        do {
            guard let encryptedData = Data(base64Encoded: value) else {
                return "Base64 解碼失敗"
            }
            
            let keyBytes = Array(encryptKey.utf8.prefix(32)) // 確保32字節
            let aes = try AES(key: keyBytes, blockMode: CBC(iv: iv_Key), padding: .pkcs7)
            let decryptedBytes = try aes.decrypt(Array(encryptedData))
            decryptedText = String(bytes: decryptedBytes, encoding: .utf8) ?? "解密失敗"
        } catch {
            decryptedText = "解密錯誤: \(error.localizedDescription)"
        }
        return decryptedText
    }
}
