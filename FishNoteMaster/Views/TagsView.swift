import SwiftUI

struct TagsView: View {
    @StateObject private var viewModel = NotesViewModel()
    
    var body: some View {
        ZStack {
            Color(hex: "0B1F2A")
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Text("Tags")
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 20)
                
                // Tags list
                if viewModel.allTags.isEmpty {
                    Spacer()
                    EmptyTagsView()
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(viewModel.allTags, id: \.self) { tag in
                                TagRowView(
                                    tag: tag,
                                    count: viewModel.tagCount(tag),
                                    isSelected: viewModel.selectedTags.contains(tag)
                                ) {
                                    viewModel.toggleTag(tag)
                                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 20)
                    }
                }
            }
        }
    }
}

struct TagRowView: View {
    let tag: String
    let count: Int
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Circle()
                    .fill(isSelected ? Color(hex: "4FC3F7") : Color(hex: "9FB6C5").opacity(0.3))
                    .frame(width: 12, height: 12)
                
                Text(tag)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                Spacer()
                
                Text("\(count)")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(isSelected ? Color(hex: "4FC3F7") : Color(hex: "9FB6C5"))
                    .frame(minWidth: 30, minHeight: 30)
                    .background(
                        Circle()
                            .fill(isSelected ? Color(hex: "4FC3F7").opacity(0.2) : Color(hex: "132E3E"))
                    )
            }
            .padding(16)
            .background(
                isSelected ?
                LinearGradient(
                    colors: [Color(hex: "4FC3F7").opacity(0.15), Color(hex: "6FE3C1").opacity(0.15)],
                    startPoint: .leading,
                    endPoint: .trailing
                ).any :
                Color(hex: "132E3E").any
            )
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? Color(hex: "4FC3F7") : Color.clear, lineWidth: 2)
            )
        }
    }
}

struct EmptyTagsView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "tag.fill")
                .font(.system(size: 60))
                .foregroundColor(Color(hex: "9FB6C5").opacity(0.5))
            
            Text("No tags yet")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.white)
            
            Text("Add tags to your notes to organize them")
                .font(.system(size: 16))
                .foregroundColor(Color(hex: "9FB6C5"))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
    }
}

#Preview {
    TagsView()
}
