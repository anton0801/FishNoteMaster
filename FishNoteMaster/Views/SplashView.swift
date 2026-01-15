import SwiftUI

struct SplashScreenView: View {
    @State private var isActive = false
    @State private var logoScale: CGFloat = 0.6
    @State private var logoOpacity: Double = 0
    @State private var fishOffset: CGFloat = -100
    @State private var fishRotation: Double = -15
    @State private var bubbles: [Bubble] = []
    @State private var showRipple = false
    
    struct Bubble: Identifiable {
        let id = UUID()
        var offset: CGSize
        var scale: CGFloat
        var opacity: Double
    }
    
    var body: some View {
        if isActive {
            ContentView()
        } else {
            ZStack {
                // Ocean background
                LinearGradient(
                    colors: [
                        Color(hex: "0B1F2A"),
                        Color(hex: "0B1F2A").opacity(0.8),
                        Color(hex: "132E3E").opacity(0.3)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                // Animated bubbles
                ForEach(bubbles) { bubble in
                    Circle()
                        .fill(Color.white.opacity(0.1))
                        .frame(width: 20, height: 20)
                        .scaleEffect(bubble.scale)
                        .opacity(bubble.opacity)
                        .offset(bubble.offset)
                }
                
                // Ripple effect
                if showRipple {
                    Circle()
                        .stroke(Color(hex: "6FE3C1").opacity(0.3), lineWidth: 2)
                        .scaleEffect(showRipple ? 3 : 0)
                        .opacity(showRipple ? 0 : 1)
                }
                
                VStack(spacing: 24) {
                    // Fish icon with animation
                    FishIcon(color: Color(hex: "6FE3C1"), size: 80)
                        .offset(y: fishOffset)
                        .rotationEffect(.degrees(fishRotation))
                    
                    // App name
                    Text("Fish Note Master")
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .scaleEffect(logoScale)
                        .opacity(logoOpacity)
                    
                    Text("Keep your thoughts organized")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color(hex: "9FB6C5"))
                        .opacity(logoOpacity)
                }
                .scaleEffect(logoScale)
            }
            .onAppear {
                startAnimations()
            }
        }
    }
    
    private func startAnimations() {
        // Generate bubbles
        for i in 0..<15 {
            let randomX = CGFloat.random(in: -150...150)
            let randomY = CGFloat.random(in: -300...300)
            let bubble = Bubble(
                offset: CGSize(width: randomX, height: randomY),
                scale: CGFloat.random(in: 0.5...1.5),
                opacity: Double.random(in: 0.1...0.3)
            )
            bubbles.append(bubble)
            
            withAnimation(
                .easeInOut(duration: Double.random(in: 3...5))
                .repeatForever(autoreverses: true)
                .delay(Double(i) * 0.1)
            ) {
                bubbles[i].offset.height -= CGFloat.random(in: 50...150)
                bubbles[i].opacity = 0
            }
        }
        
        // Logo animation
        withAnimation(.spring(response: 0.8, dampingFraction: 0.6)) {
            logoScale = 1.0
            logoOpacity = 1.0
        }
        
        // Fish swim in
        withAnimation(.spring(response: 1.2, dampingFraction: 0.7).delay(0.2)) {
            fishOffset = 0
            fishRotation = 0
        }
        
        // Ripple effect
        withAnimation(.easeOut(duration: 1.5).delay(0.5)) {
            showRipple = true
        }
        
        // Navigate to main app
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            withAnimation(.easeInOut(duration: 0.5)) {
                isActive = true
            }
        }
    }
}

// Reusable Fish Icon Component
struct FishIcon: View {
    let color: Color
    let size: CGFloat
    @State private var isSwimming = false
    
    var body: some View {
        ZStack {
            // Fish body
            Capsule()
                .fill(color)
                .frame(width: size * 0.7, height: size * 0.4)
            
            // Tail
            Path { path in
                path.move(to: CGPoint(x: -size * 0.35, y: 0))
                path.addLine(to: CGPoint(x: -size * 0.55, y: -size * 0.25))
                path.addLine(to: CGPoint(x: -size * 0.55, y: size * 0.25))
                path.closeSubpath()
            }
            .fill(color.opacity(0.8))
            
            // Eye
            Circle()
                .fill(Color.white)
                .frame(width: size * 0.12, height: size * 0.12)
                .overlay(
                    Circle()
                        .fill(Color.black)
                        .frame(width: size * 0.06, height: size * 0.06)
                )
                .offset(x: size * 0.2, y: -size * 0.08)
        }
        .frame(width: size, height: size)
        .rotationEffect(.degrees(isSwimming ? 5 : -5))
        .animation(
            .easeInOut(duration: 1.5)
            .repeatForever(autoreverses: true),
            value: isSwimming
        )
        .onAppear {
            isSwimming = true
        }
    }
}

#Preview {
    SplashScreenView()
        .preferredColorScheme(.dark)
}
