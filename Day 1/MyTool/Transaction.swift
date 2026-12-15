import Foundation

enum TransactionType: String {
    case deposit = "Deposit"
    case withdrawal = "Withdrawal"
}

struct Transaction: Identifiable {
    let id: UUID
    let type: TransactionType
    let amount: Double
    let date: Date

    init(type: TransactionType, amount: Double, date: Date = Date()) {
        self.id = UUID()
        self.type = type
        self.amount = amount
        self.date = date
    }
}
