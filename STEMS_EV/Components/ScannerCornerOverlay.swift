//
//  ScannerCornerOverlay.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/9/9.
//

import SwiftUI

struct CornerOverlay: View {
    var lineLengthRatio: CGFloat = 0.15   // 角落線條長度（相對於框寬度的比例）
    var lineWidth: CGFloat = 5
    var color: Color = .green
    
    var body: some View {
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height) // 取正方形
            let lineLength = size * lineLengthRatio
            
            ZStack {
                // 左上
                Path { path in
                    path.move(to: CGPoint(x: 0, y: lineLength))
                    path.addLine(to: .zero)
                    path.addLine(to: CGPoint(x: lineLength, y: 0))
                }
                .stroke(color, lineWidth: lineWidth)
                
                // 右上
                Path { path in
                    path.move(to: CGPoint(x: size - lineLength, y: 0))
                    path.addLine(to: CGPoint(x: size, y: 0))
                    path.addLine(to: CGPoint(x: size, y: lineLength))
                }
                .stroke(color, lineWidth: lineWidth)
                
                // 左下
                Path { path in
                    path.move(to: CGPoint(x: 0, y: size - lineLength))
                    path.addLine(to: CGPoint(x: 0, y: size))
                    path.addLine(to: CGPoint(x: lineLength, y: size))
                }
                .stroke(color, lineWidth: lineWidth)
                
                // 右下
                Path { path in
                    path.move(to: CGPoint(x: size - lineLength, y: size))
                    path.addLine(to: CGPoint(x: size, y: size))
                    path.addLine(to: CGPoint(x: size, y: size - lineLength))
                }
                .stroke(color, lineWidth: lineWidth)
            }
            .frame(width: size, height: size)
            .position(x: geo.size.width / 2, y: geo.size.height / 2) // 置中
        }
        .aspectRatio(1, contentMode: .fit) // 保持正方形
    }
}
