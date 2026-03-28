//
//  AudioManager.swift
//  LipReading
//
//  Created by Enoch on 2/19/26.
//

import AVFoundation

class AudioManager: NSObject, ObservableObject {
  private var player: AVPlayer?
  private var timeObserverToken: Any?
  
  func play(audioName: String) {
    stop()
    
    guard let audioURL = Bundle.main.url(forResource: audioName, withExtension: "mp3") else {
      print("❌ Audio file not found: \(audioName).mp3")
      return
    }
    
    let playerItem = AVPlayerItem(url: audioURL)
    player = AVPlayer(playerItem: playerItem)
    
    player?.volume = 0.05
    
    do {
      let audioSession = AVAudioSession.sharedInstance()
      try audioSession.setCategory(.playback, options: .duckOthers)
      try audioSession.setActive(true)
    } catch {
      print("⚠️ Audio session setup failed: \(error)")
    }
    
    player?.play()
  }
  
  func stop() {
    if let player = player {
      player.pause()
      player.seek(to: CMTime.zero)
    }
  }
  
  deinit {
    stop()
    if let timeObserverToken = timeObserverToken {
      player?.removeTimeObserver(timeObserverToken)
    }
  }
}
