import Foundation
import Combine

@MainActor
final class UserViewModel: ObservableObject {
    @Published private(set) var users: [User] = []
    @Published var name = ""
    @Published var isActive = true
    @Published var selectedUserID: Int?
    @Published private(set) var isLoading = false
    @Published var errorMessage: String?
    @Published var statusMessage: String?

    private let api = APIService()
    var isEditing: Bool { selectedUserID != nil }

    func loadUsers() async {
        isLoading = true
        defer { isLoading = false }

        do {
            users = try await api.fetchUsers()
            statusMessage = "Loaded \(users.count) users."
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func saveUser() async {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            errorMessage = "Please enter a name."
            return
        }

        isLoading = true
        defer { isLoading = false }

        do {
            if let id = selectedUserID {
                let updated = try await api.updateUser(id: id, name: trimmedName, active: isActive)
                if let index = users.firstIndex(where: { $0.id == id }) {
                    users[index] = updated
                }
                statusMessage = "User updated."
            } else {
                let created = try await api.createUser(name: trimmedName, active: isActive)
                users.insert(created, at: 0)
                statusMessage = "User created."
            }
            clearForm()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func select(_ user: User) {
        selectedUserID = user.id
        name = user.name
        isActive = user.active
        statusMessage = "Editing user #\(user.id)."
    }

    func deleteUser(_ user: User) async {
        isLoading = true
        defer { isLoading = false }

        do {
            try await api.deleteUser(id: user.id)
            users.removeAll { $0.id == user.id }
            if selectedUserID == user.id {
                clearForm()
            }
            statusMessage = "User deleted."
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func clearForm() {
        name = ""
        isActive = true
        selectedUserID = nil
    }
}





