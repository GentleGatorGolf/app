import Foundation
import SwiftUI
import PhotosUI
import AVFoundation
import Combine

class VideoSelectionManager: ObservableObject {
    @Published var videoURL1: URL?
    @Published var videoURL2: URL?
    @Published var isPickingVideo1 = false
    @Published var isPickingVideo2 = false
    
    // A flag to check if both videos are ready to move to the editing view
    var bothVideosSelected: Bool {
        return videoURL1 != nil && videoURL2 != nil
    }
    
    // Function to handle the result from the picker
    func handlePickerResult(_ result: [PHPickerResult], isFirstVideo: Bool) {
        guard let itemProvider = result.first?.itemProvider,
              itemProvider.hasItemConformingToTypeIdentifier(UTType.movie.identifier) else {
            return
        }
        
        // Load the video file
        itemProvider.loadFileRepresentation(forTypeIdentifier: UTType.movie.identifier) { url, error in
            if let error = error {
                print("Error loading video file: \(error.localizedDescription)")
                return
            }
            
            // The URL is usually a temporary file. We need to copy it to a permanent location.
            guard let tempURL = url else { return }
            
            // Create a permanent location in the app's Caches directory
            let fileExtension = tempURL.pathExtension
            let fileName = UUID().uuidString + "." + fileExtension
            let permanentURL = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
            
            do {
                // Copy the file
                if FileManager.default.fileExists(atPath: permanentURL.path) {
                    try FileManager.default.removeItem(at: permanentURL)
                }
                try FileManager.default.copyItem(at: tempURL, to: permanentURL)
                
                // Update the state on the main thread
                DispatchQueue.main.async {
                    if isFirstVideo {
                        self.videoURL1 = permanentURL
                    } else {
                        self.videoURL2 = permanentURL
                    }
                }
            } catch {
                print("Error copying file: \(error.localizedDescription)")
            }
        }
    }
}
