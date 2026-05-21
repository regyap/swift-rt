import Foundation

enum DatabaseError: Error, LocalizedError {
    case userNotFound
    case alreadyFriends
    case cannotAddSelf

    var errorDescription: String? {
        switch self {
        case .userNotFound:   return "User not found."
        case .alreadyFriends: return "You are already friends with this user."
        case .cannotAddSelf:  return "You cannot add yourself as a friend."
        }
    }
}

class DatabaseManager: ObservableObject {
    static let shared = DatabaseManager()

    // Simulated user table
    @Published private(set) var users: [User] = [
        User(username: "alice",   displayName: "Alice"),
        User(username: "bob",     displayName: "Bob"),
        User(username: "charlie", displayName: "Charlie"),
        User(username: "diana",   displayName: "Diana"),
    ]

    // Simulated friends table keyed by the current user's id
    @Published private(set) var friends: [Friend] = []

    // The logged-in user
    let currentUser = User(username: "me", displayName: "Me")

    private init() {}

    // MARK: - Add Friend

    /// Adds a user as a friend of the current user.
    /// - Parameter username: The username to look up in the database.
    /// - Throws: `DatabaseError` if the operation is invalid.
    @discardableResult
    func addFriend(byUsername username: String) throws -> Friend {
        guard let target = users.first(where: { $0.username.lowercased() == username.lowercased() }) else {
            throw DatabaseError.userNotFound
        }
        guard target != currentUser else {
            throw DatabaseError.cannotAddSelf
        }
        guard !friends.contains(where: { $0.user == target }) else {
            throw DatabaseError.alreadyFriends
        }

        let newFriend = Friend(user: target)
        friends.append(newFriend)
        return newFriend
    }

    // MARK: - Remove Friend

    func removeFriend(_ friend: Friend) {
        friends.removeAll { $0.id == friend.id }
    }
}
