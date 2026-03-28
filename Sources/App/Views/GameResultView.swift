//
//  GameResultView.swift
//  LipReading
//
//  Created by Enoch on 2/24/26.
//

import SwiftUI

struct GameResultView: View {
  @ObservedObject var gameSession: GameSession
  @State private var homeButtonPressed = false
  @Environment(\.dismiss) var dismiss
  
  var totalQuestions: Int {
    gameSession.currentResults.count
  }
  
  var correctAnswers: Int {
    gameSession.currentResults.filter { $0.isCorrect }.count
  }
  
  var accuracy: Double {
    totalQuestions > 0 ? Double(correctAnswers) / Double(totalQuestions) * 100 : 0
  }
  
  var body: some View {
    ZStack {
      GradientBG()
      
      VStack(spacing: 0) {
        VStack(spacing: 12) {
          Text("🎉 Level Complete!")
            .font(.system(size: 28, weight: .bold, design: .rounded))
            .foregroundColor(.white)
          
          Text(gameSession.currentDifficulty.displayName)
            .font(.title2.bold())
            .foregroundColor(gameSession.currentDifficulty.color)
        }
        .padding(.vertical, 32)
        .frame(maxWidth: .infinity)
        
        ScrollView {
          VStack(spacing: 24) {
            VStack(spacing: 16) {
              Text("Total Score")
                .font(.headline.bold())
                .foregroundColor(DS.Color.textSecondary)
              
              Text("\(gameSession.totalScore)")
                .font(.system(size: 56, weight: .bold))
                .foregroundColor(.yellow)
              
              Text("Points")
                .font(.subheadline)
                .foregroundColor(DS.Color.textSecondary)
            }
            .frame(maxWidth: .infinity)
            .padding(24)
            .background(DS.Color.cardBg)
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.1), radius: 8)
            .padding(.horizontal, 24)
            .padding(.top, 24)
            
            VStack(spacing: 12) {
              StatRow(
                icon: "checkmark.circle.fill",
                label: "Correct",
                value: "\(correctAnswers)/\(totalQuestions)",
                color: .green
              )
              Divider()
              StatRow(
                icon: "percent",
                label: "Accuracy",
                value: String(format: "%.0f%%", accuracy),
                color: .blue
              )
              Divider()
              StatRow(
                icon: "sum",
                label: "Total Points",
                value: "\(gameSession.totalScore)",
                color: .yellow
              )
            }
            .padding(24)
            .background(DS.Color.cardBg)
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.1), radius: 8)
            .padding(.horizontal, 24)
            
            VStack(spacing: 12) {
              Text("Results")
                .font(.headline.bold())
                .foregroundColor(DS.Color.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
              
              VStack(spacing: 8) {
                ForEach(gameSession.currentResults.indices, id: \.self) { index in
                  HStack(spacing: 12) {
                    Text("\(index + 1)")
                      .font(.caption.bold())
                      .foregroundColor(DS.Color.textSecondary)
                      .frame(width: 24)
                    
                    if gameSession.currentResults[index].isCorrect {
                      Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                    } else {
                      Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.red)
                    }
                    
                    VStack(alignment: .leading, spacing: 2) {
                      Text(gameSession.currentResults[index].phrase.text)
                        .font(.caption.bold())
                        .foregroundColor(DS.Color.textPrimary)
                        .lineLimit(1)
                      
                      Text(gameSession.currentResults[index].userAnswer)
                        .font(.caption)
                        .foregroundColor(DS.Color.textSecondary)
                        .lineLimit(1)
                    }
                    
                    Spacer()
                    
                    if gameSession.currentResults[index].isCorrect {
                      Text("+\(gameSession.currentResults[index].stars.rawValue)")
                        .font(.caption.bold())
                        .foregroundColor(.yellow)
                    } else {
                      Text("0")
                        .font(.caption.bold())
                        .foregroundColor(.gray)
                    }
                  }
                  .padding(12)
                  .background(
                    gameSession.currentResults[index].isCorrect
                      ? Color.green.opacity(0.1)
                      : Color.red.opacity(0.1)
                  )
                  .background(Color.white.opacity(0.05))
                  .cornerRadius(8)
                }
              }
            }
            .padding(24)
            .background(DS.Color.cardBg)
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.1), radius: 8)
            .padding(.horizontal, 24)
            
            VStack(spacing: 12) {
              if gameSession.currentDifficulty != .extreme {
                Button(action: {
                  gameSession.proceedToNextDifficulty()
                  DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    dismiss()
                  }
                }) {
                  HStack {
                    Image(systemName: "chevron.right")
                    Text("Next Level")
                      .font(.headline)
                  }
                  .foregroundColor(.white)
                  .frame(maxWidth: .infinity)
                  .padding(.vertical, 14)
                  .background(
                    LinearGradient(
                      gradient: Gradient(colors: [Color.blue, Color.cyan]),
                      startPoint: .topLeading,
                      endPoint: .bottomTrailing
                    )
                  )
                  .cornerRadius(12)
                }
              }
              
              Button(action: {
                gameSession.retryCurrentDifficulty()
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                  dismiss()
                }
              }) {
                HStack {
                  Image(systemName: "arrow.counterclockwise")
                  Text("Retry")
                    .font(.headline)
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color.orange)
                .cornerRadius(12)
              }
              
              Button(action: goToHome) {
                HStack {
                  Image(systemName: "house.fill")
                  Text("Home")
                    .font(.headline)
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color.gray)
                .cornerRadius(12)
              }
            }
            .padding(24)
          }
        }
      }
    }
    .navigationBarBackButtonHidden(true)
  }
  
  private func goToHome() {
    guard !homeButtonPressed else { return }
    homeButtonPressed = true
    popToRoot()
  }
}

struct StatRow: View {
  let icon: String
  let label: String
  let value: String
  let color: Color
  
  var body: some View {
    HStack(spacing: 16) {
      Image(systemName: icon)
        .font(.system(size: 20))
        .foregroundColor(color)
        .frame(width: 32)
      
      Text(label)
        .font(.subheadline)
        .foregroundColor(DS.Color.textSecondary)
      
      Spacer()
      
      Text(value)
        .font(.headline.bold())
        .foregroundColor(DS.Color.textPrimary)
    }
  }
}
