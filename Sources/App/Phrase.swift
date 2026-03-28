//
//  Phrase.swift
//  LipReading
//
//  Created by Enoch on 2/19/26.
//

import Foundation

// MARK: - Phrase
struct Phrase: Identifiable {
  let id: Int
  let text: String
  let gifName: String
  let audioName: String
  let difficulty: GameDifficulty
  let choices: [String]
}

extension Phrase {
  static let samples: [Phrase] = [
    // MARK: - Easy
    Phrase(
      id: 1,
      text: "Hello",
      gifName: "phrase_01",
      audioName: "phrase_01_muffled",
      difficulty: .easy,
      choices: ["Hello", "Help", "Hurry"]
    ),
    Phrase(
      id: 2,
      text: "Apple",
      gifName: "phrase_02",
      audioName: "phrase_02_muffled",
      difficulty: .easy,
      choices: ["Apple", "Able", "Appear"]
    ),
    Phrase(
      id: 3,
      text: "Thank you",
      gifName: "phrase_03",
      audioName: "phrase_03_muffled",
      difficulty: .easy,
      choices: ["Thank you", "Think you", "Teach you"]
    ),
    
    // MARK: - Normal
    Phrase(
      id: 4,
      text: "How are you",
      gifName: "phrase_04",
      audioName: "phrase_04_muffled",
      difficulty: .normal,
      choices: ["How are you", "What are you", "Who are you"]
    ),
    Phrase(
      id: 5,
      text: "I am hungry",
      gifName: "phrase_05",
      audioName: "phrase_05_muffled",
      difficulty: .normal,
      choices: ["I am hungry", "I am angry", "I am happy"]
    ),
    Phrase(
      id: 6,
      text: "See you later",
      gifName: "phrase_06",
      audioName: "phrase_06_muffled",
      difficulty: .normal,
      choices: ["See you later", "Speak you later", "Seat you later"]
    ),
    
    // MARK: - Hard
    Phrase(
      id: 7,
      text: "This is my first time here",
      gifName: "phrase_07",
      audioName: "phrase_07_muffled",
      difficulty: .hard,
      choices: ["This is my first time here", "This is my first time there", "This is my first time in here"]
    ),
    Phrase(
      id: 8,
      text: "I need to go home now",
      gifName: "phrase_08",
      audioName: "phrase_08_muffled",
      difficulty: .hard,
      choices: ["I need to go home now", "I need to go home soon", "I need to go here now"]
    ),
    Phrase(
      id: 9,
      text: "She is waiting outside",
      gifName: "phrase_09",
      audioName: "phrase_09_muffled",
      difficulty: .hard,
      choices: ["She is waiting outside", "She is wanting outside", "She is waiting inside"]
    ),
    
    // MARK: - Extreme
    Phrase(
      id: 10,
      text: "I tried calling you earlier but you didn't answer",
      gifName: "phrase_10",
      audioName: "phrase_10_muffled",
      difficulty: .extreme,
      choices: ["I tried calling you earlier but you didn't answer", "I tried calling you earlier but you didn't listen", "I tried calling you earlier but you didn't reply"]
    ),
    Phrase(
      id: 11,
      text: "I really appreciate your help it means a lot to me",
      gifName: "phrase_11",
      audioName: "phrase_11_muffled",
      difficulty: .extreme,
      choices: ["I really appreciate your help it means a lot to me", "I really appreciate your heart it means a lot to me", "I really appreciate your help it means so much to me"]
    ),
    Phrase(
      id: 12,
      text: "I have a meeting at three so I need to leave soon",
      gifName: "phrase_12",
      audioName: "phrase_12_muffled",
      difficulty: .extreme,
      choices: ["I have a meeting at three so I need to leave soon", "I have a meeting at three so I need to leave early", "I have a meeting at three so I need to be gone soon"]
    )
  ]
 
  static func loadValidSamples() -> [Phrase] {
    return samples.filter { phrase in
      let gifExists = Bundle.main.url(forResource: phrase.gifName, withExtension: "gif") != nil
      let audioExists = Bundle.main.url(forResource: phrase.audioName, withExtension: "mp3") != nil
      
      let isValid = gifExists && audioExists
      
      if !isValid {
        print("⚠️ Phrase #\(phrase.id) missing: GIF=\(gifExists), Audio=\(audioExists)")
      } else {
        print("✅ Phrase #\(phrase.id) loaded")
      }
      
      return isValid
    }
  }
}
