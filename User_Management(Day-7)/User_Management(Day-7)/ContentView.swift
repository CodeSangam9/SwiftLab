import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = UserViewModel()

    var body: some View {
        NavigationStack {
            Form {
                Section("User details") {
                    TextField("Enter your name", text: $viewModel.name)
                        .textInputAutocapitalization(.words)
                        .autocorrectionDisabled()

                    Toggle("Active user", isOn: $viewModel.isActive)

                    HStack {
                        Button(viewModel.isEditing ? "Update User" : "Save User") {
                            Task { await viewModel.saveUser() }
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(viewModel.isLoading)

                        if viewModel.isEditing {
                            Button("Cancel") {
                                viewModel.clearForm()
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                }

                Section {
                    if viewModel.isLoading && viewModel.users.isEmpty {
                        ProgressView("Loading users...")
                    } else if viewModel.users.isEmpty {
                        Text("No users available.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(viewModel.users) { user in
                            HStack(spacing: 12) {
                                Button {
                                    viewModel.select(user)
                                } label: {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(user.name)
                                            .foregroundStyle(.primary)
                                        Text("ID: \(user.id)")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)

                                Image(systemName: user.active ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(user.active ? .green : .secondary)

                                Button(role: .destructive) {
                                    Task { await viewModel.deleteUser(user) }
                                } label: {
                                    Image(systemName: "trash")
                                }
                                .buttonStyle(.borderless)
                                .accessibilityLabel("Delete \(user.name)")
                            }
                        }
                    }
                } header: {
                    HStack {
                        Text("Users")
                        Spacer()
                        Button {
                            Task { await viewModel.loadUsers() }
                        } label: {
                            Image(systemName: "arrow.clockwise")
                        }
                        .accessibilityLabel("Refresh users")
                    }
                }
            }
            .navigationTitle("User Management")
            .task {
                await viewModel.loadUsers()
            }
            .alert("Something went wrong", isPresented: Binding(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.errorMessage = nil } }
            )) {
                Button("OK", role: .cancel) {
                    viewModel.errorMessage = nil
                }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
            .safeAreaInset(edge: .bottom) {
                if let message = viewModel.statusMessage {
                    Text(message)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                        .background(.bar)
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
