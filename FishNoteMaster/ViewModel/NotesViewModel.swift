import Foundation
import Combine

class NotesViewModel: ObservableObject {
    @Published var notes: [Note] = []
    @Published var filteredNotes: [Note] = []
    @Published var searchText: String = ""
    @Published var selectedFilter: NoteFilter = .all
    @Published var selectedTags: Set<String> = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let firebaseManager = FirebaseManager.shared
    private var cancellables = Set<AnyCancellable>()
    
    enum NoteFilter {
        case all, notes, lists
    }
    
    init() {
        setupSearchAndFilter()
        observeNotes()
    }
    
    private func setupSearchAndFilter() {
        Publishers.CombineLatest3($notes, $searchText, $selectedFilter)
            .map { [weak self] notes, searchText, filter in
                guard let self = self else { return [] }
                
                var filtered = notes
                
                // Apply type filter
                switch filter {
                case .notes:
                    filtered = filtered.filter { $0.type == .note }
                case .lists:
                    filtered = filtered.filter { $0.type == .list }
                case .all:
                    break
                }
                
                // Apply tag filter
                if !self.selectedTags.isEmpty {
                    filtered = filtered.filter { note in
                        !Set(note.tags).isDisjoint(with: self.selectedTags)
                    }
                }
                
                // Apply search
                if !searchText.isEmpty {
                    filtered = filtered.filter { note in
                        note.title.localizedCaseInsensitiveContains(searchText) ||
                        note.content.localizedCaseInsensitiveContains(searchText) ||
                        note.tags.contains { $0.localizedCaseInsensitiveContains(searchText) }
                    }
                }
                
                return filtered
            }
            .assign(to: &$filteredNotes)
    }
    
    func observeNotes() {
        isLoading = true
        
        firebaseManager.observeNotes { [weak self] result in
            DispatchQueue.main.async {
                self?.isLoading = false
                
                switch result {
                case .success(let notes):
                    self?.notes = notes
                case .failure(let error):
                    self?.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    func saveNote(_ note: Note) {
        firebaseManager.saveNote(note) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success:
                    // Note saved successfully
                    break
                case .failure(let error):
                    self?.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    func deleteNote(_ note: Note) {
        firebaseManager.deleteNote(note.id) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success:
                    // Note deleted successfully
                    break
                case .failure(let error):
                    self?.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    func toggleTag(_ tag: String) {
        if selectedTags.contains(tag) {
            selectedTags.remove(tag)
        } else {
            selectedTags.insert(tag)
        }
    }
    
    var allTags: [String] {
        let tagSet = Set(notes.flatMap { $0.tags })
        return Array(tagSet).sorted()
    }
    
    func tagCount(_ tag: String) -> Int {
        notes.filter { $0.tags.contains(tag) }.count
    }
}

