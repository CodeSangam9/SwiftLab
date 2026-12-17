import SwiftUI


struct ContentView: View {
    @State private var players: [player] = [
        player(name: "Vijay", score: 76),
        player(name: "Dhoni", score:77),
        player(name: "Dhanush", score: 100),
    ]
    var body: some View {
        VStack(alignment: .leading) {
            Text("Score Keeper")
                .font(.title)
                .bold()
                .padding(.bottom)
            Grid {
                GridRow {
                    Text("Player")
                        .gridColumnAlignment(.leading)
                    Text("Score")
                }
                .font(.headline)
                ForEach($players) { $player in
                    GridRow {
                        TextField("Name", text: $player.name)
                        Text("\(player.score)")
                        Stepper("\(player.score)", value: $player.score)
                            .labelsHidden()
                    }
                }
            }
            .padding(.vertical)
            Button("Add Player", systemImage: "plus") {
                players.append(player(name: "", score: 0))
            }
            Spacer()
        }
        .padding()
    }
}
#Preview {
    ContentView()
}
