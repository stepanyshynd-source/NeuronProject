import Foundation

struct InspirationItem: Identifiable {
    let id = UUID()
    let content: String
    let author: String?
}

struct Song: Identifiable {
    let id = UUID()
    let title: String
    let fileName: String
}


struct FavoriteItem: Identifiable, Codable {
    var id = UUID()
    let type: InspirationType
    let content: String
    let originalAuthor: String?

    enum CodingKeys: String, CodingKey {
        case id
        case type
        case content
        case originalAuthor
        case author
    }

    init(id: UUID = UUID(), type: InspirationType, content: String, originalAuthor: String?) {
        self.id = id
        self.type = type
        self.content = content
        self.originalAuthor = originalAuthor
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        if let idString = try? container.decode(String.self, forKey: .id), let uuid = UUID(uuidString: idString) {
            self.id = uuid
        } else if let uuid = try? container.decode(UUID.self, forKey: .id) {
            self.id = uuid
        } else {
            self.id = UUID()
        }

        self.type = try container.decode(InspirationType.self, forKey: .type)

        self.content = try container.decode(String.self, forKey: .content)

        if let original = try? container.decodeIfPresent(String.self, forKey: .originalAuthor) {
            self.originalAuthor = original
        } else {
            self.originalAuthor = try? container.decodeIfPresent(String.self, forKey: .author)
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id.uuidString, forKey: .id)
        try container.encode(type, forKey: .type)
        try container.encode(content, forKey: .content)
        try container.encodeIfPresent(originalAuthor, forKey: .originalAuthor)
    }
}
