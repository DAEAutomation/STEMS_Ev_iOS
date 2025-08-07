//
//  KeyboardObserver.swift
//  STEMS_EV
//
//  Created by DAE Charles   on 2025/8/6.
//

import SwiftUI
import Combine

class KeyboardObserver: ObservableObject {
    @Published var keyboardHeight: CGFloat = 0

    private var showObserver: Any?
    private var hideObserver: Any?

    init() {
        showObserver = NotificationCenter.default.addObserver(
            forName: UIResponder.keyboardWillShowNotification,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            if let frame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect {
                self?.keyboardHeight = frame.height
            }
        }

        hideObserver = NotificationCenter.default.addObserver(
            forName: UIResponder.keyboardWillHideNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.keyboardHeight = 0
        }
    }

    deinit {
        if let observer = showObserver {
            NotificationCenter.default.removeObserver(observer)
        }
        if let observer = hideObserver {
            NotificationCenter.default.removeObserver(observer)
        }
    }
}
