import Foundation

class BankAccount: AccountOperations {
    let accountNumber: Int
    let accountHolder: String
    let address: Address
    private(set) var balance: Double
    var accountType: AccountType { .CURRENT }
    private(set) var transactions: [Transaction] = []

    init(accountNumber: Int, accountHolder: String, address: Address, balance: Double) {
        self.accountNumber = accountNumber
        self.accountHolder = accountHolder
        self.address = address
        self.balance = balance
        if balance > 0 {
            transactions.append(Transaction(type: .deposit, amount: balance))
        }
    }

    func deposit(amount: Double) throws {
        guard amount > 0 else {
            throw BankingError.invalidAmount
        }
        balance += amount
        transactions.append(Transaction(type: .deposit, amount: amount))
    }

    func withdraw(amount: Double) throws {
        guard amount > 0 else {
            throw BankingError.invalidAmount
        }
        guard amount <= balance else {
            throw BankingError.insufficientBalance
        }
        balance -= amount
        transactions.append(Transaction(type: .withdrawal, amount: amount))
    }

    func displayDetails() {
        print("---------------------------------")
        print("Account Number : \(accountNumber)")
        print("Account Holder : \(accountHolder)")
        print("Account Type   : \(accountType.rawValue)")
        print("Address        : \(address.street), \(address.city), \(address.state) \(address.postalCode), \(address.country)")
        print("Balance        : \(balance.currency)")
        print("----------------------------------")
    }

    func displayTransactionHistory() {
        guard !transactions.isEmpty else {
            print("No transactions recorded for this account.")
            return
        }

        print("Transaction History:")
        for transaction in transactions {
            let date = transaction.date.formatted(date: .numeric, time: .shortened)
            print("\(date) | \(transaction.type.rawValue) | \(transaction.amount.currency)")
        }
    }

    deinit {
        print("Account \(accountNumber) released from memory")
    }
}
