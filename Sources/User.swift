import Foundation

struct User: Identifiable, Equatable {
    let id: UUID
    var username: String
    var displayName: String

    init(id: UUID = UUID(), username: String, displayName: String) {
        self.id = id
        self.username = username
        self.displayName = displayName
    }
}
struct Friend: Identifiable {
    let id: UUID
    let user: User
    let addedAt: Date

    init(id: UUID = UUID(), user: User, addedAt: Date = Date()) {
        self.id = id
        self.user = user
        self.addedAt = addedAt
    }
}
