import SwiftUI

enum FriendSortOrder: String, CaseIterable, Identifiable {
    case nameAscending  = "Name (A–Z)"
    case nameDescending = "Name (Z–A)"
    case dateAdded      = "Date Added"

    var id: String { rawValue }
}

struct SettingsView: View {
    @ObservedObject private var db = DatabaseManager.shared

    @AppStorage("friendSortOrder")   private var sortOrderRaw = FriendSortOrder.nameAscending.rawValue
    @AppStorage("showFriendCount")   private var showFriendCount = true
    @AppStorage("privateFriendList") private var privateFriendList = false

    @State private var showRemoveAllConfirmation = false
    @State private var filterText = ""

    private var sortOrder: FriendSortOrder {
        FriendSortOrder(rawValue: sortOrderRaw) ?? .nameAscending
    }

    private var sortedFriends: [Friend] {
        let sorted: [Friend]
        switch sortOrder {
        case .nameAscending:
            sorted = db.friends.sorted { $0.user.displayName < $1.user.displayName }
        case .nameDescending:
            sorted = db.friends.sorted { $0.user.displayName > $1.user.displayName }
        case .dateAdded:
            sorted = db.friends.sorted { $0.addedAt < $1.addedAt }
        }
        guard !filterText.isEmpty else { return sorted }
        return sorted.filter {
            $0.user.displayName.localizedCaseInsensitiveContains(filterText) ||
            $0.user.username.localizedCaseInsensitiveContains(filterText)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                // MARK: Display
                Section("Display") {
                    Picker("Sort Friends By", selection: $sortOrderRaw) {
                        ForEach(FriendSortOrder.allCases) { order in
                            Text(order.rawValue).tag(order.rawValue)
                        }
                    }

                    Toggle("Show Friend Count", isOn: $showFriendCount)
                    Toggle("Private Friend List", isOn: $privateFriendList)
                }

                // MARK: Friend List
                Section(showFriendCount ? "Friends (\(db.friends.count))" : "Friends") {
                    if db.friends.isEmpty {
                        Text("No friends added yet.")
                            .foregroundStyle(.secondary)
                    } else if sortedFriends.isEmpty {
                        Text("No results for \"\(filterText)\".")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(sortedFriends) { friend in
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(friend.user.displayName)
                                        .fontWeight(.semibold)
                                    Text("@\(friend.user.username)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Text(friend.addedAt.formatted(date: .abbreviated, time: .omitted))
                                    .font(.caption2)
                                    .foregroundStyle(.tertiary)
                            }
                        }
                        .onDelete { offsets in
                            offsets.map { sortedFriends[$0] }.forEach { db.removeFriend($0) }
                        }
                    }
                }

                // MARK: Danger Zone
                Section("Danger Zone") {
                    Button(role: .destructive) {
                        showRemoveAllConfirmation = true
                    } label: {
                        Label("Remove All Friends", systemImage: "trash")
                    }
                    .disabled(db.friends.isEmpty)
                }
            }
            .navigationTitle("Settings")
            .searchable(text: $filterText, prompt: "Search friends")
            .toolbar {
                EditButton()
            }
            .confirmationDialog(
                "Remove all friends?",
                isPresented: $showRemoveAllConfirmation,
                titleVisibility: .visible
            ) {
                Button("Remove All", role: .destructive) {
                    db.friends.forEach { db.removeFriend($0) }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will remove all \(db.friends.count) friend(s). This cannot be undone.")
            }
        }
    }
}

#Preview {
    SettingsView()
}
