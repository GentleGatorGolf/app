//
//  PHVideoPicker.swift
//  GGG-GOLF
//
//  Created by Hoyt Hicks on 12/16/25.
//


import SwiftUI
import PhotosUI

// A wrapper for the UIKit PHPickerViewController
struct PHVideoPicker: UIViewControllerRepresentable {
    @Binding var isPresented: Bool
    @ObservedObject var manager: VideoSelectionManager
    var isFirstVideo: Bool
    
    func makeUIViewController(context: Context) -> PHPickerViewController {
        var configuration = PHPickerConfiguration()
        configuration.filter = .videos // Only show videos
        configuration.selectionLimit = 1 // Only allow selecting one video at a time
        
        let picker = PHPickerViewController(configuration: configuration)
        picker.delegate = context.coordinator
        return picker
    }
    
    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }
    
    class Coordinator: NSObject, PHPickerViewControllerDelegate {
        var parent: PHVideoPicker
        
        init(parent: PHVideoPicker) {
            self.parent = parent
        }
        
        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            // Dismiss the picker
            parent.isPresented = false
            
            // Pass the result to the manager
            parent.manager.handlePickerResult(results, isFirstVideo: parent.isFirstVideo)
        }
    }
}
