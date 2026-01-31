import SwiftUI

struct ContentView: View {
    @StateObject var manager = VideoSelectionManager()
    
    var body: some View {
        NavigationView {
            VStack {
                if manager.bothVideosSelected {
                    // MARK: - Go to Editing View
                    NavigationLink(destination: VideoAlignmentView(manager: manager)) {
                        Text("Edit & Synchronize Videos")
                    }
                    .padding()
                } else {
                    // MARK: - Video Selection Buttons
                    Text("Select Two Videos")
                        .font(.title2)
                        .padding(.bottom, 20)
                    
                    // Button for Video 1
                    Button(manager.videoURL1 == nil ? "Select Video 1" : "Video 1 Selected") {
                        manager.isPickingVideo1 = true
                    }
                    .buttonStyle(.bordered)
                    .tint(.blue)
                    .sheet(isPresented: $manager.isPickingVideo1) {
                        PHVideoPicker(isPresented: $manager.isPickingVideo1, manager: manager, isFirstVideo: true)
                    }

                    // Button for Video 2
                    Button(manager.videoURL2 == nil ? "Select Video 2" : "Video 2 Selected") {
                        manager.isPickingVideo2 = true
                    }
                    .buttonStyle(.bordered)
                    .tint(.purple)
                    .sheet(isPresented: $manager.isPickingVideo2) {
                        PHVideoPicker(isPresented: $manager.isPickingVideo2, manager: manager, isFirstVideo: false)
                    }
                }
            }
            .navigationTitle("Video Aligner")
        }
    }
}

#Preview {
    ContentView()
}
