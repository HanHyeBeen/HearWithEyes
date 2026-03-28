//
//  GameCenteredContentView.swift
//  LipReading
//
//  Created by Enoch on 2/19/26.
//

import SwiftUI

struct GameCenteredContentView: View {
  @State private var phrases: [Phrase] = []
  @State private var isLoadingResources = false
  @State private var statistics: GameStatistics = GameSession.loadStatistics()
  
  var body: some View {
    NavigationView {
      ZStack {
        GradientBG()
        
        ScrollView {
          GameHomeHeader
            .padding(.top, DS.Spacing.lg)
          
          VStack(spacing: DS.Spacing.lg) {
            NavigationLink(destination: GameModeSelectionView(phrases: phrases)) {
              StartGameButtonView()
            }
            .buttonStyle(PlainButtonStyle())
            .padding(.top, DS.Spacing.xl)
            
            PlayerStatsCard(statistics: statistics)
            SoundExplanationCard()
            GameExplanationCard()
            EducationalValueCard()
            CommunicationDiversityCard()
            Spacer(minLength: DS.Spacing.xxl)
          }
          .padding(.horizontal, DS.Spacing.lg)
          .padding(.bottom, DS.Spacing.lg)
        }
      }
    }
    .navigationBarHidden(true)
    .onAppear {
      loadResources()
      statistics = GameSession.loadStatistics()
    }
    .onReceive(NotificationCenter.default.publisher(for: .statisticsDidUpdate)) { _ in
      statistics = GameSession.loadStatistics()
      print("🔄 Stats updated")
    }
    .navigationViewStyle(StackNavigationViewStyle())
  }
  
  private func loadResources() {
    isLoadingResources = true
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
      phrases = Phrase.loadValidSamples()
      isLoadingResources = false
    }
  }
}

var GameHomeHeader: some View {
  VStack(spacing: 4) {
    Image("logo")
      .resizable()
      .scaledToFit()
      .frame(width: 120)
      .padding(.bottom, 20)
      .shadow(color: Color.blue.opacity(0.4), radius: 20)
  
    Text("Hear with Eyes")
      .font(.system(size: 32, weight: .bold, design: .rounded))
      .foregroundColor(.white)
    
    Text("Lip Reading")
      .font(.system(size: 28, weight: .light, design: .rounded))
      .foregroundColor(.blue)
      .padding(.bottom, 12)
    
    
    Text("Experience the world of Deaf communication")
      .font(.subheadline)
      .foregroundColor(DS.Color.textPrimary)
    
    Text("Test your lip reading skills with our interactive game")
      .font(.caption)
      .foregroundColor(DS.Color.textSecondary)
  }
  .frame(maxWidth: .infinity)
  .multilineTextAlignment(.center)
  .padding(.bottom, 30)
  .padding(.horizontal, 24)
}

struct StartGameButtonView: View {
  var body: some View {
    VStack(spacing: 12) {
      Image(systemName: "play.circle.fill")
        .font(.system(size: 48))
        .foregroundColor(.white)
      
      Text("Start Game")
        .font(.title3.bold())
        .foregroundColor(.white)
      
      Text("Choose difficulty and play")
        .font(.caption)
        .foregroundColor(.white.opacity(0.8))
    }
    .frame(maxWidth: .infinity)
    .padding(.vertical, 32)
    .background(
      LinearGradient(
        gradient: Gradient(colors: [Color.blue, Color.cyan]),
        startPoint: .topLeading,
        endPoint: .bottomTrailing
      )
    )
    .cornerRadius(20)
    .shadow(color: Color.blue.opacity(0.4), radius: 12)
  }
}

struct PlayerStatsCard: View {
  let statistics: GameStatistics
  
