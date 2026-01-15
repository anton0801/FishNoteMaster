import Foundation
import Firebase
import FirebaseDatabase
import FirebaseAuth

class FirebaseManager: ObservableObject {
    static let shared = FirebaseManager()
    
    private let database = Database.database().reference()
    private var userId: String?
    
    @Published var isAuthenticated = false
    
    init() {
//        configureFirebase()
//        authenticateAnonymously()
        userId = Auth.auth().currentUser?.uid
        if userId == nil {
            authenticateAnonymously()
        }
    }
    
    private func configureFirebase() {
        if FirebaseApp.app() == nil {
            FirebaseApp.configure()
        }
    }
    
    func authenticateAnonymously() {
        Auth.auth().signInAnonymously { [weak self] result, error in
            if let error = error {
                print("❌ Authentication error: \(error.localizedDescription)")
                return
            }
            
            self?.userId = result?.user.uid
            self?.isAuthenticated = true
            print("✅ Authenticated with user ID: \(result?.user.uid ?? "unknown")")
        }
    }
    
    // MARK: - Notes Operations
    
    func saveNote(_ note: Note, completion: @escaping (Result<Void, Error>) -> Void) {
        guard let userId = userId else {
            completion(.failure(NSError(domain: "FishNote", code: 401, userInfo: [NSLocalizedDescriptionKey: "User not authenticated"])))
            return
        }
        
        let noteRef = database.child("users").child(userId).child("notes").child(note.id)
        var noteData = note.dictionary
        noteData["updatedAt"] = Date().timeIntervalSince1970
        
        noteRef.setValue(noteData) { error, _ in
            if let error = error {
                completion(.failure(error))
            } else {
                completion(.success(()))
            }
        }
    }
    
    func fetchNotes(completion: @escaping (Result<[Note], Error>) -> Void) {
        guard let userId = userId else {
            completion(.failure(NSError(domain: "FishNote", code: 401, userInfo: [NSLocalizedDescriptionKey: "User not authenticated"])))
            return
        }
        
        let notesRef = database.child("users").child(userId).child("notes")
        
        notesRef.observeSingleEvent(of: .value) { snapshot in
            var notes: [Note] = []
            
            for child in snapshot.children {
                if let snapshot = child as? DataSnapshot,
                   let note = Note.from(snapshot: snapshot) {
                    notes.append(note)
                }
            }
            
            // Sort by updated date, newest first
            notes.sort { $0.updatedAt > $1.updatedAt }
            completion(.success(notes))
        } withCancel: { error in
            completion(.failure(error))
        }
    }
    
    func observeNotes(completion: @escaping (Result<[Note], Error>) -> Void) {
        guard let userId = userId else {
            completion(.failure(NSError(domain: "FishNote", code: 401, userInfo: [NSLocalizedDescriptionKey: "User not authenticated"])))
            return
        }
        
        let notesRef = database.child("users").child(userId).child("notes")
        
        notesRef.observe(.value) { snapshot in
            var notes: [Note] = []
            
            for child in snapshot.children {
                if let snapshot = child as? DataSnapshot,
                   let note = Note.from(snapshot: snapshot) {
                    notes.append(note)
                }
            }
            
            notes.sort { $0.updatedAt > $1.updatedAt }
            completion(.success(notes))
        } withCancel: { error in
            completion(.failure(error))
        }
    }
    
    func deleteNote(_ noteId: String, completion: @escaping (Result<Void, Error>) -> Void) {
        guard let userId = userId else {
            completion(.failure(NSError(domain: "FishNote", code: 401, userInfo: [NSLocalizedDescriptionKey: "User not authenticated"])))
            return
        }
        
        let noteRef = database.child("users").child(userId).child("notes").child(noteId)
        
        noteRef.removeValue { error, _ in
            if let error = error {
                completion(.failure(error))
            } else {
                completion(.success(()))
            }
        }
    }
}
