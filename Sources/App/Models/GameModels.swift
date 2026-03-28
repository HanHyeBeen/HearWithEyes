//
//  GameModels.swift
//  LipReading
//
//  Created by Enoch on 2/19/26.
//

import Foundation
import SwiftUI

enum GameMode {
  case multipleChoice
  case freeInput
  case scoreMode
}

enum GameDifficulty: Int, CaseIterable {
  case easy = 0
  case normal = 1
  case hard = 2
  case extreme = 3
  
  var timeLimit: Double? {
    switch self {
    case .easy: return nil
    case .normal: return 15.0
    case .hard: return 10.0
    case .extreme: return 7.0
    }
  }
  
  var choiceCount: Int {
    switch self {
    case .easy, .normal: return 4
    case .hard: return 3
    case .extreme: return 2
    }
  }
  
  var displayName: String {
    switch self {
    case .easy: return "Easy"
    case .normal: return "Normal"
    case .hard: return "Hard"
    case .extreme: return "Extreme"
    }
  }
  
  var stepNumber: Int {
    self.rawValue + 1
  }
  
  var color: Color {
    switch self {
    case .easy: return .green
    case .normal: return .blue
    case .hard: return .orange
    case .extreme: return .red
    }
  }
  
  var starThreshold: Int {
    switch self {
    case .easy: return 1
    case .normal: return 2
    case .hard: return 3
    case .extreme: return 4
    }
  }
}

enum ScoreRating: Int {
  case zero = 0
  case low = 25
  case medium = 50
  case high = 75
  case perfect = 100
  
  var displayName: String {
    switch self {
    case .zero: return "Failed"
    case .low: return "Low"
    case .medium: return "Medium"
    case .high: return "High"
    case .perfect: return "Perfect"
    }
  }
  
  var emoji: String {
    switch self {
    case .zero: return "❌"
    case .low: return "⭐"
    case .medium: return "⭐⭐"
    case .high: return "⭐⭐⭐"
    case .perfect: return "⭐⭐⭐⭐"
    }
  }
}

enum StarRating: Int {
  case noStar = 0
  case oneStar = 1
  case twoStar = 2
  case threeStar = 3
  case fourStar = 4
  
  var displayName: String {
    switch self {
    case .noStar: return "Failed"
    case .oneStar: return "Poor"
    case .twoStar: return "Fair"
    case .threeStar: return "Good"
    case .fourStar: return "Perfect"
    }
  }
  
  var emoji: String {
    let stars = String(repeating: "⭐", count: self.rawValue)
    return stars.isEmpty ? "❌" : stars
  }
  
  var color: Color {
    switch self {
    case .noStar: return .gray
    case .oneStar: return .yellow
    case .twoStar: return .orange
    case .threeStar: return .green
    case .fourStar: return .blue
    }
  }
}

struct GameResult: Identifiable {
  let id: UUID = UUID()
  let phrase: Phrase
  let isCorrect: Bool
  let stars: ScoreRating
  let responseTime: Double
  let userAnswer: String
  let difficulty: GameDifficulty
  let gameMode: GameMode
}

struct DifficultyProgress: Identifiable {
  let id = UUID()
  let difficulty: GameDifficulty
  var isCompleted: Bool = false
  var highestStars: ScoreRating = .zero
  var attemptCount: Int = 0
  var results: [GameResult] = []
  
  var requiredStars: Int {
    difficulty.starThreshold
  }
  
  var canProceedToNext: Bool {
    highestStars.rawValue >= requiredStars && difficulty != .extreme
  }
}

extension Color {
  init(hex: String) {
    let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
    var int: UInt64 = 0
    Scanner(string: hex).scanHexInt64(&int)
    let a, r, g, b: UInt64
    
    switch hex.count {
    case 3: (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
    case 6: (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
    case 8: (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
    default: (a, r, g, b) = (1, 1, 1, 0)
    }
    
    self.init(.sRGB, red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255, opacity: Double(a) / 255)
  }
  
  static func starColor(for stars: StarRating) -> Color {
    stars.color
  }
}
