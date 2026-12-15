import Foundation

//1. Custom banking errors

enum BankingError: Error {
    case accountNotFound
    case invalidAmount
    case insufficientBalance
    case accountAlreadyExists
    case sameAccountTransfer
    case minimumBalanceViolation
}


//2. Protocol describing account behaviour
protocol AccountOperations {
    func deposit(amount: Double) throws
    func withdraw(amount: Double) throws
    func displayDetails()
}


//3. Structured account address
struct Address {
    let street: String
    let city: String
    let state: String
    let postalCode: String
    let country: String
}


//4. Account Class
class BankAccount: AccountOperations {
    let accountNumber: Int
    let accountHolder: String
    let address: Address
    private(set) var balance: Double
    var accountType: AccountType { .CURRENT }
    private(set) var transactions: [Transaction] = []
    
    init(accountNumber: Int, accountHolder: String, address: Address, balance: Double){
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
    deinit{
        print("Account \(accountNumber) released from memory")
    }
}

//4. Extension for currency formatting
extension Double{
    var currency: String{
        String(format: " %.2f", self)
    }
}

//5. Account Manager
class AccountManager {
    private var accounts: [Int: BankAccount] = [:]
    func createAccount(name: String, accountNumber: Int,
                       address: Address, initialDeposit: Double,
                       type: AccountType = .CURRENT,
                       minimumBalance: Double = 1000) throws {
        guard accounts[accountNumber] == nil else {
            throw BankingError.invalidAmount
        }

        let account: BankAccount
        switch type {
        case .SAVINGS:
            guard initialDeposit >= minimumBalance else {
                throw BankingError.minimumBalanceViolation
            }
            account = SavingsAccount(accountNumber: accountNumber,
                                     accountHolder: name,
                                     address: address,
                                     balance: initialDeposit,
                                     minimumBalance: minimumBalance)
        case .CURRENT:
            account = CurrentAccount(accountNumber: accountNumber,
                                     accountHolder: name,
                                     address: address,
                                     balance: initialDeposit)
        }
        accounts[accountNumber] = account
        print("Account Created Successfully!")
    }
    func findAccount(accountNumber: Int) -> BankAccount? {
        accounts[accountNumber]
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
    func transferMoney(from senderNumber: Int, to receiverNumber: Int,
                       amount: Double) throws {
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
        
        // validate before changing either account.
        try sender.withdraw(amount: amount)
        try receiver.deposit(amount: amount)
        print("Transfer Successful!")
    }
    
    func displayAccount(accountNumber: Int){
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
    
    func displayAllAccounts(){
        guard !accounts.isEmpty else{
            print("No accounts available.")
            return
        }
        print("\nACCOUNT NUMBER    NAME    BALANCE")
        for account in accounts.values.sorted(by: {
            $0.accountNumber<$1.accountNumber
        }){
            print("\(account.accountNumber) \(account.accountHolder) \(account.balance.currency)")
        }
    }
}

//6. Closure-based transaction wrapper

func performTransaction(
    operation: ()throws->Void,
    completion: (Bool)->Void
){
    do{
        try operation()
        completion(true)
    }catch{
        printError(error: error)
        completion(false)
    }
}

//7. Convert errors into redable messages

func printError(error: Error){
    switch error{
    case BankingError.accountNotFound:
           print("Error: Account not found")
    case BankingError.invalidAmount:
           print("Error: Invalid amount!")
    case BankingError.insufficientBalance:
           print("Error: Insufficient balance!")
    case BankingError.accountAlreadyExists:
           print("Error: Account already exists!")
    case BankingError.sameAccountTransfer:
           print("Error: Cannot transfer to the same account!")
    case BankingError.minimumBalanceViolation:
           print("Error: The savings account minimum balance would be violated.")
    default:
           print("Unexpected error!")
    }
}


//8. Main Menu
func startBankingApplication() {
    
    let bank = AccountManager()
    var isRunning = true
    
    while isRunning{
        print("""
        ====================================
                BANK ACCOUNT MANAGEMENT
        ====================================
           1. Create Account
           2. View Account Details
           3. Deposit Money
           4. Withdraw Money
           5. Transfer Money
           6. Display All Accounts
           7. View Transaction History
           8. Exit
           Enter your choice:
        """)
        
        guard let choice = readLine(),
              let option = Int(choice)else{
            print("Invalid menu choice!")
            continue
        }
        
        
        switch option {
        case 1:
            print("Enter account holder name:")
            let name = readLine() ?? ""
            
            print("Street address:")
            let street = readLine() ?? ""

            print("City:")
            let city = readLine() ?? ""

            print("State or province:")
            let state = readLine() ?? ""

            print("Postal code:")
            let postalCode = readLine() ?? ""

            print("Country:")
            let country = readLine() ?? ""

            let address = Address(
                street: street,
                city: city,
                state: state,
                postalCode: postalCode,
                country: country
            )

            print("Enter account number:")
            guard let number = Int(readLine() ?? "") else {
                print("Invalid account number!")
                continue
            }
            
            print("Choose account type (1. Savings, 2. Current):")
            guard let typeChoice = Int(readLine() ?? ""),
                  let accountType = typeChoice == 1 ? AccountType.SAVINGS :
                    (typeChoice == 2 ? AccountType.CURRENT : nil) else {
                print("Invalid account type!")
                continue
            }

            print("Enter initial deposit:")
            guard let amount = Double(readLine() ?? "") else {
                print("Invalid amount!")
                continue
            }

            performTransaction(operation: {
                try bank.createAccount(name: name,
                                       accountNumber: number,
                                       address: address,
                                       initialDeposit: amount,
                                       type: accountType)
            }, completion: { success in
                if success { print("Welcome, \(name)!") }
            })
            
        case 2:
            print("Enter account number:")
            if let number = Int(readLine() ?? "") {
                bank.displayAccount(accountNumber: number)
            } else {
                print("Invalid account number!")
            }
            
        case 3:
            print("Enter account number:")
            guard let number = Int(readLine() ?? "") else {
                print("Invalid account number!")
                continue
            }
            
            print("Enter deposit amount:")
            guard let amount = Double(readLine() ?? "") else {
                print("Invalid amount!")
                continue
            }
            
            performTransaction(operation: {
                try bank.depositMoney(accountNumber: number, amount: amount)
            }, completion: { success in
                if success { print("Transaction completed.") }
            })
            
        case 4:
            print("Enter account number:")
            guard let number = Int(readLine() ?? "") else {
                print("Invalid account number!")
                continue
            }
            
            print("Enter withdrawal amount:")
            guard let amount = Double(readLine() ?? "") else {
                print("Invalid amount!")
                continue
            }
            
            performTransaction(operation: {
                try bank.withdrawMoney(accountNumber: number, amount: amount)
            }, completion: { success in
                if success { print("Transaction completed.") }
            })
            
        case 5:
            print("Enter sender account number:")
            guard let sender = Int(readLine() ?? "") else {
                print("Invalid account number!")
                continue
            }
            
            print("Enter receiver account number:")
            guard let receiver = Int(readLine() ?? "") else {
                print("Invalid account number!")
                continue
            }
            
            print("Enter transfer amount:")
            guard let amount = Double(readLine() ?? "") else {
                print("Invalid amount!")
                continue
            }
            
            performTransaction(operation: {
                try bank.transferMoney(from: sender, to: receiver, amount: amount)
            }, completion: { success in
                if success { print("Money transferred successfully!") }
            })
            
        case 6:
            bank.displayAllAccounts()
            
        case 7:
            print("Enter account number:")
            if let number = Int(readLine() ?? "") {
                bank.displayTransactionHistory(accountNumber: number)
            } else {
                print("Invalid account number!")
            }

        case 8:
            isRunning = false
            print("Thank you for using our banking application!")

        default:
            print("Invalid choice!")
        }
    }
}
