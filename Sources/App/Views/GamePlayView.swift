//
//  GamePlayView.swift
//  LipReading
//
//  Created by Enoch on 2/19/26.
//

import SwiftUI

struct GamePlayView: View {
  @ObservedObject var gameSession: GameSession
  @StateObject private var audioManager = AudioManager()
  @State private var navigateToResult = false
  @State private var playCount: Int = 0
  
  var body: some View {
    ZStack {
      GradientBG()
      
      VStack(spacing: 20) {
        if !gameSession.phrases.isEmpty && gameSession.currentQuestionIndex < gameSession.phrases.count {
          let currentPhrase = gameSession.phrases[gameSession.currentQuestionIndex]
          
          GameGIFView(
            gifName: currentPhrase.gifName,
            audioManager: audioManager,
            audioName: currentPhrase.audioName,
            playCount: $playCount
          )
          .padding(16)
          .background(
            LinearGradient(
              gradient: Gradient(colors: [Color.white.opacity(0.1), Color.white.opacity(0.05)]),
              startPoint: .topLeading,
              endPoint: .bottomTrailing
            )
          )
          .cornerRadius(20)
          .shadow(color: .black.opacity(0.08), radius: 10)
          .padding(.horizontal, 24)
          .id(currentPhrase.id)
          
          MultipleChoiceAnswerView(
            gameSession: gameSession,
            currentPhrase: currentPhrase,
            currentQuestionIndex: gameSession.currentQuestionIndex,
            playCount: $playCount,
            onDifficultyComplete: {
              navigateToResult = true
            }
          )
          .padding(.horizontal, 24)
          .id(currentPhrase.id)
          
          Spacer()
        } else {
          Text("Cannot bring up the question.")
            .foregroundColor(.red)
            .padding()
        }
      }
      .padding(.top, 40)
      
      NavigationLink(
        destination: GameResultView(gameSession: gameSession),
        isActive: $navigateToResult
      ) {
        EmptyView()
      }
    }
    .navigationBarTitleDisplayMode(.inline)
    .toolbar {
      ToolbarItem(placement: .principal) {
        NavProgressBar(gameSession: gameSession)
      }
    }
    .onAppear {
      gameSession.startCurrentDifficulty()
      playCount = 0
    }
    .onDisappear {
      audioManager.stop()
    }
    .onChange(of: gameSession.currentQuestionIndex) { newIndex in
      playCount = 0
    }
  }
}

struct NavProgressBar: View {
  @ObservedObject var gameSession: GameSession
  
  var progressPercentage: Double {
    gameSession.phrases.count > 0 ?
      Double(gameSession.currentQuestionIndex) / Double(gameSession.phrases.count) : 0
  }
  
  var body: some View {
    VStack(spacing: 4) {
      HStack(spacing: 12) {
        HStack(spacing: 4) {
          Image(systemName: "star.fill")
            .font(.system(size: 18))
            .foregroundColor(.yellow)
          Text("\(gameSession.totalScore)")
            .font(.system(size: 18, weight: .bold))
            .foregroundColor(DS.Color.textPrimary)
        }
        
        Spacer()
        
        Text("\(gameSession.currentQuestionIndex + 1) / \(gameSession.phrases.count)")
          .font(.system(size: 18, weight: .semibold))
          .foregroundColor(DS.Color.textSecondary)
        
        Spacer()
        
        Text(gameSession.currentDifficulty.displayName)
          .font(.system(size: 18, weight: .bold))
          .foregroundColor(gameSession.currentDifficulty.color)
      }
      
      GeometryReader { geometry in
        ZStack(alignment: .leading) {
          RoundedRectangle(cornerRadius: 2)
            .fill(Color.gray.opacity(0.2))
            .frame(height: 8)
          
          RoundedRectangle(cornerRadius: 2)
            .fill(
              LinearGradient(
                gradient: Gradient(colors: [
                  gameSession.currentDifficulty.color,
                  gameSession.currentDifficulty.color.opacity(0.7)
                ]),
                startPoint: .leading,
                endPoint: .trailing
              )
            )
            .frame(width: geometry.size.width * progressPercentage, height: 8)
            .animation(.spring(response: 0.5, dampingFraction: 0.8), value: progressPercentage)
        }
      }
      .frame(height: 4)
    }
    .frame(width: UIScreen.main.bounds.width - 100)
    .padding(.leading, 10)
    .padding(.vertical, 4)
  }
}

struct MultipleChoiceAnswerView: View {
  @ObservedObject var gameSession: GameSession
  let currentPhrase: Phrase
  let currentQuestionIndex: Int
  @Binding var playCount: Int
  var onDifficultyComplete: () -> Void = {}
  
  @State private var selectedAnswer: String? = nil
  @State private var shuffledChoices: [String] = []
  @State private var isAnswered = false
  @State private var selectedScore: ScoreRating = .zero
  @State private var showPlayFirstAlert = false
  
