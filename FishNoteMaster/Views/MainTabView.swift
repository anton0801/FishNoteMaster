import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        ZStack {
            Color(hex: "0B1F2A")
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Content
                TabView(selection: $selectedTab) {
                    NotesListView()
                        .tag(0)
                    
                    TagsView()
                        .tag(1)
                    
                    SettingsView()
                        .tag(2)
                }
                
                // Custom Tab Bar
                CustomTabBar(selectedTab: $selectedTab)
            }
        }
    }
}

struct CustomTabBar: View {
    @Binding var selectedTab: Int
    @Namespace private var animation
    
    let tabs = [
        ("Notes", "note.text"),
        ("Tags", "tag.fill"),
        ("Settings", "gearshape.fill")
    ]
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<tabs.count, id: \.self) { index in
                Button(action: {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedTab = index
                    }
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                }) {
                    VStack(spacing: 6) {
                        Image(systemName: tabs[index].1)
                            .font(.system(size: 22))
                            .foregroundColor(selectedTab == index ? Color(hex: "4FC3F7") : Color(hex: "9FB6C5"))
                        
                        Text(tabs[index].0)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(selectedTab == index ? Color(hex: "4FC3F7") : Color(hex: "9FB6C5"))
                        
                        if selectedTab == index {
                            Capsule()
                                .fill(Color(hex: "4FC3F7"))
                                .frame(width: 30, height: 3)
                                .matchedGeometryEffect(id: "tab", in: animation)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                }
            }
        }
        .background(
            Color(hex: "132E3E")
                .shadow(color: .black.opacity(0.2), radius: 10, y: -5)
        )
    }
}

#Preview {
    MainTabView()
}
