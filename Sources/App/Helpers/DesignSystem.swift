//
//  DesignSystem.swift
//  LipReading
//
//  Created by Enoch on 2/26/26.
//

import SwiftUI

struct DS {
  // MARK: - Colors
  struct Color {
    static let gradientStart = SwiftUI.Color(hex: "0F172A")
    static let gradientMid   = SwiftUI.Color(hex: "131C31")
    static let gradientEnd   = SwiftUI.Color(hex: "1B2642")
    
    static let primary = SwiftUI.Color(hex: "4DA3FF")
    static let secondary = SwiftUI.Color(hex: "60B3FF")
    
    static let cardBg = SwiftUI.Color(hex: "202A46")
    static let cardBgElevated = SwiftUI.Color(hex: "22304D")
    static let lightBg = SwiftUI.Color(hex: "f0f4f8")
    
    static let textPrimary = SwiftUI.Color(hex: "F1F5F9")
    static let textSecondary = SwiftUI.Color(hex: "94A3B8")
    static let textDisabled = SwiftUI.Color(hex: "64748B")
  }
  
  // MARK: - Spacing
  struct Spacing {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
    static let xl: CGFloat = 32
    static let xxl: CGFloat = 40
  }
  
  // MARK: - Corner Radius
  struct Radius {
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 20
  }
  
  // MARK: - Shadow
  struct Shadow {
    static let sm = (color: SwiftUI.Color.black.opacity(0.05), radius: CGFloat(4))
    static let md = (color: SwiftUI.Color.black.opacity(0.08), radius: CGFloat(8))
    static let lg = (color: SwiftUI.Color.black.opacity(0.12), radius: CGFloat(12))
  }
}

// MARK: - Reusable Components
struct GradientBG: View {
  var body: some View {
    LinearGradient(
      colors: [DS.Color.gradientStart, DS.Color.gradientMid, DS.Color.gradientEnd],
      startPoint: .topLeading,
      endPoint: .bottomTrailing
    )
    .ignoresSafeArea()
  }
}
