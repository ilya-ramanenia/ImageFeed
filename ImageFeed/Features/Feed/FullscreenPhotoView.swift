//
//  FullscreenPhotoView.swift
//  ImageFeed
//
//  Created by ilya Ramanenia on 26/08/2026.
//

import NukeUI
import SwiftUI
import UIKit

private let fullscreenSpinnerDelay = Duration.milliseconds(800)

struct FullscreenPhotoView: View {
    let item: MediaItem
    @State private var showSpinner = false
    @State private var loadID = 0

    var body: some View {
        LazyImage(request: ImageRequests.fullscreen(item), transaction: Transaction(animation: .easeOut(duration: 0.25))) { state in
            ZStack {
                // cell bitmap, already in memory — large2x fades in on top
                if let preview = ImageRequests.cachedGridImage(item) {
                    Image(uiImage: preview).resizable().scaledToFit()
                }
                if let image = state.image {
                    image.resizable().scaledToFit()
                } else if showSpinner {
                    ProgressView()
                        .tint(.white)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
            .onTapGesture {
                guard state.image == nil else { return }
                loadID += 1
            }
        }
        .id(loadID)
        .background(Color.black)
        .task(id: loadID) {
            showSpinner = false
            try? await Task.sleep(for: fullscreenSpinnerDelay)
            guard !Task.isCancelled else { return }
            showSpinner = true
        }
        .overlay(alignment: .bottom) {
            if !item.alt.isEmpty {
                Text(item.alt)
                    .font(.caption)
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(.black.opacity(0.45))
            }
        }
        .toolbarBackground(.hidden, for: .navigationBar)
    }
}
