//
//  GIFImage.swift
//  LipReading
//
//  Created by Enoch on 2/19/26.
//

import SwiftUI
import UIKit
import ImageIO
import UniformTypeIdentifiers

struct GIFImage: UIViewRepresentable {
  let gifName: String
  var isPlaying: Bool
  var onDurationCalculated: ((Double) -> Void)?
  
  func makeUIView(context: Context) -> UIImageView {
    let imageView = UIImageView()
    imageView.contentMode = .scaleAspectFit
    imageView.clipsToBounds = true
    loadGIF(into: imageView, context: context)
    return imageView
  }
  
  func updateUIView(_ uiView: UIImageView, context: Context) {
    if isPlaying {
      DispatchQueue.main.async {
        uiView.startAnimating()
      }
    } else {
      DispatchQueue.main.async {
        uiView.stopAnimating()
        if let images = uiView.animationImages, !images.isEmpty {
          uiView.image = images.first
        }
      }
    }
  }
  
  private func loadGIF(into imageView: UIImageView, context: Context) {
    guard let gifURL = Bundle.main.url(forResource: gifName, withExtension: "gif") else {
      imageView.image = UIImage(systemName: "person.fill")
      imageView.tintColor = .systemGray3
      print("❌ GIF file not found: \(gifName).gif")
      return
    }
    
    guard let data = try? Data(contentsOf: gifURL) else {
      imageView.image = UIImage(systemName: "exclamationmark.triangle.fill")
      imageView.tintColor = .red
      print("❌ Failed to read GIF file: \(gifName).gif")
      return
    }
    
    guard let source = CGImageSourceCreateWithData(data as CFData, nil) else {
      print("❌ Failed to create CGImageSource: \(gifName).gif")
      return
    }
    
    let frameCount = CGImageSourceGetCount(source)
    var images: [UIImage] = []
    var totalDuration: Double = 0
    
    for i in 0..<frameCount {
      if let cgImage = CGImageSourceCreateImageAtIndex(source, i, nil) {
        images.append(UIImage(cgImage: cgImage))
        
        let properties = CGImageSourceCopyPropertiesAtIndex(source, i, nil) as? [String: Any]
        let gifProperties = properties?[kCGImagePropertyGIFDictionary as String] as? [String: Any]
        
        let delay = gifProperties?[kCGImagePropertyGIFUnclampedDelayTime as String] as? Double
          ?? gifProperties?[kCGImagePropertyGIFDelayTime as String] as? Double
          ?? 0.1
        
        totalDuration += delay
      }
    }
    
    imageView.animationImages = images
    imageView.animationDuration = totalDuration
    imageView.animationRepeatCount = 1
    imageView.image = images.first
    
    onDurationCalculated?(totalDuration)
    print("✅ GIF loaded: \(gifName).gif")
  }
}
