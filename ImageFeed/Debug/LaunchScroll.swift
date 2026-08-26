//
//  LaunchScroll.swift
//  ImageFeed
//
//  Created by ilya Ramanenia on 26/08/2026.
//

#if DEBUG
import SwiftUI
import os

// DEBUG measure: one scroll, same every launch. iOS 18+ (ScrollPosition)
@available(iOS 18.0, *)
enum LaunchScroll {
    private static var didRun = false

    private static let delay = Duration.seconds(3)
    private static let frameMilliseconds = 16
    private static var frameSeconds: CGFloat { CGFloat(frameMilliseconds) / 1000 }
    private static let fingerPointsPerSecond: CGFloat = 4000 // 4000 is where we start having empty hits / grey cells on 15 Pro

    @MainActor
    static func run(position: Binding<ScrollPosition>, items: @escaping () -> [MediaItem]) async {
        let hard = AppConfig.hardSyntheticScroll
        let finger = AppConfig.longFingerScroll
        guard !didRun else { return }
        guard (hard == nil) != (finger == nil) else { return }
        didRun = true
        try? await Task.sleep(for: delay)
        guard !Task.isCancelled else { return }
        if let hold = hard {
            await pinToBottom(for: hold, position: position)
        } else if let hold = finger {
            await drag(for: hold, position: position, items: items)
        }
    }

    @MainActor
    private static func pinToBottom(for hold: TimeInterval, position: Binding<ScrollPosition>) async {
        AppLog.feed.debug("hard synthetic scroll")
        let deadline = Date().addingTimeInterval(hold)
        while Date() < deadline {
            guard !Task.isCancelled else { return }
            scroll(position) { $0.scrollTo(edge: .bottom) }
            try? await Task.sleep(for: .milliseconds(frameMilliseconds))
        }
    }

    @MainActor
    private static func drag(for hold: TimeInterval, position: Binding<ScrollPosition>, items: @escaping () -> [MediaItem]) async {
        AppLog.feed.debug("long finger scroll")
        let deadline = Date().addingTimeInterval(hold)
        let rowHeight = max(AppConfig.gridImageWidth, 1)
        let itemsPerFrame = max(2, Int((fingerPointsPerSecond * frameSeconds / rowHeight * 2).rounded()))
        var index = 0
        while Date() < deadline {
            guard !Task.isCancelled else { return }
            let current = items()
            if current.isEmpty {
                try? await Task.sleep(for: .milliseconds(frameMilliseconds))
                continue
            }
            if index > current.count - 1 {
                index = current.count - 1
            }
            let id = current[index].id
            scroll(position) { $0.scrollTo(id: id, anchor: .top) }
            index += itemsPerFrame
            try? await Task.sleep(for: .milliseconds(frameMilliseconds))
        }
    }

    @MainActor
    private static func scroll(_ position: Binding<ScrollPosition>, _ update: (inout ScrollPosition) -> Void) {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            var next = position.wrappedValue
            update(&next)
            position.wrappedValue = next
        }
    }
}

@available(iOS 18.0, *)
private struct LaunchScrollModifier: ViewModifier {
    let enabled: Bool
    let items: () -> [MediaItem]
    @State private var position = ScrollPosition()

    func body(content: Content) -> some View {
        if enabled {
            content
                .scrollPosition($position)
                .task { await LaunchScroll.run(position: $position, items: items) }
        } else {
            content
        }
    }
}

extension View {
    @ViewBuilder
    func launchScroll(enabled: Bool, items: @escaping () -> [MediaItem]) -> some View {
        if #available(iOS 18.0, *) {
            modifier(LaunchScrollModifier(enabled: enabled, items: items))
        } else {
            self
        }
    }

    @ViewBuilder
    func launchScrollTargets() -> some View {
        if #available(iOS 17.0, *) {
            scrollTargetLayout()
        } else {
            self
        }
    }
}
#endif
