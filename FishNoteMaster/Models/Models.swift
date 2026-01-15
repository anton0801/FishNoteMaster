import Foundation
import FirebaseDatabase

enum NoteType: String, Codable {
    case note
    case list
}

enum FishColor: String, Codable, CaseIterable {
    case blue = "#4FC3F7"
    case turquoise = "#6FE3C1"
    case cyan = "#00BCD4"
    case lightBlue = "#81D4FA"
    
    var displayName: String {
        switch self {
        case .blue: return "Blue"
        case .turquoise: return "Turquoise"
        case .cyan: return "Cyan"
        case .lightBlue: return "Light Blue"
        }
    }
}

struct Note: Identifiable, Codable, Equatable {
    var id: String = UUID().uuidString
    var title: String
    var content: String
    var type: NoteType
    var fishColor: FishColor
    var tags: [String]
    var createdAt: Date
    var updatedAt: Date
    var items: [ChecklistItem]?
    
    init(
        id: String = UUID().uuidString,
        title: String,
        content: String,
        type: NoteType,
        fishColor: FishColor,
        tags: [String] = [],
        items: [ChecklistItem]? = nil
    ) {
        self.id = id
        self.title = title
        self.content = content
        self.type = type
        self.fishColor = fishColor
        self.tags = tags
        self.createdAt = Date()
        self.updatedAt = Date()
        self.items = items
    }
    
    var dictionary: [String: Any] {
        var dict: [String: Any] = [
            "id": id,
            "title": title,
            "content": content,
            "type": type.rawValue,
            "fishColor": fishColor.rawValue,
            "tags": tags,
            "createdAt": createdAt.timeIntervalSince1970,
            "updatedAt": updatedAt.timeIntervalSince1970
        ]
        
        if let items = items {
            dict["items"] = items.map { $0.dictionary }
        }
        
        return dict
    }
    
    static func from(snapshot: DataSnapshot) -> Note? {
        guard let dict = snapshot.value as? [String: Any],
              let id = dict["id"] as? String,
              let title = dict["title"] as? String,
              let content = dict["content"] as? String,
              let typeString = dict["type"] as? String,
              let type = NoteType(rawValue: typeString),
              let colorString = dict["fishColor"] as? String,
              let fishColor = FishColor(rawValue: colorString),
              let createdTimestamp = dict["createdAt"] as? Double,
              let updatedTimestamp = dict["updatedAt"] as? Double
        else { return nil }
        
        let tags = dict["tags"] as? [String] ?? []
        
        var items: [ChecklistItem]?
        if let itemsArray = dict["items"] as? [[String: Any]] {
            items = itemsArray.compactMap(ChecklistItem.from)
        }
        
        var note = Note(
            id: id,
            title: title,
            content: content,
            type: type,
            fishColor: fishColor,
            tags: tags,
            items: items
        )
        note.createdAt = Date(timeIntervalSince1970: createdTimestamp)
        note.updatedAt = Date(timeIntervalSince1970: updatedTimestamp)
        
        return note
    }
    
    static func == (lhs: Note, rhs: Note) -> Bool {
        lhs.id == rhs.id
    }
}

struct ChecklistItem: Identifiable, Codable, Equatable {
    var id: String = UUID().uuidString
    var text: String
    var isCompleted: Bool
    
    var dictionary: [String: Any] {
        [
            "id": id,
            "text": text,
            "isCompleted": isCompleted
        ]
    }
    
    static func from(_ dict: [String: Any]) -> ChecklistItem? {
        guard let id = dict["id"] as? String,
              let text = dict["text"] as? String,
              let isCompleted = dict["isCompleted"] as? Bool
        else { return nil }
        
        return ChecklistItem(id: id, text: text, isCompleted: isCompleted)
    }
}
