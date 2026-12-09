import Foundation

struct Monk: Codable, Equatable, Identifiable, Sendable {
    static let defaultName = "Milo"

    let id: UUID
    let name: String

    init(id: UUID = UUID(), name: String) {
        self.id = id
        self.name = name
    }
}
