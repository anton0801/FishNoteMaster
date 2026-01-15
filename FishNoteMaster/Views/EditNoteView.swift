import SwiftUI

struct EditNoteView: View {
    let viewModel: NotesViewModel
    var noteToEdit: Note?
    
    @Environment(\.dismiss) var dismiss
    @State private var title = ""
    @State private var content = ""
    @State private var selectedType: NoteType = .note
    @State private var selectedColor: FishColor = .blue
    @State private var tags: [String] = []
    @State private var newTag = ""
    @State private var checklistItems: [ChecklistItem] = []
    @State private var newItemText = ""
    @FocusState private var focusedField: Field?
    
    enum Field {
        case title, content, newTag, newItem
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "0B1F2A")
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        // Title
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Title")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(Color(hex: "9FB6C5"))
                            
                            TextField("Enter title", text: $title)
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(.white)
                                .padding(16)
                                .background(Color(hex: "132E3E"))
                                .cornerRadius(12)
                                .focused($focusedField, equals: .title)
                        }
                        
                        // Type selector
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Type")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(Color(hex: "9FB6C5"))
                            
                            HStack(spacing: 12) {
                                TypeButton(
                                    title: "Note",
                                    icon: "doc.text",
                                    isSelected: selectedType == .note,
                                    action: { selectedType = .note }
                                )
                                
                                TypeButton(
                                    title: "List",
                                    icon: "checklist",
                                    isSelected: selectedType == .list,
                                    action: { selectedType = .list }
                                )
                            }
                        }
                        
                        // Color selector
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Fish Color")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(Color(hex: "9FB6C5"))
                            
                            HStack(spacing: 12) {
                                ForEach(FishColor.allCases, id: \.self) { color in
                                    ColorButton(
                                        color: color,
                                        isSelected: selectedColor == color,
                                        action: { selectedColor = color }
                                    )
                                }
                            }
                        }
                        
                        // Content
                        if selectedType == .note {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Content")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(Color(hex: "9FB6C5"))
                                
                                TextEditor(text: $content)
                                    .font(.system(size: 17))
                                    .foregroundColor(.white)
                                    .frame(minHeight: 200)
                                    .padding(12)
                                    .background(Color(hex: "132E3E"))
                                    .cornerRadius(12)
                                    .focused($focusedField, equals: .content)
                            }
                        } else {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Items")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(Color(hex: "9FB6C5"))
                                
                                ForEach(checklistItems.indices, id: \.self) { index in
                                    HStack(spacing: 12) {
                                        Button(action: {
                                            checklistItems[index].isCompleted.toggle()
                                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                        }) {
                                            Image(systemName: checklistItems[index].isCompleted ? "checkmark.circle.fill" : "circle")
                                                .font(.system(size: 22))
                                                .foregroundColor(checklistItems[index].isCompleted ? Color(hex: "6FE3C1") : Color(hex: "9FB6C5"))
                                        }
                                        
                                        Text(checklistItems[index].text)
                                            .font(.system(size: 17))
                                            .foregroundColor(.white)
                                            .strikethrough(checklistItems[index].isCompleted)
                                        
                                        Spacer()
                                        
                                        Button(action: {
                                            checklistItems.remove(at: index)
                                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                        }) {
                                            Image(systemName: "xmark.circle.fill")
                                                .foregroundColor(Color(hex: "FF6B6B"))
                                        }
                                    }
                                    .padding(12)
                                    .background(Color(hex: "132E3E"))
                                    .cornerRadius(12)
                                }
                                
                                HStack(spacing: 12) {
                                    TextField("Add item", text: $newItemText)
                                        .font(.system(size: 17))
                                        .foregroundColor(.white)
                                        .focused($focusedField, equals: .newItem)
                                        .onSubmit {
                                            addChecklistItem()
                                        }
                                    
                                    Button(action: addChecklistItem) {
                                        Image(systemName: "plus.circle.fill")
                                            .font(.system(size: 28))
                                            .foregroundColor(Color(hex: "4FC3F7"))
                                    }
                                }
                                .padding(12)
                                .background(Color(hex: "132E3E"))
                                .cornerRadius(12)
                            }
                        }
                        
                        // Tags
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Tags")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(Color(hex: "9FB6C5"))
                            
                            if !tags.isEmpty {
                                FlowLayout(spacing: 8) {
                                    ForEach(tags, id: \.self) { tag in
                                        HStack(spacing: 6) {
                                            Text(tag)
                                                .font(.system(size: 13, weight: .medium))
                                            
                                            Button(action: {
                                                tags.removeAll { $0 == tag }
                                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                            }) {
                                                Image(systemName: "xmark")
                                                    .font(.system(size: 10, weight: .bold))
                                            }
                                        }
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(Color(hex: "4FC3F7"))
                                        .cornerRadius(12)
                                    }
                                }
                            }
                            
                            HStack(spacing: 12) {
                                TextField("Add tag", text: $newTag)
                                    .font(.system(size: 17))
                                    .foregroundColor(.white)
                                    .focused($focusedField, equals: .newTag)
                                    .onSubmit {
                                        addTag()
                                    }
                                
                                Button(action: addTag) {
                                    Image(systemName: "plus.circle.fill")
                                        .font(.system(size: 28))
                                        .foregroundColor(Color(hex: "6FE3C1"))
                                }
                            }
                            .padding(12)
                            .background(Color(hex: "132E3E"))
                            .cornerRadius(12)
                        }
                        
                        Spacer(minLength: 100)
                    }
                    .padding(20)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(Color(hex: "9FB6C5"))
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveNote()
                    }
                    .foregroundColor(Color(hex: "4FC3F7"))
                    .fontWeight(.semibold)
                    .disabled(title.isEmpty)
                }
            }
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        focusedField = nil
                    }
                    .foregroundColor(Color(hex: "4FC3F7"))
                }
            }
        }
        .onAppear {
            if let note = noteToEdit {
                title = note.title
                content = note.content
                selectedType = note.type
                selectedColor = note.fishColor
                tags = note.tags
                checklistItems = note.items ?? []
            }
        }
    }
    
    private func addTag() {
        let trimmed = newTag.trimmingCharacters(in: .whitespaces)
        if !trimmed.isEmpty && !tags.contains(trimmed) {
            tags.append(trimmed)
            newTag = ""
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        }
    }
    
    private func addChecklistItem() {
        let trimmed = newItemText.trimmingCharacters(in: .whitespaces)
        if !trimmed.isEmpty {
            checklistItems.append(ChecklistItem(text: trimmed, isCompleted: false))
            newItemText = ""
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        }
    }
    
    private func saveNote() {
        let note = Note(
            id: noteToEdit?.id ?? UUID().uuidString,
            title: title,
            content: selectedType == .note ? content : "",
            type: selectedType,
            fishColor: selectedColor,
            tags: tags,
            items: selectedType == .list ? checklistItems : nil
        )
        
        viewModel.saveNote(note)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        dismiss()
    }
}

