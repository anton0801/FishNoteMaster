import SwiftUI

struct SettingsView: View {
    @StateObject private var viewModel = NotesViewModel()
    @State private var showingExportAlert = false
    
    var body: some View {
        ZStack {
            Color(hex: "0B1F2A")
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Text("Settings")
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 20)
                
                // Settings list
                ScrollView {
                    VStack(spacing: 16) {
                        SettingsSection(title: "Organization") {
                            SettingsRow(
                                icon: "arrow.up.arrow.down",
                                title: "Sort Notes",
                                subtitle: "By date (newest first)"
                            ) { }
                        }
                        
                        SettingsSection(title: "Data") {
                            SettingsRow(
                                icon: "square.and.arrow.up",
                                title: "Export Notes",
                                subtitle: "Export all notes as JSON"
                            ) {
                                showingExportAlert = true
                            }
                        }
                        
                        SettingsSection(title: "About") {
                            SettingsRow(
                                icon: "info.circle",
                                title: "About FishNote",
                                subtitle: "Version 1.0.0"
                            ) { }
                            
                            SettingsRow(
                                icon: "lock.shield",
                                title: "Privacy Policy",
                                subtitle: "How we protect your data"
                            ) { }
                        }
                        
                        // App info
                        VStack(spacing: 12) {
                            FishIcon(color: Color(hex: "6FE3C1"), size: 60)
                                .opacity(0.5)
                            
                            Text("FishNote")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.white)
                            
                            Text("Keep your thoughts organized")
                                .font(.system(size: 14))
                                .foregroundColor(Color(hex: "9FB6C5"))
                        }
                        .padding(.top, 40)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                }
            }
        }
        .alert("Export Notes", isPresented: $showingExportAlert) {
            Button("OK") { }
        } message: {
            Text("Export functionality would save all notes to a JSON file. This is a demo version.")
        }
    }
}

struct SettingsSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Color(hex: "9FB6C5"))
                .padding(.leading, 4)
            
            VStack(spacing: 1) {
                content
            }
            .background(Color(hex: "132E3E"))
            .cornerRadius(12)
        }
    }
}

struct SettingsRow: View {
    let icon: String
    let title: String
    let subtitle: String
    let action: () -> Void
    
    var body: some View {
        Button(action: {
            action()
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        }) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(Color(hex: "4FC3F7"))
                    .frame(width: 32, height: 32)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Text(subtitle)
                        .font(.system(size: 14))
                        .foregroundColor(Color(hex: "9FB6C5"))
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Color(hex: "9FB6C5"))
            }
            .padding(16)
        }
    }
}

#Preview {
    SettingsView()
}
