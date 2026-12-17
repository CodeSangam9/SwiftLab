import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var items: [Item]

    @State private var isShowingAddItem = false
    @State private var itemName = ""
    @State private var dateOfBirth = Date.now
    @State private var selectedCategory: String?

    private let categories = ["Student", "Employed", "Professor", "Unemployed"]

    var body: some View {
        NavigationSplitView {
            List {
                ForEach(items) { item in
                    NavigationLink {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("User Name : \(item.name.isEmpty ? "Untitled Note" : item.name)")
                                .font(.title2).bold()
                                .frame(maxWidth: .infinity, alignment: .leading)

                            Text("Category: \(item.category ?? "Not selected")")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)

                            Text("Date of Birth: \(item.dateOfBIrth.formatted(date: .long, time: .omitted))")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)

                        }
                        .padding()
                        .navigationTitle("User Details")
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.name.isEmpty ? "Untitled Note" : item.name)
                                .font(.headline)
                            Text(item.timestamp, format: Date.FormatStyle(date: .numeric, time: .shortened))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .onDelete(perform: deleteItems)
            }
            .navigationTitle("All Users")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    EditButton()
                }
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        itemName = ""
                        dateOfBirth = .now
                        selectedCategory = nil
                        isShowingAddItem = true
                    } label: {
                        Label("Add user Details", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $isShowingAddItem) {
                NavigationStack {
                    Form {
                        TextField("User Name", text: $itemName).bold()

                        DatePicker(
                            "Date of Birth",
                            selection: $dateOfBirth,
                            in: ...Date.now,
                            displayedComponents: .date
                        )

                        Picker("Category", selection: $selectedCategory) {
                            Text("Choose a category")
                                .tag(nil as String?)

                            ForEach(categories, id: \.self) { category in
                                Text(category)
                                    .tag(category as String?)
                            }
                        }
                        .pickerStyle(.wheel)
                    }
                    .navigationTitle("Add User Details")
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Cancel") {
                                isShowingAddItem = false
                            }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Save") {
                                addItem()
                                isShowingAddItem = false
                            }
                            .disabled(
                                itemName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                || selectedCategory == nil
                            )
                        }
                    }
                }
            }
        } detail: {
            ContentUnavailableView("Select a note", systemImage: "note.text")
        }
    }

    private func addItem() {
        let name = itemName.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !name.isEmpty, let selectedCategory else {
            return
        }

        withAnimation {
            modelContext.insert(
                Item(
                    name: name,
                    timestamp: .now,
                    dateOfBirth: dateOfBirth,
                    category: selectedCategory
                )
            )
        }
    }

    private func deleteItems(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(items[index])
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Item.self, inMemory: true)
}
