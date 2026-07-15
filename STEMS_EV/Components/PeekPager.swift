//
//  PeekPager.swift
//  STEMS_EV
//
//  橫向分頁容器，右側(或左側)會露出相鄰頁的一小段。
//  底層用 UIScrollView 而非 SwiftUI 的 DragGesture，原因有二：
//  1. 放在垂直 ScrollView 裡時，UIScrollView 會自動做方向鎖定，不會把垂直捲動吃掉。
//  2. SwiftUI 的 TabView(.page) 每頁固定等於容器寬度且會裁切，做不出露出相鄰頁的效果。
//

import SwiftUI
import UIKit

struct PeekPager<Content: View>: UIViewRepresentable {

    @Binding var currentPage: Int
    let pageCount: Int
    let pageWidth: CGFloat
    let spacing: CGFloat
    let margin: CGFloat
    let content: Content

    init(currentPage: Binding<Int>,
         pageCount: Int,
         pageWidth: CGFloat,
         spacing: CGFloat,
         margin: CGFloat,
         @ViewBuilder content: () -> Content) {
        self._currentPage = currentPage
        self.pageCount = pageCount
        self.pageWidth = pageWidth
        self.spacing = spacing
        self.margin = margin
        self.content = content()
    }

    // 內容總寬 = 每頁寬 * 頁數 + 頁間距
    private var contentWidth: CGFloat {
        CGFloat(pageCount) * pageWidth + CGFloat(max(pageCount - 1, 0)) * spacing
    }

    func makeUIView(context: Context) -> UIScrollView {
        let scrollView = UIScrollView()
        scrollView.delegate = context.coordinator
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.showsVerticalScrollIndicator = false
        scrollView.alwaysBounceHorizontal = true
        scrollView.alwaysBounceVertical = false
        // .fast 讓放手後迅速停下，配合 willEndDragging 的吸附才不會滑過頭
        scrollView.decelerationRate = .fast
        scrollView.contentInsetAdjustmentBehavior = .never
        // 左右留白讓第一頁靠左、最後一頁靠右時都有相同邊距
        scrollView.contentInset = UIEdgeInsets(top: 0, left: margin, bottom: 0, right: margin)
        scrollView.backgroundColor = .clear

        let host = context.coordinator.host
        host.view.backgroundColor = .clear
        host.view.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(host.view)

        let widthConstraint = host.view.widthAnchor.constraint(equalToConstant: contentWidth)
        context.coordinator.widthConstraint = widthConstraint

        NSLayoutConstraint.activate([
            host.view.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            host.view.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            host.view.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            host.view.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            host.view.heightAnchor.constraint(equalTo: scrollView.frameLayoutGuide.heightAnchor),
            widthConstraint
        ])

        scrollView.contentOffset = CGPoint(x: -margin, y: 0)
        return scrollView
    }

    func updateUIView(_ uiView: UIScrollView, context: Context) {
        context.coordinator.parent = self
        context.coordinator.host.rootView = content
        uiView.contentInset = UIEdgeInsets(top: 0, left: margin, bottom: 0, right: margin)
        if context.coordinator.widthConstraint?.constant != contentWidth {
            context.coordinator.widthConstraint?.constant = contentWidth
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, UIScrollViewDelegate {

        var parent: PeekPager
        let host: UIHostingController<Content>
        var widthConstraint: NSLayoutConstraint?

        init(_ parent: PeekPager) {
            self.parent = parent
            self.host = UIHostingController(rootView: parent.content)
            super.init()
        }

        // 放手時吸附到最近的一頁
        func scrollViewWillEndDragging(_ scrollView: UIScrollView,
                                       withVelocity velocity: CGPoint,
                                       targetContentOffset: UnsafeMutablePointer<CGPoint>) {
            let step = parent.pageWidth + parent.spacing
            guard step > 0, parent.pageCount > 0 else { return }

            let inset = parent.margin
            let current = (scrollView.contentOffset.x + inset) / step

            var page: Int
            if velocity.x > 0.3 {
                // 往左輕滑：下一頁
                page = Int(floor(current)) + 1
            } else if velocity.x < -0.3 {
                // 往右輕滑：上一頁
                page = Int(ceil(current)) - 1
            } else {
                // 幾乎沒有速度：看預測落點離哪一頁近
                page = Int(round((targetContentOffset.pointee.x + inset) / step))
            }
            page = min(max(page, 0), parent.pageCount - 1)

            // 最後一頁吸附後會被 maxOffset 夾住，剛好變成靠右對齊、上一頁從左側露出
            let maxOffset = max(-inset,
                                scrollView.contentSize.width + inset - scrollView.bounds.width)
            let x = min(max(CGFloat(page) * step - inset, -inset), maxOffset)
            targetContentOffset.pointee = CGPoint(x: x, y: 0)

            setPage(page)
        }

        // 沒有慣性(直接放手停住)時也要更新頁碼
        func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
            if !decelerate {
                syncPage(scrollView)
            }
        }

        func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
            syncPage(scrollView)
        }

        private func syncPage(_ scrollView: UIScrollView) {
            let step = parent.pageWidth + parent.spacing
            guard step > 0, parent.pageCount > 0 else { return }
            let page = Int(round((scrollView.contentOffset.x + parent.margin) / step))
            setPage(min(max(page, 0), parent.pageCount - 1))
        }

        private func setPage(_ page: Int) {
            guard parent.currentPage != page else { return }
            // 避開「在 view update 期間改 state」的警告
            DispatchQueue.main.async { [weak self] in
                self?.parent.currentPage = page
            }
        }
    }
}
