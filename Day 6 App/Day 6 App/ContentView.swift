import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var items: [Item]

    @State private var isShowingAddItem = false
    @State private var itemName = ""
    @State private var dateOfBirth = Date.now

    var body: some View {
        NavigationSplitView {
            List {
                ForEach(items) { item in
                    NavigationLink {
                        VStack(alignment: .leading, spacing: 12) {
                            Text(item.name.isEmpty ? "Untitled Note" : item.name)
                                .font(.title)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            Text("Date of Birth: \(item.dateOfBIrth.formatted(date: .long, time: .omitted))")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)

                            Text(item.timestamp, format: Date.FormatStyle(date: .long, time: .shortened))
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .padding().navigationTitle("Note")
                        
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.name.isEmpty ? "Untitled Note" : item.name)
                                .font(.headline)
                            Text(item.timestamp, format : Date.FormatStyle(date: .numeric, time: .shortened))
                                .font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
                .onDelete(perform: deleteItems)
            }
            .navigationTitle("Notes")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    EditButton()
                }
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        itemName = ""
                        dateOfBirth = .now
                        isShowingAddItem = true
                    } label: {
                        Label("Add Note", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $isShowingAddItem) {
                NavigationStack {
                    Form {
                        TextField("Note title", text: $itemName)
                        DatePicker("Date of Birth", selection: $dateOfBirth, in: ...Date.now, displayedComponents: .date)
                    }
                    .navigationTitle("New Note")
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
                            .disabled(itemName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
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
        guard !name.isEmpty else { return }

        withAnimation {
            modelContext.insert(Item(name: name, timestamp: .now, dateOfBirth: dateOfBirth))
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

