//
//  GameModeSelectionView.swift
//  LipReading
//
//  Created by Enoch on 2/19/26.
//

import SwiftUI

struct GameModeSelectionView: View {
  @StateObject private var gameSession: GameSession
  @State private var selectedDifficulty: GameDifficulty = .easy
  @State private var navigateToGame = false
  @State private var statistics: GameStatistics
  
  init(phrases: [Phrase]) {
    _gameSession = StateObject(wrappedValue: GameSession(phrases: phrases))
    _statistics = State(initialValue: GameSession.loadStatistics())
  }
  
  var body: some View {
    ZStack {
      GradientBG()
      
      VStack(spacing: 0) {
        VStack(spacing: 12) {
          Text("🎮 Lip Reading Challenge")
            .font(.title2.bold())
            .foregroundColor(.white)
          
          Text("Choose your difficulty")
            .font(.subheadline)
            .foregroundColor(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
        
        VStack(spacing: 24) {
          QuickStatsPreview(statistics: statistics)
          .padding(.horizontal, 24)
          
          DifficultySelector(selectedDifficulty: $selectedDifficulty, statistics: statistics)
            .padding(.horizontal, 24)
          
          Spacer(minLength: 40)
        }
        .padding(.vertical, 24)
      }
      
      NavigationLink(
        destination: GamePlayView(gameSession: gameSession),
        isActive: $navigateToGame
      ) {
        EmptyView()
      }
      
      VStack {
        Spacer()
        
        Button(action: startGame) {
          HStack {
            Image(systemName: "play.fill")
            Text("Start Game")
              .font(.headline)
          }
          .foregroundColor(.white)
          .frame(maxWidth: .infinity)
          .padding(.vertical, 16)
          .background(
            LinearGradient(
              gradient: Gradient(colors: [Color.blue, Color.cyan]),
              startPoint: .topLeading,
              endPoint: .bottomTrailing
            )
          )
          .cornerRadius(14)
          .shadow(color: .blue.opacity(0.4), radius: 10)
        }
        .padding(24)
      }
    }
    .navigationBarTitleDisplayMode(.inline)
    .onAppear {
      statistics = GameSession.loadStatistics()
    }
  }
  
  
  private func startGame() {
    gameSession.currentDifficulty = selectedDifficulty
    navigateToGame = true
  }
}

struct QuickStatsPreview: View {
  let statistics: GameStatistics
  
  var body: some View {
    HStack(spacing: 16) {
      StatPreviewItem(
        icon: "star.fill",
        value: "\(statistics.bestScore)",
        label: "Best",
        color: .yellow
      )
      
      Divider()
        .background(Color.white.opacity(0.3))
        .frame(height: 40)
      
      StatPreviewItem(
        icon: "gamecontroller.fill",
        value: "\(statistics.totalGamesPlayed)",
        label: "Games",
        color: .cyan
      )
      
      Divider()
        .background(Color.white.opacity(0.3))
        .frame(height: 40)
      
      StatPreviewItem(
        icon: "target",
        value: String(format: "%.0f%%", statistics.accuracy),
        label: "Accuracy",
        color: .green
      )
    }
    .padding(40)
    .background(
      RoundedRectangle(cornerRadius: 16)
        .fill(Color.white.opacity(0.1))
        .overlay(
          RoundedRectangle(cornerRadius: 16)
            .stroke(Color.white.opacity(0.2), lineWidth: 1)
        )
    )
  }
}

struct StatPreviewItem: View {
  let icon: String
  let value: String
  let label: String
  let color: Color
  
  var body: some View {
    VStack(spacing: 8) {
      Image(systemName: icon)
        .font(.title3)
        .foregroundColor(color)
      
      Text(value)
        .font(.title3)
        .fontWeight(.bold)
        .foregroundColor(.white)
      
      Text(label)
        .font(.caption2)
        .foregroundColor(.white.opacity(0.7))
    }
    .frame(maxWidth: .infinity)
  }
}

struct DifficultySelector: View {
  @Binding var selectedDifficulty: GameDifficulty
  let statistics: GameStatistics
  
  let columns = [
    GridItem(.flexible(), spacing: 30),
    GridItem(.flexible(), spacing: 30)
  ]
  
  var body: some View {
    LazyVGrid(columns: columns, spacing: 30) {
      ForEach(GameDifficulty.allCases, id: \.displayName) { difficulty in
        DifficultyCard(
          difficulty: difficulty,
          isSelected: selectedDifficulty.displayName == difficulty.displayName,
          completedCount: completedCount(for: difficulty)
        )
        .onTapGesture {
          withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            selectedDifficulty = difficulty
          }
        }
      }
    }
  }
  
  private func completedCount(for difficulty: GameDifficulty) -> Int {
    switch difficulty {
    case .easy: return statistics.easyCompleted
    case .normal: return statistics.normalCompleted
    case .hard: return statistics.hardCompleted
    case .extreme: return statistics.extremeCompleted
    }
  }
}

struct DifficultyCard: View {
  let difficulty: GameDifficulty
  let isSelected: Bool
  let completedCount: Int
  
