import SwiftUI
import Playgrounds
import SwiftData

struct ContentView: View {
    // Responsible for data manipulation (Insert, Update & Delete)
    @Environment(\.modelContext) var modelContext

    // Used for fetching data
    @Query var items: [Item]
    // Stores local mutable state and triggers a UI update when changed.
    // @State - > data binding [Two way data binding] -> used to store the variable
    @State var username = ""

    var body: some View {
        VStack {
            // Trigger insert action
            Button(action: {
                addItem()
            }, label: {
                Text("Add Item")
            })
            
            TextField("Enter your name", text: $username).textFieldStyle(.roundedBorder).padding(.horizontal); Text("Hello, \(username)")

            // Display fetched items as a list
            List {
                ForEach(items) { item in
                    Text(item.timestamp.formatted())
                }
            }
        }
    }

    // Insert new data
    func addItem() {
        let item = Item()
        modelContext.insert(item)
    }
}


#Preview {
    ContentView().modelContainer(for: Item.self, inMemory: true)
}


