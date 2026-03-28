import SwiftUI

struct ContentView: View {
  @State private var showIntro = true
  @State private var animateIn = false
  
  var body: some View {
    if showIntro {
      ZStack {
        GradientBG()
        
        VStack {
          Spacer()
          
          Image("logo")
            .resizable()
            .scaledToFit()
            .frame(width: 200, height: 200)
            .shadow(color: Color.blue.opacity(0.4), radius: 20)
            .scaleEffect(animateIn ? 1.0 : 0.5)
            .opacity(animateIn ? 1.0 : 0)
          
          VStack(spacing: DS.Spacing.xl) {
            VStack(spacing: DS.Spacing.md) {
              Text("Hear with Eyes")
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .foregroundColor(.white)
              
              Text("Lip Reading Challenge")
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundColor(DS.Color.primary)
            }
            .opacity(animateIn ? 1.0 : 0)
            .offset(y: animateIn ? 0 : 30)
            
            VStack(spacing: DS.Spacing.sm) {
              Text("Experience the world of Deaf communication")
                .font(.body)
                .foregroundColor(.white)
              Text("Watch lips move. Guess the words.")
                .font(.callout)
                .foregroundColor(.white.opacity(0.7))
            }
            .multilineTextAlignment(.center)
            .opacity(animateIn ? 1.0 : 0)
            .offset(y: animateIn ? 0 : 20)
          }
          
          Spacer()
          
          Button(action: { showIntro = false }) {
            HStack(spacing: DS.Spacing.sm) {
              Text("Get Started")
                .font(.headline)
              Image(systemName: "arrow.right")
            }
            .foregroundColor(.white)
            .padding(.horizontal, DS.Spacing.xxl)
            .padding(.vertical, DS.Spacing.md)
            .background(
              LinearGradient(
                gradient: Gradient(colors: [DS.Color.primary, DS.Color.secondary]),
                startPoint: .leading,
                endPoint: .trailing
              )
            )
            .cornerRadius(DS.Radius.md)
            .shadow(color: DS.Color.primary.opacity(0.5), radius: 8)
          }
          .opacity(animateIn ? 1.0 : 0)
          .scaleEffect(animateIn ? 1.0 : 0.8)
          
          Spacer().frame(height: DS.Spacing.xxl)
        }
        .padding(DS.Spacing.lg)
      }
      .onAppear {
        withAnimation(.spring(response: 0.8, dampingFraction: 0.7)) {
          animateIn = true
        }
      }
    } else {
      GameCenteredContentView()
    }
  }
}
