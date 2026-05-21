import SwiftUI

struct FriendsView: View {
    @ObservedObject private var db = DatabaseManager.shared

    @State private var addUsername = ""
    @State private var filterText = ""
    @State private var errorMessage: String?
    @State private var showError = false

    private var filteredFriends: [Friend] {
        guard !filterText.isEmpty else { return db.friends }
        return db.friends.filter {
            $0.user.displayName.localizedCaseInsensitiveContains(filterText) ||
            $0.user.username.localizedCaseInsensitiveContains(filterText)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Add Friend") {
                    HStack {
                        TextField("Username", text: $addUsername)
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                        Button("Add") {
                            addFriend()
                        }
                        .disabled(addUsername.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                }

                Section("Friends (\(db.friends.count))") {
                    if db.friends.isEmpty {
                        Text("No friends yet.")
                            .foregroundStyle(.secondary)
                    } else if filteredFriends.isEmpty {
                        Text("No results for \"\(filterText)\".")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(filteredFriends) { friend in
                            VStack(alignment: .leading) {
                                Text(friend.user.displayName)
                                    .fontWeight(.semibold)
                                Text("@\(friend.user.username)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .onDelete { offsets in
                            offsets.map { filteredFriends[$0] }.forEach { db.removeFriend($0) }
                        }
                    }
                }
            }
            .navigationTitle("Friends")
            .searchable(text: $filterText, prompt: "Search friends")
            .alert("Error", isPresented: $showError, actions: {
                Button("OK", role: .cancel) {}
            }, message: {
                Text(errorMessage ?? "Unknown error")
            })
        }
    }

    private func addFriend() {
        let username = addUsername.trimmingCharacters(in: .whitespaces)
        do {
            try db.addFriend(byUsername: username)
            addUsername = ""
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }
}

#Preview {
    FriendsView()
}
