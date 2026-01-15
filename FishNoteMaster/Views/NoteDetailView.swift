import SwiftUI

struct NoteDetailView: View {
    let note: Note
    let viewModel: NotesViewModel
    @Environment(\.dismiss) var dismiss
    @State private var showingEdit = false
    @State private var showingDeleteAlert = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "0B1F2A")
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        // Fish icon and title
                        HStack(spacing: 16) {
                            FishIcon(color: Color(hex: note.fishColor.rawValue), size: 50)
                            
                            Text(note.title)
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(.white)
                        }
                        .padding(.top, 8)
                        
                        // Tags
                        if !note.tags.isEmpty {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(note.tags, id: \.self) { tag in
                                        Text(tag)
                                            .font(.system(size: 13, weight: .medium))
                                            .foregroundColor(Color(hex: "4FC3F7"))
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 6)
                                            .background(Color(hex: "4FC3F7").opacity(0.15))
                                            .cornerRadius(12)
                                    }
                                }
                            }
                        }
                        
                        Divider()
                            .background(Color(hex: "9FB6C5").opacity(0.3))
                        
                        // Content
                        if note.type == .note {
                            Text(note.content)
                                .font(.system(size: 17))
                                .foregroundColor(.white)
                                .lineSpacing(6)
                        } else if let items = note.items {
                            VStack(alignment: .leading, spacing: 16) {
                                ForEach(items) { item in
                                    HStack(spacing: 12) {
                                        Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                                            .font(.system(size: 22))
                                            .foregroundColor(item.isCompleted ? Color(hex: "6FE3C1") : Color(hex: "9FB6C5"))
                                        
                                        Text(item.text)
                                            .font(.system(size: 17))
                                            .foregroundColor(item.isCompleted ? Color(hex: "9FB6C5") : .white)
                                            .strikethrough(item.isCompleted)
                                    }
                                }
                            }
                        }
                        
                        Spacer(minLength: 100)
                    }
                    .padding(20)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "xmark")
                            .foregroundColor(Color(hex: "9FB6C5"))
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 16) {
                        Button(action: {
                            showingEdit = true
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        }) {
                            Image(systemName: "pencil")
                                .foregroundColor(Color(hex: "4FC3F7"))
                        }
                        
                        Button(action: {
                            showingDeleteAlert = true
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        }) {
                            Image(systemName: "trash")
                                .foregroundColor(Color(hex: "FF6B6B"))
                        }
                    }
                }
            }
        }
        .sheet(isPresented: $showingEdit) {
            EditNoteView(viewModel: viewModel, noteToEdit: note)
        }
        .alert("Delete Note", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                viewModel.deleteNote(note)
                dismiss()
                UINotificationFeedbackGenerator().notificationOccurred(.success)
            }
        } message: {
            Text("Are you sure you want to delete this note?")
        }
    }
}

