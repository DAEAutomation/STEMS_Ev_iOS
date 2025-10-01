//
//  QRCodeScanner.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/9/8.
//

import SwiftUI
import VisionKit

/// 封裝 VisionKit 掃描器
struct DataScannerRepresentable: UIViewControllerRepresentable {
    var onRecognize: (String?) -> Void
    @Binding var isScanning: Bool
    
    func makeUIViewController(context: Context) -> DataScannerViewController {
        let vc = DataScannerViewController(
            recognizedDataTypes: [.barcode(symbologies: [.qr])],
            qualityLevel: .balanced,
            recognizesMultipleItems: false,
            isHighFrameRateTrackingEnabled: true,
            isHighlightingEnabled: true
        )
        vc.delegate = context.coordinator
        return vc
    }
    
    func updateUIViewController(_ vc: DataScannerViewController, context: Context) {
        if isScanning {
            if !vc.isScanning {
                do {
                    try vc.startScanning()
                    print("🟢 掃描已啟動")
                } catch {
                    print("❌ 啟動掃描失敗: \(error)")
                }
            }
        } else {
            if vc.isScanning {
                vc.stopScanning()
                print("🔴 掃描已停止")
            }
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)  // 傳遞整個 parent
    }
    
    final class Coordinator: NSObject, DataScannerViewControllerDelegate {
        var parent: DataScannerRepresentable
        
        init(parent: DataScannerRepresentable) {
            self.parent = parent
        }
        
        func dataScanner(_ dataScanner: DataScannerViewController,
                         didAdd addedItems: [RecognizedItem],
                         allItems: [RecognizedItem]) {
            guard let item = addedItems.first else { return }
            if case let .barcode(barcode) = item,
               let value = barcode.payloadStringValue {
                parent.onRecognize(value)
                // 掃描成功後停止
                parent.isScanning = false
            }
        }
    }
}
