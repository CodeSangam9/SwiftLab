import Foundation

class AccountManager {
    private var accounts: [Int: BankAccount] = [:]

    func createAccount(
        name: String,
        accountNumber: Int,
        address: Address,
        initialDeposit: Double,
        type: AccountType = .CURRENT,
        minimumBalance: Double = 1000
    ) throws {
        guard accounts[accountNumber] == nil else {
            throw BankingError.invalidAmount
        }

        let account: BankAccount
        switch type {
        case .SAVINGS:
            guard initialDeposit >= minimumBalance else {
                throw BankingError.minimumBalanceViolation
            }
            account = SavingsAccount(
                accountNumber: accountNumber,
                accountHolder: name,
                address: address,
                balance: initialDeposit,
                minimumBalance: minimumBalance
            )
        case .CURRENT:
            account = CurrentAccount(
                accountNumber: accountNumber,
                accountHolder: name,
                address: address,
                balance: initialDeposit
            )
        }
        accounts[accountNumber] = account
        print("Account Created Successfully!")
    }

    func findAccount(accountNumber: Int) -> BankAccount? {
        accounts[accountNumber]
    }

    func deleteAccount(accountNumber: Int) throws {
        guard accounts.removeValue(forKey: accountNumber) != nil else {
            throw BankingError.accountNotFound
        }
    }

    func searchAccounts(byName searchTerm: String) -> [BankAccount] {
        accounts.values.filter { account in
            account.accountHolder.localizedCaseInsensitiveContains(searchTerm)
        }
    }

    func depositMoney(accountNumber: Int, amount: Double) throws {
        guard let account = findAccount(accountNumber: accountNumber) else {
            throw BankingError.accountNotFound
        }
        try account.deposit(amount: amount)
        print("Deposit Successful! New Balance: \(account.balance.currency)")
    }

    func withdrawMoney(accountNumber: Int, amount: Double) throws {
        guard let account = findAccount(accountNumber: accountNumber) else {
            throw BankingError.accountNotFound
        }
        try account.withdraw(amount: amount)
        print("Withdrawl Successful! Remaining balance: \(account.balance.currency)")
    }

    func transferMoney(from senderNumber: Int, to receiverNumber: Int, amount: Double) throws {
        guard senderNumber != receiverNumber else {
            throw BankingError.sameAccountTransfer
        }
        guard let sender = findAccount(accountNumber: senderNumber),
              let receiver = findAccount(accountNumber: receiverNumber) else {
            throw BankingError.accountNotFound
        }
        guard amount > 0 else {
            throw BankingError.invalidAmount
        }

        // Validate before changing either account.
        try sender.withdraw(amount: amount)
        try receiver.deposit(amount: amount)
        print("Transfer Successful!")
    }

    func displayAccount(accountNumber: Int) {
        guard let account = findAccount(accountNumber: accountNumber) else {
            print("Account not found!")
            return
        }
        account.displayDetails()
    }

    func displayTransactionHistory(accountNumber: Int) {
        guard let account = findAccount(accountNumber: accountNumber) else {
            print("Account not found!")
            return
        }
        account.displayTransactionHistory()
    }

    func displayAllAccounts() {
        guard !accounts.isEmpty else {
            print("No accounts available.")
            return
        }
        print("\nACCOUNT NUMBER    NAME    BALANCE")
        for account in accounts.values.sorted(by: {
            $0.accountNumber < $1.accountNumber
        }) {
            print("\(account.accountNumber) \(account.accountHolder) \(account.balance.currency)")
        }
    }
}


extension Double {
    var currency: String {
        String(format: " %.2f", self)
    }
}
