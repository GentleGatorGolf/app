//
//  TransformableVideoView.swift
//  GGG-GOLF
//
//  Created by Hoyt Hicks on 12/16/25.
//

import SwiftUI
import AVKit

// A clean, simple player that just renders the AVPlayerLayer.
// We handle all gestures in SwiftUI (VideoAlignmentView) instead.
struct TransformableVideoView: UIViewRepresentable {
    let player: AVPlayer
    
    func makeUIView(context: Context) -> VideoContainerView {
        let view = VideoContainerView()
        view.playerLayer.player = player
        view.playerLayer.videoGravity = .resizeAspect // Maintains aspect ratio
        return view
    }
    
    func updateUIView(_ uiView: VideoContainerView, context: Context) {
        // No updates needed here; SwiftUI modifiers handles the transform/frame
    }
    
    // Helper class to hold the layer
    class VideoContainerView: UIView {
        let playerLayer = AVPlayerLayer()

        override init(frame: CGRect) {
            super.init(frame: frame)
            self.layer.addSublayer(playerLayer)
        }
        
        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }
        
        override func layoutSubviews() {
            super.layoutSubviews()
            // Ensure the video layer always fills this view's frame
            playerLayer.frame = bounds
        }
    }
}