  var body: some View {
    VStack(spacing: 20) {
      HStack {
        HStack(spacing: 10) {
          Image(systemName: "chart.bar.fill")
            .font(.title3)
            .foregroundColor(.blue)
          
          Text("Your Stats")
            .font(.title3)
            .fontWeight(.bold)
            .foregroundColor(DS.Color.textPrimary)
        }
        
        Spacer()
        
        Text("\(statistics.totalGamesPlayed) \(statistics.totalGamesPlayed == 1 ? "game" : "games")")
          .font(.caption)
          .fontWeight(.semibold)
          .foregroundColor(DS.Color.textSecondary)
          .padding(.horizontal, 10)
          .padding(.vertical, 5)
          .background(Color.gray.opacity(0.1))
          .cornerRadius(8)
      }
      
      if statistics.totalGamesPlayed > 0 {
        HStack(spacing: 24) {
          VStack(spacing: 14) {
            HomeStatRow(
              icon: "star.fill",
              label: "Best Score",
              value: "\(statistics.bestScore)",
              color: .yellow
            )
            
            Divider()
            
            HomeStatRow(
              icon: "sum",
              label: "Total Score",
              value: "\(statistics.totalScore)",
              color: .blue
            )
          }
          
          VStack(spacing: 14) {
            HomeStatRow(
              icon: "percent",
              label: "Accuracy",
              value: String(format: "%.1f%%", statistics.accuracy),
              color: .green
            )
            
            Divider()
            
            HomeStatRow(
              icon: "checkmark.circle.fill",
              label: "Correct Answers",
              value: "\(statistics.totalCorrect)/\(statistics.totalQuestions)",
              color: .purple
            )
          }
        }
        
        if statistics.easyCompleted > 0 || statistics.normalCompleted > 0 ||
           statistics.hardCompleted > 0 || statistics.extremeCompleted > 0 {
          HStack(spacing: 8) {
            Text("Levels Completed")
              .font(.caption)
              .fontWeight(.semibold)
              .foregroundColor(DS.Color.textSecondary)
            
            if statistics.easyCompleted > 0 {
              DifficultyBadge(name: "Easy", count: statistics.easyCompleted, color: .green)
            }
            if statistics.normalCompleted > 0 {
              DifficultyBadge(name: "Normal", count: statistics.normalCompleted, color: .blue)
            }
            if statistics.hardCompleted > 0 {
              DifficultyBadge(name: "Hard", count: statistics.hardCompleted, color: .orange)
            }
            if statistics.extremeCompleted > 0 {
              DifficultyBadge(name: "Extreme", count: statistics.extremeCompleted, color: .red)
            }
            Spacer()
            
          }
          .padding(.top, 8)
        }
      } else {
        VStack(spacing: 12) {
          Image(systemName: "gamecontroller")
            .font(.system(size: 40))
            .foregroundColor(DS.Color.textSecondary.opacity(0.5))
          
          Text("No games played yet")
            .font(.subheadline)
            .fontWeight(.medium)
            .foregroundColor(DS.Color.textSecondary)
          
          Text("Start your first game to see your stats!")
            .font(.caption)
            .foregroundColor(DS.Color.textSecondary.opacity(0.8))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
      }
    }
    .padding(20)
    .background(DS.Color.cardBg)
    .cornerRadius(20)
    .shadow(color: .black.opacity(0.08), radius: 10)
  }
}

struct HomeStatRow: View {
  let icon: String
  let label: String
  let value: String
  let color: Color
  
  var body: some View {
    HStack(spacing: 14) {
      ZStack {
        Circle()
          .fill(color.opacity(0.15))
          .frame(width: 40, height: 40)
        
        Image(systemName: icon)
          .font(.system(size: 18))
          .foregroundColor(color)
      }
      
      Text(label)
        .font(.subheadline)
        .foregroundColor(DS.Color.textSecondary)
      
      Text(value)
        .font(.headline)
        .fontWeight(.bold)
        .foregroundColor(color)
      
      Spacer()
    }
  }
}

struct DifficultyBadge: View {
  let name: String
  let count: Int
  let color: Color
  
