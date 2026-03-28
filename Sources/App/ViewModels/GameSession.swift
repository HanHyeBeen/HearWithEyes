//
//  GameSession.swift
//  LipReading
//
//  Created by Enoch on 2/19/26.
//

import Foundation
import Observation

struct GameStatistics: Codable {
  var totalGamesPlayed: Int = 0
  var totalScore: Int = 0
  var bestScore: Int = 0
  var totalCorrect: Int = 0
  var totalQuestions: Int = 0
  
  var accuracy: Double {
    totalQuestions > 0 ? Double(totalCorrect) / Double(totalQuestions) * 100 : 0
  }
  
  var easyCompleted: Int = 0
  var normalCompleted: Int = 0
  var hardCompleted: Int = 0
  var extremeCompleted: Int = 0
}

@MainActor
class GameSession: ObservableObject {
  @Published var difficultyProgresses: [DifficultyProgress] = GameDifficulty.allCases.map { DifficultyProgress(difficulty: $0) }
  @Published var currentDifficulty: GameDifficulty = .easy
  @Published var phrases: [Phrase] = []
  @Published var allPhrases: [Phrase] = []
  @Published var currentQuestionIndex: Int = 0
  @Published var totalScore: Int = 0
  @Published var remainingTime: Double? = nil
  @Published var isGameOver: Bool = false
  @Published var isDifficultyCompleted: Bool = false
  @Published var isGameSequenceCompleted: Bool = false
  @Published var currentResults: [GameResult] = []
  
  @Published var statistics: GameStatistics
  
  private var questionStartTime = Date()
  
  init(phrases: [Phrase]) {
    self.allPhrases = phrases
    self.phrases = []
    
    self.statistics = Self.loadStatistics()
  }
  
  var currentProgress: DifficultyProgress? {
    difficultyProgresses.first { $0.difficulty == currentDifficulty }
  }
  
  func startCurrentDifficulty() {
    let difficultyPhrasesForCurrentLevel = allPhrases.filter { phrase in
      return phrase.difficulty == currentDifficulty
    }
    
    self.phrases = difficultyPhrasesForCurrentLevel.shuffled()
    
    currentQuestionIndex = 0
    currentResults = []
    isGameOver = false
    isDifficultyCompleted = false
    
    if let index = difficultyProgresses.firstIndex(where: { $0.difficulty == currentDifficulty }) {
      difficultyProgresses[index].attemptCount += 1
    }
  }
  
  private func calculateScoreByPlayCount(_ playCount: Int, isCorrect: Bool) -> ScoreRating {
    guard isCorrect else { return .zero }
    
    switch playCount {
    case 0...1: return .perfect
    case 2: return .high
    case 3: return .medium
    default: return .low
    }
  }
  
  func submitAnswer(_ answer: String, playCount: Int = 0, isTimeout: Bool = false) {
    guard !phrases.isEmpty && currentQuestionIndex < phrases.count else {
      print("❌ Error: phrases empty or index out of range")
      return
    }
    
    let currentPhrase = phrases[currentQuestionIndex]
    
    let isCorrect = !isTimeout && answer.lowercased().trimmingCharacters(in: .whitespaces) ==
                   currentPhrase.text.lowercased().trimmingCharacters(in: .whitespaces)
    
    let score = calculateScoreByPlayCount(playCount, isCorrect: isCorrect)
    
    totalScore += score.rawValue
    
    let result = GameResult(
      phrase: currentPhrase,
      isCorrect: isCorrect,
      stars: score,
      responseTime: 0,
      userAnswer: answer,
      difficulty: currentDifficulty,
      gameMode: .multipleChoice
    )
    currentResults.append(result)
    
    if let index = difficultyProgresses.firstIndex(where: { $0.difficulty == currentDifficulty }) {
      difficultyProgresses[index].results.append(result)
      
      if score.rawValue > difficultyProgresses[index].highestStars.rawValue {
        difficultyProgresses[index].highestStars = score
      }
    }
    
    moveToNextQuestion()
  }
  
  private func moveToNextQuestion() {
    if currentQuestionIndex < phrases.count - 1 {
      currentQuestionIndex += 1
    } else {
      completeDifficulty()
    }
  }
  
  private func completeDifficulty() {
    isDifficultyCompleted = true
    updateStatistics()
    
    if currentDifficulty == .extreme {
      isGameSequenceCompleted = true
    }
  }
  
  private func updateStatistics() {
    statistics.totalGamesPlayed += 1
    statistics.totalScore += totalScore
    
    if totalScore > statistics.bestScore {
      statistics.bestScore = totalScore
    }
    
    let correctCount = currentResults.filter { $0.isCorrect }.count
    statistics.totalCorrect += correctCount
    statistics.totalQuestions += currentResults.count
    
    switch currentDifficulty {
    case .easy:
      statistics.easyCompleted += 1
    case .normal:
      statistics.normalCompleted += 1
    case .hard:
      statistics.hardCompleted += 1
    case .extreme:
      statistics.extremeCompleted += 1
    }
    
    Self.saveStatistics(statistics)
    NotificationCenter.default.post(name: .statisticsDidUpdate, object: nil)
  }
  
  func proceedToNextDifficulty() {
    if let nextDifficulty = GameDifficulty(rawValue: currentDifficulty.rawValue + 1) {
      currentDifficulty = nextDifficulty
      totalScore = 0
      currentResults = []
      startCurrentDifficulty()
    } else {
      isGameSequenceCompleted = true
    }
  }
  
  func retryCurrentDifficulty() {
    totalScore = 0
    currentResults = []
    startCurrentDifficulty()
  }
  
  func resetEntireGame() {
    difficultyProgresses = GameDifficulty.allCases.map { DifficultyProgress(difficulty: $0) }
    currentDifficulty = .easy
    currentQuestionIndex = 0
    totalScore = 0
    remainingTime = nil
    isGameOver = false
    isDifficultyCompleted = false
    isGameSequenceCompleted = false
    currentResults = []
  }
  
  private static let statisticsKey = "GameStatistics"
  
  static func saveStatistics(_ stats: GameStatistics) {
    if let encoded = try? JSONEncoder().encode(stats) {
      UserDefaults.standard.set(encoded, forKey: statisticsKey)
      print("💾 Statistics saved: \(stats)")
    }
  }
  
  static func loadStatistics() -> GameStatistics {
    if let data = UserDefaults.standard.data(forKey: statisticsKey),
       let stats = try? JSONDecoder().decode(GameStatistics.self, from: data) {
      print("📂 Statistics loaded: \(stats)")
      return stats
    }
    print("📂 New statistics created")
    return GameStatistics()
  }
  
  static func resetStatistics() {
    UserDefaults.standard.removeObject(forKey: statisticsKey)
    print("🗑️ Statistics reset")
  }
}

extension Notification.Name {
  static let statisticsDidUpdate = Notification.Name("statisticsDidUpdate")
}