  var body: some View {
    VStack(spacing: 16) {
      HStack {
        Image(systemName: "checkmark.circle")
          .foregroundColor(.blue)
        Text("Choose the correct answer")
          .font(.subheadline)
          .fontWeight(.semibold)
          .foregroundColor(DS.Color.textPrimary)
        Spacer()
      }
      
      VStack(spacing: 12) {
        ForEach(shuffledChoices.indices, id: \.self) { index in
          ChoiceButtonImproved(
            choice: shuffledChoices[index],
            isSelected: selectedAnswer == shuffledChoices[index],
            isCorrect: isAnswered && shuffledChoices[index] == currentPhrase.text,
            isIncorrect: isAnswered && selectedAnswer == shuffledChoices[index] && shuffledChoices[index] != currentPhrase.text,
            isDisabled: isAnswered,
            showScore: isAnswered,
            score: isAnswered && shuffledChoices[index] == currentPhrase.text ? selectedScore : .zero
          )
          .onTapGesture {
            
            if playCount == 0 {
              showPlayFirstAlert = true
            } else if !isAnswered {
              selectedAnswer = shuffledChoices[index]
              submitAnswer()
            }
          }
        }
      }
    }
    .padding(20)
    .background(
      LinearGradient(
        gradient: Gradient(colors: [Color.white.opacity(0.1), Color.white.opacity(0.05)]),
        startPoint: .topLeading,
        endPoint: .bottomTrailing
      )
    )
    .cornerRadius(20)
    .shadow(color: .black.opacity(0.08), radius: 10)
    .alert("Watch First!", isPresented: $showPlayFirstAlert) {
          Button("OK", role: .cancel) {}
    } message: {
      Text("Please watch the video before selecting an answer.")
    }
    .onAppear {
      generateChoices()
    }
    .onChange(of: currentPhrase.id) { _ in
      selectedAnswer = nil
      isAnswered = false
      selectedScore = .zero
      playCount = 0
      generateChoices()
    }
  }
  
  private func generateChoices() {
    shuffledChoices = currentPhrase.choices.shuffled()
  }
  
  private func submitAnswer() {
    isAnswered = true
    
    let isCorrect = selectedAnswer == currentPhrase.text
    if isCorrect {
      selectedScore = calculateScoreByPlayCount(playCount)
    } else {
      selectedScore = .zero
    }
    
    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
      gameSession.submitAnswer(selectedAnswer ?? "", playCount: playCount)
      
      if gameSession.isDifficultyCompleted {
        onDifficultyComplete()
      }
    }
  }
  
  private func calculateScoreByPlayCount(_ count: Int) -> ScoreRating {
    switch count {
    case 0: return .perfect
    case 1: return .perfect
    case 2: return .high
    case 3: return .medium
    default: return .low
    }
  }
}

struct ChoiceButtonImproved: View {
  let choice: String
  let isSelected: Bool
  let isCorrect: Bool
  let isIncorrect: Bool
  let isDisabled: Bool
  let showScore: Bool
  let score: ScoreRating
  
  var backgroundColor: Color {
    if isCorrect {
      return Color.green.opacity(0.15)
    } else if isIncorrect {
      return Color.red.opacity(0.15)
    } else if isSelected {
      return Color.blue.opacity(0.15)
    } else {
      return Color.white.opacity(0.1)
    }
  }
  
  var borderColor: Color {
    if isCorrect {
      return .green
    } else if isIncorrect {
      return .red
    } else if isSelected {
      return .blue
    } else {
      return .white.opacity(0.2)
    }
  }
  
  var body: some View {
    HStack(spacing: 14) {
      ZStack {
        Circle()
          .fill(backgroundColor)
          .frame(width: 32, height: 32)
        
        if isCorrect {
          Image(systemName: "checkmark")
            .font(.system(size: 16, weight: .bold))
            .foregroundColor(.green)
        } else if isIncorrect {
          Image(systemName: "xmark")
            .font(.system(size: 16, weight: .bold))
            .foregroundColor(.red)
        } else {
          Circle()
            .stroke(borderColor, lineWidth: 2)
            .frame(width: 20, height: 20)
        }
      }
      
      Text(choice)
        .font(.body)
        .fontWeight(isSelected ? .semibold : .regular)
        .foregroundColor(DS.Color.textPrimary)
        .lineLimit(3)
        .multilineTextAlignment(.leading)
      
      Spacer()
      
      if isCorrect && score != .zero {
        HStack(spacing: 4) {
          Image(systemName: "star.fill")
            .font(.caption)
          Text("+\(score.rawValue)")
            .font(.caption)
            .fontWeight(.bold)
        }
        .foregroundColor(.yellow)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
          Capsule()
            .fill(Color.yellow.opacity(0.2))
        )
      }
    }
    .padding(16)
    .background(backgroundColor)
    .cornerRadius(14)
    .overlay(
      RoundedRectangle(cornerRadius: 14)
        .stroke(borderColor, lineWidth: isCorrect || isIncorrect ? 2 : 1)
    )
    .opacity(isDisabled && !isSelected && !isCorrect ? 0.5 : 1.0)
    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: showScore)
  }
}