  var body: some View {
    HStack(spacing: 4) {
      Circle()
        .fill(color)
        .frame(width: 8, height: 8)
      
      Text(name)
        .font(.caption2)
        .fontWeight(.semibold)
      
      Text("×\(count)")
        .font(.caption2)
        .fontWeight(.bold)
    }
    .foregroundColor(color)
    .padding(.horizontal, 10)
    .padding(.vertical, 5)
    .background(color.opacity(0.15))
    .cornerRadius(8)
  }
}

struct SoundExplanationCard: View {
  var body: some View {
    VStack(alignment: .leading, spacing: 12) {
      HStack {
        Image(systemName: "speaker.wave.2.fill")
          .foregroundColor(.blue)
        
        Text("About the Audio in This Game")
          .font(.headline.bold())
          .foregroundColor(DS.Color.textPrimary)
        
        Spacer()
      }
      
      Text("To simulate the experience of hearing loss, the audio in this game has been intentionally muffled and distorted — making speech difficult to understand by ear alone.")
        .font(.subheadline.bold())
        .foregroundColor(DS.Color.textSecondary)
      
      Text("The playback volume is also set very low. This encourages you to rely on lip movements and visual cues rather than sound, just as many Deaf and hard-of-hearing individuals do in everyday life.")
        .font(.subheadline.bold())
        .foregroundColor(DS.Color.textSecondary)
    }
    .padding()
    .background(DS.Color.cardBg)
    .cornerRadius(16)
  }
}

struct GameExplanationCard: View {
  var body: some View {
    VStack(alignment: .leading, spacing: 12) {
      HStack {
        Image(systemName: "book.fill")
          .foregroundColor(.orange)
        
        Text("What is Lip Reading?")
          .font(.headline.bold())
          .foregroundColor(DS.Color.textPrimary)
        
        Spacer()
      }
      
      VStack(alignment: .leading, spacing: 8) {
        
        Text("""
    Lip reading, also known as speechreading, is a visual communication technique that involves interpreting lip movements, facial expressions, and contextual cues to understand spoken language.
    """)
        .font(.subheadline)
        .foregroundColor(DS.Color.textSecondary)
        
        Text("""
    Because many speech sounds look identical on the lips (such as “p”, “b”, and “m”), even skilled lip readers cannot access full information visually.
    """)
        .font(.subheadline)
        .foregroundColor(DS.Color.textSecondary)
        
        Text("""
    Studies in audiovisual speech perception estimate that only about one-third of spoken English sounds can be reliably identified from lip movements alone.
    """)
        .font(.subheadline)
        .foregroundColor(DS.Color.textSecondary)
      }
      
      HStack(spacing: 12) {
        Label("30–40%", systemImage: "eye.fill")
          .font(.caption.bold())
          .padding(.horizontal, 10)
          .padding(.vertical, 6)
          .background(Color.purple.opacity(0.1))
          .foregroundColor(.purple)
          .cornerRadius(8)
        
        Text("of English speech sounds are visually distinguishable")
          .font(.caption)
          .foregroundColor(DS.Color.textSecondary)
      }
    }
    .padding()
    .background(DS.Color.cardBg)
    .cornerRadius(16)
  }
}

struct EducationalValueCard: View {
  var body: some View {
    VStack(alignment: .leading, spacing: 12) {
      HStack {
        Image(systemName: "lightbulb.fill")
          .foregroundColor(.yellow)
        
        Text("Why This Matters")
          .font(.headline.bold())
          .foregroundColor(DS.Color.textPrimary)
        
        Spacer()
      }
      
      VStack(alignment: .leading, spacing: 10) {
        
        EducationPoint(
          emoji: "🌍",
          text: "Over 430 million people worldwide live with disabling hearing loss (World Health Organization)."
        )
        
        EducationPoint(
          emoji: "🗣️",
          text: "Communication methods vary: some use sign language, some use spoken language with hearing devices, and some use a combination."
        )
        
        EducationPoint(
          emoji: "👄",
          text: "Lip reading (speechreading) is often used as a supplementary strategy — not a complete substitute for hearing."
        )
        
        EducationPoint(
          emoji: "🧠",
          text: "Research shows only about 30–40% of English phonemes are visually distinguishable on the lips."
        )
        
        EducationPoint(
          emoji: "🤝",
          text: "Experiencing these limits builds awareness of real-world communication barriers."
        )
      }
    }
    .padding()
    .background(DS.Color.cardBg)
    .cornerRadius(16)
  }
}

struct EducationPoint: View {
  let emoji: String
  let text: String
  
  var body: some View {
    HStack(spacing: 12) {
      Text(emoji)
        .font(.title3)
      
      Text(text)
        .font(.subheadline)
        .foregroundColor(DS.Color.textSecondary)
      
      Spacer()
    }
  }
}

struct CommunicationDiversityCard: View {
  var body: some View {
    VStack(alignment: .leading, spacing: 12) {
      HStack {
        Image(systemName: "person.2.fill")
          .foregroundColor(.blue)
        
        Text("Communication is Diverse")
          .font(.headline.bold())
          .foregroundColor(DS.Color.textPrimary)
        
        Spacer()
      }
      
      VStack(alignment: .leading, spacing: 8) {
        
        Text("""
    Not all Deaf or hard-of-hearing individuals communicate in the same way.
    """)
        .font(.subheadline)
        .foregroundColor(DS.Color.textSecondary)
        
        Text("""
    Research from Gallaudet University estimates that only a minority of people with hearing loss in the United States primarily use American Sign Language.
    """)
        .font(.subheadline)
        .foregroundColor(DS.Color.textSecondary)
        
        Text("""
    Many rely on spoken language supported by hearing aids or cochlear implants, and some use lip reading alongside other methods.
    """)
        .font(.subheadline)
        .foregroundColor(DS.Color.textSecondary)
        
        Text("""
    This game represents one communication strategy — not the full Deaf experience.
    """)
        .font(.subheadline)
        .foregroundColor(DS.Color.textSecondary)
      }
    }
    .padding()
    .background(DS.Color.cardBg)
    .cornerRadius(16)
  }
}