struct TypeButton: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: {
            action()
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        }) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                Text(title)
            }
            .font(.system(size: 16, weight: .semibold))
            .foregroundColor(isSelected ? .white : Color(hex: "9FB6C5"))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                isSelected ?
                LinearGradient(
                    colors: [Color(hex: "4FC3F7"), Color(hex: "6FE3C1")],
                    startPoint: .leading,
                    endPoint: .trailing
                ).any :
                Color(hex: "132E3E").any
            )
            .cornerRadius(12)
        }
    }
}

struct ColorButton: View {
    let color: FishColor
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: {
            action()
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        }) {
            ZStack {
                Circle()
                    .fill(Color(hex: color.rawValue))
                    .frame(width: 50, height: 50)
                    .overlay(
                        Circle()
                            .stroke(Color.white, lineWidth: isSelected ? 3 : 0)
                    )
                    .shadow(color: Color(hex: color.rawValue).opacity(0.5), radius: isSelected ? 10 : 5)
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                }
            }
        }
    }
}

// Flow Layout for tags
struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(
            in: proposal.replacingUnspecifiedDimensions().width,
            subviews: subviews,
            spacing: spacing
        )
        return result.size
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(
            in: bounds.width,
            subviews: subviews,
            spacing: spacing
        )
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.frames[index].minX, y: bounds.minY + result.frames[index].minY), proposal: .unspecified)
        }
    }
    
    struct FlowResult {
        var size: CGSize = .zero
        var frames: [CGRect] = []
        
        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var currentX: CGFloat = 0
            var currentY: CGFloat = 0
            var lineHeight: CGFloat = 0
            
            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)
                
                if currentX + size.width > maxWidth && currentX > 0 {
                    currentX = 0
                    currentY += lineHeight + spacing
                    lineHeight = 0
                }
                
                frames.append(CGRect(x: currentX, y: currentY, width: size.width, height: size.height))
                lineHeight = max(lineHeight, size.height)
                currentX += size.width + spacing
            }
            
            self.size = CGSize(width: maxWidth, height: currentY + lineHeight)
        }
    }

}


