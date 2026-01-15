import SwiftUI

struct OnboardingView: View {
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false
    @State private var currentPage = 0
    @State private var dragOffset: CGFloat = 0
    
    let pages: [OnboardingPage] = [
        OnboardingPage(
            title: "Keep your thoughts\norganized",
            description: "Create beautiful notes with animated fish icons",
            icon: "note",
            color: Color(hex: "4FC3F7")
        ),
        OnboardingPage(
            title: "Create simple\nlists and tasks",
            description: "Check off your to-dos and stay productive",
            icon: "list",
            color: Color(hex: "6FE3C1")
        ),
        OnboardingPage(
            title: "Sort by tags\nand colors",
            description: "Organize everything your way with custom categories",
            icon: "tag",
            color: Color(hex: "FF6B6B")
        )
    ]
    
    var body: some View {
        ZStack {
            // Background
            Color(hex: "0B1F2A")
                .ignoresSafeArea()
            
            VStack {
                // Skip button
                HStack {
                    Spacer()
                    Button("Skip") {
                        completeOnboarding()
                    }
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color(hex: "9FB6C5"))
                    .padding()
                }
                
                // Page content
                TabView(selection: $currentPage) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        OnboardingPageView(page: pages[index], index: index)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.spring(), value: currentPage)
                
                // Custom page indicator
                HStack(spacing: 8) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        Capsule()
                            .fill(currentPage == index ? Color(hex: "4FC3F7") : Color(hex: "9FB6C5").opacity(0.3))
                            .frame(width: currentPage == index ? 24 : 8, height: 8)
                            .animation(.spring(), value: currentPage)
                    }
                }
                .padding(.bottom, 20)
                
                // Action button
                Button(action: {
                    if currentPage < pages.count - 1 {
                        withAnimation(.spring()) {
                            currentPage += 1
                        }
                    } else {
                        completeOnboarding()
                    }
                }) {
                    HStack(spacing: 8) {
                        Text(currentPage == pages.count - 1 ? "Get Started" : "Next")
                            .font(.system(size: 18, weight: .bold))
                        
                        Image(systemName: "arrow.right")
                            .font(.system(size: 16, weight: .bold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(
                        LinearGradient(
                            colors: [Color(hex: "4FC3F7"), Color(hex: "6FE3C1")],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(16)
                    .shadow(color: Color(hex: "4FC3F7").opacity(0.4), radius: 20, y: 10)
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 40)
            }
        }
    }
    
    private func completeOnboarding() {
        withAnimation(.spring()) {
            hasSeenOnboarding = true
        }
    }
}

struct OnboardingPage {
    let title: String
    let description: String
    let icon: String
    let color: Color
}

struct OnboardingPageView: View {
    let page: OnboardingPage
    let index: Int
    @State private var isAnimating = false
    @State private var fishSwimOffset: CGFloat = 0
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Animated illustration
            ZStack {
                // Background circle with pulse
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                page.color.opacity(0.2),
                                page.color.opacity(0.05),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 50,
                            endRadius: 150
                        )
                    )
                    .frame(width: 300, height: 300)
                    .scaleEffect(isAnimating ? 1.1 : 1.0)
                    .animation(
                        .easeInOut(duration: 2)
                        .repeatForever(autoreverses: true),
                        value: isAnimating
                    )
                
                // Icon based on page type
                if page.icon == "note" {
                    VStack(spacing: -20) {
                        FishIcon(color: page.color, size: 80)
                            .offset(x: fishSwimOffset)
                        
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(hex: "132E3E"))
                            .frame(width: 120, height: 150)
                            .overlay(
                                VStack(alignment: .leading, spacing: 8) {
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(Color(hex: "9FB6C5").opacity(0.3))
                                        .frame(height: 8)
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(Color(hex: "9FB6C5").opacity(0.3))
                                        .frame(height: 8)
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(Color(hex: "9FB6C5").opacity(0.3))
                                        .frame(width: 80, height: 8)
                                }
                                .padding()
                            )
                            .shadow(color: .black.opacity(0.3), radius: 15, y: 8)
                    }
                } else if page.icon == "list" {
                    VStack(spacing: -20) {
                        FishIcon(color: page.color, size: 80)
                            .offset(x: fishSwimOffset)
                        
                        VStack(alignment: .leading, spacing: 12) {
                            ForEach(0..<3) { i in
                                HStack(spacing: 12) {
                                    Circle()
                                        .stroke(page.color, lineWidth: 2)
                                        .frame(width: 24, height: 24)
                                        .overlay(
                                            Image(systemName: "checkmark")
                                                .font(.system(size: 12, weight: .bold))
                                                .foregroundColor(page.color)
                                                .opacity(i == 0 ? 1 : 0)
                                        )
                                    
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(Color(hex: "9FB6C5").opacity(0.3))
                                        .frame(width: 100, height: 8)
                                }
                            }
                        }
                        .padding(20)
                        .background(Color(hex: "132E3E"))
                        .cornerRadius(12)
                        .shadow(color: .black.opacity(0.3), radius: 15, y: 8)
                    }
                } else {
                    VStack(spacing: 20) {
                        HStack(spacing: 12) {
                            ForEach([Color(hex: "4FC3F7"), Color(hex: "6FE3C1"), Color(hex: "FF6B6B")], id: \.self) { color in
                                Circle()
                                    .fill(color)
                                    .frame(width: 40, height: 40)
                                    .shadow(color: color.opacity(0.5), radius: 10)
                            }
                        }
                        .offset(y: isAnimating ? -10 : 10)
                        .animation(
                            .easeInOut(duration: 1.5)
                            .repeatForever(autoreverses: true)
                            .delay(0.2),
                            value: isAnimating
                        )
                        
                        FishIcon(color: page.color, size: 80)
                            .offset(x: fishSwimOffset)
                    }
                }
            }
            .scaleEffect(isAnimating ? 1.0 : 0.8)
            
            Spacer()
            
            // Text content
            VStack(spacing: 16) {
                Text(page.title)
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .opacity(isAnimating ? 1 : 0)
                    .offset(y: isAnimating ? 0 : 20)
                
                Text(page.description)
                    .font(.system(size: 17, weight: .regular))
                    .foregroundColor(Color(hex: "9FB6C5"))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                    .opacity(isAnimating ? 1 : 0)
                    .offset(y: isAnimating ? 0 : 20)
            }
            
            Spacer()
        }
        .onAppear {
            withAnimation(.spring(response: 0.8, dampingFraction: 0.7)) {
                isAnimating = true
            }
            
            // Swimming animation
            withAnimation(
                .easeInOut(duration: 2)
                .repeatForever(autoreverses: true)
            ) {
                fishSwimOffset = 15
            }
        }
    }
}

#Preview {
    OnboardingView()
}
