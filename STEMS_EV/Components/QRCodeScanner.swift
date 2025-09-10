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
        Task { @MainActor in
            // 啟動掃描（確保權限已經授權）
            if vc.isScanning == false {
                try? vc.startScanning()
            }
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(onRecognize: onRecognize)
    }
    
    final class Coordinator: NSObject, DataScannerViewControllerDelegate {
        var onRecognize: (String?) -> Void
        init(onRecognize: @escaping (String?) -> Void) { self.onRecognize = onRecognize }
        
        func dataScanner(_ dataScanner: DataScannerViewController,
                         didAdd addedItems: [RecognizedItem],
                         allItems: [RecognizedItem]) {
            guard let item = addedItems.first else { return }
            if case let .barcode(barcode) = item,
               let value = barcode.payloadStringValue {
                onRecognize(value)
                // 如果要掃到一次就停掉：
                // try? dataScanner.stopScanning()
            }
        }
    }
}
