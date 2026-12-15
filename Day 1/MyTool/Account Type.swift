import Foundation

enum AccountType: String, Identifiable {
    case SAVINGS = "SAVINGS"
    case CURRENT = "CURRENT"

    var id: String { rawValue }
}

final class SavingsAccount: BankAccount {
    override var accountType: AccountType { .SAVINGS }

    let minimumBalance: Double

    init(
        accountNumber: Int,
        accountHolder: String,
        address: Address,
        balance: Double,
        minimumBalance: Double = 1000
    ) {
        self.minimumBalance = minimumBalance
        super.init(
            accountNumber: accountNumber,
            accountHolder: accountHolder,
            address: address,
            balance: balance
        )
    }

    override func withdraw(amount: Double) throws {
        guard amount > 0 else {
            throw BankingError.invalidAmount
        }

        guard amount <= balance else {
            throw BankingError.insufficientBalance
        }
        guard balance - amount >= minimumBalance else {
            throw BankingError.minimumBalanceViolation
        }

        try super.withdraw(amount: amount)
    }
}

final class CurrentAccount: BankAccount {}
