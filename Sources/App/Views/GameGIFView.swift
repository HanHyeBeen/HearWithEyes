//
//  GameGIFView.swift
//  LipReading
//
//  Created by Enoch on 2/23/26.
//

import SwiftUI

struct GameGIFView: View {
  let gifName: String
  let audioManager: AudioManager
  let audioName: String
  @Binding var playCount: Int
  
  @State private var isPlaying = false
  @State private var gifDuration: Double = 0
  
  var body: some View {
    VStack(spacing: 20) {
      GIFImage(
        gifName: gifName,
        isPlaying: isPlaying,
        onDurationCalculated: { duration in
          DispatchQueue.main.async { gifDuration = duration }
        }
      )
      .frame(maxWidth: .infinity)
      .frame(maxHeight: 600)
      .clipped()
      .clipShape(RoundedRectangle(cornerRadius: 16))
      
      Button(action: togglePlay) {
        HStack(spacing: 10) {
          Image(systemName: isPlaying ? "stop.circle.fill" : "play.circle.fill")
            .font(.title3)
          
          Text(isPlaying ? "Stop" : "Play")
            .font(.headline)
            .fontWeight(.semibold)
        }
        .foregroundColor(.white)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
          LinearGradient(
            gradient: Gradient(colors: isPlaying ?
              [Color.red.opacity(0.8), Color.red.opacity(0.5)] : [DS.Color.primary, DS.Color.secondary]
            ),
            startPoint: .leading,
            endPoint: .trailing
          )
        )
        .cornerRadius(14)
        .shadow(color: (isPlaying ? Color.red : Color.indigo).opacity(0.3), radius: 8)
      }
      
      HStack(spacing: 16) {
        HStack(spacing: 6) {
          Image(systemName: "play.circle.fill")
            .font(.caption)
            .foregroundColor(.blue)
          
          Text("Played \(playCount) \(playCount == 1 ? "time" : "times")")
            .font(.caption)
            .fontWeight(.medium)
            .foregroundColor(DS.Color.textSecondary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Color.blue.opacity(0.1))
        .cornerRadius(8)
        
        Spacer()
        
        HStack(spacing: 6) {
          Image(systemName: "star.fill")
            .font(.caption)
            .foregroundColor(scoreColor(for: playCount))
          
          Text(scoreText(for: playCount))
            .font(.caption)
            .fontWeight(.bold)
            .foregroundColor(scoreColor(for: playCount))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(scoreColor(for: playCount).opacity(0.15))
        .cornerRadius(8)
      }
    }
  }
  
  private func togglePlay() {
    if isPlaying {
      audioManager.stop()
      isPlaying = false
    } else {
      isPlaying = true
      playCount += 1
      audioManager.play(audioName: audioName)
      
      let duration = gifDuration > 0 ? gifDuration : 3.0
      DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
        if isPlaying {
          isPlaying = false
          audioManager.stop()
        }
      }
    }
  }
  
  private func scoreText(for count: Int) -> String {
    switch count {
    case 0...1: return "100 pts"
    case 2: return "75 pts"
    case 3: return "50 pts"
    default: return "25 pts"
    }
  }
  
  private func scoreColor(for count: Int) -> Color {
    switch count {
    case 0...1: return .green
    case 2: return .blue
    case 3: return .orange
    default: return .red
    }
  }
}

