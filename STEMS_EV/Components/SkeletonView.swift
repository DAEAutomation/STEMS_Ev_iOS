//
//  SkeletonView.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2026/1/6.
//

import SwiftUI

// MARK: - Shimmer Effect
struct ShimmerEffect: ViewModifier {
    @State private var phase: CGFloat = -1
    var cornerRadius: CGFloat = 8
    
    func body(content: Content) -> some View {
        content
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            .overlay(
                GeometryReader { geometry in
                    RoundedRectangle(cornerRadius: cornerRadius) // 這裡也要有圓角！
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color.clear,
                                    Color.white.opacity(0.15),
                                    Color.clear
                                ]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geometry.size.width * 0.4)
                        .offset(x: geometry.size.width * phase)
                        .blendMode(.lighten) // 加這個讓光束更自然
                }
                .clipShape(RoundedRectangle(cornerRadius: cornerRadius)) // overlay 也要 clip
            )
            .onAppear {
                withAnimation(
                    .linear(duration: 1.5)
                    .repeatForever(autoreverses: false)
                ) {
                    phase = 1.5
                }
            }
    }
}

// MARK: - View Extensions
extension View {
    func shimmer(setCornerRadius:CGFloat) -> some View {
        modifier(ShimmerEffect(cornerRadius: setCornerRadius))
    }
    
    func skeleton(isLoading: Bool) -> some View {
        modifier(SkeletonModifier(isLoading: isLoading))
    }
}

// MARK: - Skeleton Modifier
struct SkeletonModifier: ViewModifier {
    let isLoading: Bool
    var cornerRadius: CGFloat = 8
    func body(content: Content) -> some View {
        content
            .opacity(isLoading ? 0.3 : 1)
            .overlay(
                Group {
                    if isLoading {
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .fill(Color.gray.opacity(0.3))
                            .shimmer(setCornerRadius: cornerRadius)
                    }
                }
            )
    }
}

// MARK: - Skeleton Components
struct SkeletonView: View {
    var height: CGFloat = 20
    var cornerRadius: CGFloat = 8
    
    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius)
            .fill(Color.gray.opacity(0.3))
            .frame(height: height)
            .shimmer(setCornerRadius: cornerRadius)
    }
}

struct SkeletonCircle: View {
    var size: CGFloat = 50
    var cornerRadius: CGFloat = 8
    var body: some View {
        Circle()
            .fill(Color.gray.opacity(0.3))
            .frame(width: size, height: size)
            .shimmer(setCornerRadius: cornerRadius)
    }
}
