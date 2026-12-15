import Foundation

enum AccountType: String, Identifiable {
    case SAVINGS = "SAVINGS"
    case CURRENT = "CURRENT"

    var id: String { rawValue }
}

final class SavingsAccount: BankAccount {}

final class CurrentAccount: BankAccount {}