  var body: some View {
    VStack(spacing: 16) {
      HStack(spacing: 3) {
        ForEach(0..<starCount(for: difficulty), id: \.self) { _ in
          Image(systemName: "star.fill")
            .font(.system(size: 20))
            .foregroundColor(.yellow)
        }
      }
      
      Text(difficulty.displayName)
        .font(.title3.bold())
        .foregroundColor(.white)
      
      Text("3 questions")
        .font(.caption)
        .foregroundColor(.white.opacity(0.7))
      
      HStack(spacing: 4) {
        Image(systemName: "checkmark.circle.fill")
          .font(.caption2)
        
        if completedCount > 0 {
          Text("Completed ×\(completedCount)")
            .font(.caption2)
            .fontWeight(.semibold)
        } else {
          Text("Not Completed")
            .font(.caption2)
            .fontWeight(.semibold)
        }
      }
      .foregroundColor(completedCount > 0 ? difficulty.color : .gray)
      .padding(.horizontal, 10)
      .padding(.vertical, 4)
      .background(Color.white
        .opacity(completedCount > 0 ? 1 : 0.1))
      .cornerRadius(8)
      
      Spacer()
      
      if isSelected {
        Image(systemName: "checkmark.circle.fill")
          .font(.system(size: 35))
          .foregroundColor(difficulty.color)
      } else {
        Circle()
          .stroke(Color.white.opacity(0.3), lineWidth: 2)
          .frame(width: 34, height: 34)
          .padding(6)
      }
    }
    .frame(maxWidth: .infinity)
    .padding(50)
    .background(
      isSelected ?
      LinearGradient(
        gradient: Gradient(colors: [difficulty.color.opacity(0.2), difficulty.color.opacity(0.1)]),
        startPoint: .topLeading,
        endPoint: .bottomTrailing
      ) :
      LinearGradient(
        gradient: Gradient(colors: [Color.white.opacity(0.06), Color.white.opacity(0.03)]),
        startPoint: .topLeading,
        endPoint: .bottomTrailing
      )
    )
    .cornerRadius(16)
    .overlay(
      RoundedRectangle(cornerRadius: 16)
        .stroke(
          isSelected ? difficulty.color : Color.white.opacity(0.2),
          lineWidth: isSelected ? 3 : 1
        )
    )
    .shadow(color: isSelected ? difficulty.color.opacity(0.3) : Color.black.opacity(0.2), radius: 8)
  }
  
  private func starCount(for difficulty: GameDifficulty) -> Int {
    switch difficulty {
    case .easy: return 1
    case .normal: return 2
    case .hard: return 3
    case .extreme: return 4
    }
  }
}
