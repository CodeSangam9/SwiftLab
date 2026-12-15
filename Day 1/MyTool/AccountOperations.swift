import Foundation

protocol AccountOperations {
    func deposit(amount: Double) throws
    func withdraw(amount: Double) throws
    func displayDetails()
}
