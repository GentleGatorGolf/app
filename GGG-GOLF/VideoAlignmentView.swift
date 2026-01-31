//
//  VideoAlignmentView.swift
//  GGG-GOLF
//
//  Created by Hoyt Hicks on 12/16/25.
//

import SwiftUI
import AVKit
import CoreMedia // Required for CMTime and video seeking

struct VideoAlignmentView: View {
    @ObservedObject var manager: VideoSelectionManager
    @State private var opacity: Double = 0.5
    
    // MARK: - Alignment State (Pan/Zoom)
    @State private var currentScale: CGFloat = 1.0
    @State private var finalScale: CGFloat = 1.0
    @State private var currentOffset: CGSize = .zero
    @State private var finalOffset: CGSize = .zero
    
    // MARK: - Playback/Scrubbing State
    @State private var player1: AVPlayer?
    @State private var player2: AVPlayer?
    
    @State private var duration1: Double = 0.0
    @State private var currentTime1: Double = 0.0
    
    @State private var duration2: Double = 0.0
    @State private var currentTime2: Double = 0.0
    
    // Use this state to track if the user is actively dragging the slider
    @State private var isScrubbing = false
    
    var body: some View {
        VStack {
            // MARK: - Video Display Area
            ZStack {
                // Video 1 (Background) - Static
                if let player1 = player1 {
                    TransformableVideoView(player: player1) // Now just rendering the video
                        .aspectRatio(contentMode: .fit)
                        .zIndex(0)
                        .allowsHitTesting(false)
                }
                
                // Video 2 (Foreground) - Pan & Zoomable
                if let player2 = player2 {
                    TransformableVideoView(player: player2)
                        .aspectRatio(contentMode: .fit)
                        .opacity(opacity)
                        .scaleEffect(currentScale)
                        .offset(currentOffset)
                        .contentShape(Rectangle())
                        .gesture(
                            SimultaneousGesture(
                                DragGesture()
                                    .onChanged { value in
                                        currentOffset = CGSize(
                                            width: finalOffset.width + value.translation.width,
                                            height: finalOffset.height + value.translation.height
                                        )
                                    }
                                    .onEnded { _ in
                                        finalOffset = currentOffset
                                    },
                                MagnificationGesture()
                                    .onChanged { value in
                                        currentScale = finalScale * value
                                    }
                                    .onEnded { _ in
                                        finalScale = currentScale
                                    }
                            )
                        )
                        .zIndex(1)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: 400)
            .clipped()
            
            // MARK: - Controls
            
            // 1. Opacity Slider
            VStack(spacing: 5) {
                Text("Overlay Opacity")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Slider(value: $opacity, in: 0.0...1.0)
            }
            .padding(.horizontal)
            .padding(.top, 10)

            // 2. Individual Scrubbing Sliders
            VStack(spacing: 20) {
                // Video 1 Slider
                SliderView(
                    currentTime: $currentTime1,
                    duration: duration1,
                    title: "Background (V1)",
                    player: player1
                )
                
                // Video 2 Slider
                SliderView(
                    currentTime: $currentTime2,
                    duration: duration2,
                    title: "Foreground (V2)",
                    player: player2
                )
            }
            .padding(.vertical)

            // 3. Global Controls
            HStack {
                Button("Synchronize & Play Both") {
                    // Reset to start
                    let syncTime = CMTime(seconds: 0.0, preferredTimescale: 600)
                    player1?.seek(to: syncTime)
                    player2?.seek(to: syncTime)
                    
                    // Update state variables (optional, but good practice)
                    currentTime1 = 0.0
                    currentTime2 = 0.0
                    
                    // Play both
                    player1?.play()
                    player2?.play()
                }
                .buttonStyle(.borderedProminent)
                
                Button("Reset Alignment") {
                    withAnimation {
                        currentScale = 1.0
                        finalScale = 1.0
                        currentOffset = .zero
                        finalOffset = .zero
                    }
                }
                .buttonStyle(.bordered)
            }
            .padding(.bottom)
        }
        .padding()
        .onAppear {
            if let url1 = manager.videoURL1 {
                player1 = AVPlayer(url: url1)
                // Asynchronously load the video duration
                getDuration(player: player1, duration: $duration1)
            }
            if let url2 = manager.videoURL2 {
                player2 = AVPlayer(url: url2)
                getDuration(player: player2, duration: $duration2)
            }
        }
        .onDisappear {
            // Clean up players
            player1?.pause()
            player2?.pause()
        }
    }
    
    // Helper function to load duration asynchronously
    func getDuration(player: AVPlayer?, duration: Binding<Double>) {
        guard let asset = player?.currentItem?.asset else { return }
        
        // Use a Task to safely load the duration from the video asset
        Task {
            do {
                let loadedDuration = try await asset.load(.duration)
                let seconds = CMTimeGetSeconds(loadedDuration)
                
                // Update the state on the main thread
                await MainActor.run {
                    duration.wrappedValue = seconds
                }
            } catch {
                print("Error loading video duration: \(error)")
            }
        }
    }
}

// MARK: - Slider Component
// Custom View for each scrubbing slider
struct SliderView: View {
    @Binding var currentTime: Double
    let duration: Double
    let title: String
    let player: AVPlayer?
    
    var body: some View {
        VStack {
            HStack {
                Text(title)
                Spacer()
                Text("\(currentTime, specifier: "%.2f")s / \(duration, specifier: "%.2f")s")
            }
            
            Slider(value: $currentTime, in: 0...duration, onEditingChanged: { isEditing in
                // Pause playback if it was active when user starts scrubbing
                if isEditing {
                    player?.pause()
                }
                // When dragging ends, the onChange below will ensure the final seek is done.
            })
            // This is crucial: Seek the player whenever the slider value changes
            .onChange(of: currentTime) { time in
                if let player = player {
                    // Use a high timescale (600) for better frame accuracy
                    let targetTime = CMTime(seconds: time, preferredTimescale: 600)
                    player.seek(to: targetTime, toleranceBefore: .zero, toleranceAfter: .zero)
                }
            }
        }
        .padding(.horizontal)
        .disabled(duration == 0.0) // Disable the slider if duration isn't loaded
    }
}
