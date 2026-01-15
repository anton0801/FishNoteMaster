import SwiftUI

struct NotesListView: View {
    @StateObject private var viewModel = NotesViewModel()
    @State private var showingAddNote = false
    @State private var showingSearch = false
    @State private var selectedNote: Note?
    
    var body: some View {
        ZStack {
            Color(hex: "0B1F2A")
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Text("FishNote")
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Button(action: {
                        withAnimation(.spring()) {
                            showingSearch.toggle()
                        }
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    }) {
                        Image(systemName: showingSearch ? "xmark.circle.fill" : "magnifyingglass")
                            .font(.system(size: 22))
                            .foregroundColor(Color(hex: "4FC3F7"))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 12)
                
                // Search bar
                if showingSearch {
                    SearchBar(text: $viewModel.searchText)
                        .padding(.horizontal, 20)
                        .padding(.bottom, 12)
                        .transition(.move(edge: .top).combined(with: .opacity))
                }
                
                // Filter buttons
                FilterButtons(selectedFilter: $viewModel.selectedFilter)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 16)
                
                // Notes list
                if viewModel.isLoading {
                    Spacer()
                    LoadingView()
                    Spacer()
                } else if viewModel.filteredNotes.isEmpty {
                    Spacer()
                    EmptyStateView()
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(viewModel.filteredNotes) { note in
                                NoteCardView(note: note)
                                    .onTapGesture {
                                        selectedNote = note
                                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                    }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 20)
                    }
                }
            }
            
            // Floating action button
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Button(action: {
                        showingAddNote = true
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    }) {
                        Image(systemName: "plus")
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 60, height: 60)
                            .background(
                                LinearGradient(
                                    colors: [Color(hex: "4FC3F7"), Color(hex: "6FE3C1")],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .clipShape(Circle())
                            .shadow(color: Color(hex: "4FC3F7").opacity(0.5), radius: 20, y: 10)
                    }
                    .padding(.trailing, 20)
                    .padding(.bottom, 20)
                }
            }
        }
        .sheet(isPresented: $showingAddNote) {
            EditNoteView(viewModel: viewModel)
        }
        .sheet(item: $selectedNote) { note in
            NoteDetailView(note: note, viewModel: viewModel)
        }
    }
}

struct SearchBar: View {
    @Binding var text: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(Color(hex: "9FB6C5"))
            
            TextField("Search notes...", text: $text)
                .foregroundColor(.white)
                .font(.system(size: 17))
            
            if !text.isEmpty {
                Button(action: {
                    text = ""
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(Color(hex: "9FB6C5"))
                }
            }
        }
        .padding(12)
        .background(Color(hex: "132E3E"))
        .cornerRadius(12)
    }
}

struct FilterButtons: View {
    @Binding var selectedFilter: NotesViewModel.NoteFilter
    
    var body: some View {
        HStack(spacing: 12) {
            FilterButton(
                title: "All",
                isSelected: selectedFilter == .all,
                action: { selectedFilter = .all }
            )
            
            FilterButton(
                title: "Notes",
                isSelected: selectedFilter == .notes,
                action: { selectedFilter = .notes }
            )
            
            FilterButton(
                title: "Lists",
                isSelected: selectedFilter == .lists,
                action: { selectedFilter = .lists }
            )
            
            Spacer()
        }
    }
}

struct FilterButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: {
            withAnimation(.spring()) {
                action()
            }
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        }) {
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(isSelected ? .white : Color(hex: "9FB6C5"))
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(
                    isSelected ?
                    LinearGradient(
                        colors: [Color(hex: "4FC3F7"), Color(hex: "6FE3C1")],
                        startPoint: .leading,
                        endPoint: .trailing
                    ).any :
                    Color(hex: "132E3E").any
                )
                .cornerRadius(20)
        }
    }
}

struct NoteCardView: View {
    let note: Note
    @State private var isSwimming = false
    
    var body: some View {
        HStack(spacing: 16) {
            // Fish icon
            FishIcon(color: Color(hex: note.fishColor.rawValue), size: 40)
                .offset(x: isSwimming ? 3 : -3)
            
            VStack(alignment: .leading, spacing: 6) {
                Text(note.title)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                
                if !note.content.isEmpty {
                    Text(note.content)
                        .font(.system(size: 14))
                        .foregroundColor(Color(hex: "9FB6C5"))
                        .lineLimit(2)
                }
                
                if !note.tags.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(note.tags, id: \.self) { tag in
                                Text(tag)
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundColor(Color(hex: "4FC3F7"))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color(hex: "4FC3F7").opacity(0.15))
                                    .cornerRadius(8)
                            }
                        }
                    }
                }
            }
            
            Spacer()
            
            // Type indicator
            Image(systemName: note.type == .list ? "checklist" : "doc.text")
                .font(.system(size: 16))
                .foregroundColor(Color(hex: "9FB6C5"))
        }
        .padding(16)
        .background(Color(hex: "132E3E"))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.2), radius: 8, y: 4)
        .onAppear {
            withAnimation(
                .easeInOut(duration: 1.5)
                .repeatForever(autoreverses: true)
            ) {
                isSwimming = true
            }
        }
    }
}

struct EmptyStateView: View {
    @State private var isAnimating = false
    
    var body: some View {
        VStack(spacing: 24) {
            FishIcon(color: Color(hex: "6FE3C1"), size: 100)
                .opacity(0.5)
                .scaleEffect(isAnimating ? 1.1 : 1.0)
            
            Text("No notes yet")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.white)
            
            Text("Create your first FishNote")
                .font(.system(size: 16))
                .foregroundColor(Color(hex: "9FB6C5"))
        }
        .onAppear {
            withAnimation(
                .easeInOut(duration: 2)
                .repeatForever(autoreverses: true)
            ) {
                isAnimating = true
            }
        }
    }
}

struct LoadingView: View {
    @State private var isAnimating = false
    
    var body: some View {
        VStack(spacing: 20) {
            FishIcon(color: Color(hex: "4FC3F7"), size: 60)
                .rotationEffect(.degrees(isAnimating ? 360 : 0))
            
            Text("Loading...")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Color(hex: "9FB6C5"))
        }
        .onAppear {
            withAnimation(
                .linear(duration: 2)
                .repeatForever(autoreverses: false)
            ) {
                isAnimating = true
            }
        }
    }
}

extension View {
    var any: AnyView {
        AnyView(self)
    }
}

#Preview {
    NotesListView()
}
