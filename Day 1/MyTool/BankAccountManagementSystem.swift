import Foundation

// AccountManager is defined in AccountManager.swift.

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
           8. Search Accounts by Name
           9. Delete Account
           10. Exit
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
            print("Enter a name to search:")
            let searchTerm = readLine() ?? ""
            let matches = bank.searchAccounts(byName: searchTerm)

            if matches.isEmpty {
                print("No matching accounts found.")
            } else {
                matches.forEach { $0.displayDetails() }
            }
            
        case 9:
            print("Enter account number to delete:")
            guard let number = Int(readLine() ?? "") else {
                print("Invalid account number!")
                continue
            }

            performTransaction(operation: {
                try bank.deleteAccount(accountNumber: number)
            }, completion: { success in
                if success {
                    print("Account deleted.")
                }
            })

        case 10:
            isRunning = false
            print("Thank you for using our banking application!")

        default:
            print("Invalid choice!")
        }
    }
}
