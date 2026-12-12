import Foundation
//         Project Function calling in main file
//import Foundation
//
//print("Banking application started!")
//
//startBankingApplication()


//--------------- Lab 1:

/*
let reader = "Mira"
#reader = "Vijay"

var pagesRead = 12

pagesRead += 8

let dailyGoal = 15

let goalMet = pagesRead >= dailyGoal

print("Reader: \(reader)")
print("Pages today: \(pagesRead)")
print("Goal met: \(goalMet)")

*/





//--------------- Lab 2:
/*
var rawRating: String? = "five"

if let text = rawRating, let rating = Int(text)
{
    print("Rating: \(rating)stars")
}
else
{
    print("Rating is missing or invalid")
}

let fallback = rawRating ?? "No rating"
print(fallback)
*/







//--------------- Lab 3:
/*
struct Progress
{
    var pages = 0
    var bookname = "New"
}

var first = Progress()
var second = first
second.pages = 10
second.bookname = "Pyhton"

print(first.pages, second.pages)
print(second.pages, second.bookname)

class Session { var pages = 0}
let a = Session()
let b = a
b.pages = 10
print(a.pages, b.pages)
*/

//                                or

/*
struct Point {var x : Int; var y : Int}
class Player {var name = "Rin"}

var p1 = Point(x : 1, y : 2)
var p2 = p1
p2.x = 9

let a = Player()
let b = a
b.name = "Kai"
*/

//                                or

/*
struct Student{
    var name : String
//    var marks : Int = 50
    var marks : Int
    
    init(name: String, marks: Int) {
        self.name = name
        self.marks = marks
    }
    
    init(name : String){
        self.name = "ram"
        self.marks = 23
    }
    
    func result() -> String{
    marks >= 40 ? "Pass" : "Fail"
    }
}
var st = Student(name: "Sangam", marks: 89)
print(st.result())
//var st1 = Student(name: "San")
//print(st1.result())
*/

//                                 or


/*
class BankAccount{
    let holder : String
    var balance : Double
    
    init(holder : String, balance : Double){
        self.holder = holder
        self.balance = balance
    }
//    func deposit(amount: Double){
//        guard amount > 0 else {return}
//        balance += amount
//    }
    func deposit(amount: Double){
        if(amount > 0){
            balance += amount
        }else {
            return
        }
}
func displayBalance() {
    print("Current Balance: \(balance)")
}
}

let account1 = BankAccount(holder: "Sangmeshwar", balance: 5000)

account1.deposit(amount: 1000)
account1.displayBalance()
*/






//--------------- Lab 4:

/*
enum Download {
    case waiting
    case finished(fileName : String)
    case failed(message : String)
}
let result = Download.finished(fileName: "notes.pdf")
switch result {
case .waiting: print("Queued")
case .finished(let file): print(file)
case .failed(let message): print(message)
}
*/

//                     or


//---------------------------------------------------------------------------------------------------------------
// Protocols
/*
protocol Summarizable{
    var summary: String{get}
    var value: Int{get}
}
struct Book : Summarizable{
    let title: String
    var summary: String{ "Book: \(title)"}
    var value = 12
    }
var book = Book(title: "Learn")
print(book.title)
*/



//---------------------------------------------------------------------------------------------------------------
// Closures
/*
import Foundation

let names = ["Kishor", "Vinay", "Sara", "Jeeva"]

let sorted = names.sorted{
    left, right in left.count < right.count
}

let charSorted = names.sorted{
    $0.localizedStandardCompare($1) == .orderedAscending
}
print(sorted)
print(charSorted)
*/



//---------------------------------------------------------------------------------------------------------------
// Error handling with do, try, catch
/*
enum InputError: Error {case negative}
func squareRootInput(value: Int) throws -> Int{
    guard value >= 0 else {throw InputError.negative}
    return value
}
do
{
let result = try squareRootInput(value: -3)
print(result)
}
catch InputError.negative
{
print("Enter zero or a positive number")
}
catch
{
print("Unexpected error: \(error)")
}

//let positive = try! squareRootInput(value:  4)
//print(positive)
*/



//---------------------------------------------------------------------------------------------
// Extensions
/*
extension String {
    var wordCount: Int {
        split { $0.isWhitespace }.count
    }
}

let note = "Swift reads clearly"
print(note.wordCount)
*/






//                          DAY 2

//                       4. CLOSURES
//---------------------------------------------------------------------------------------------


//4.1. closure syntax
/*
let add: (Int, Int) -> Int = {a, b in
                    return a + b}
print(add(4,6))
*/

//---------------------------------------------------------------------------------------------
//4.2. Closures with collection methods
/*
let numbers = [1, 2, 3, 4, 5, 6]


let doubled = numbers.map{ number in number * 2}
let evens = numbers.filter{ $0.isMultiple(of: 2)}
let total = numbers.reduce(0){partial, value in partial + value}

print(doubled)
print(evens)
print(total)
*/


//---------------------------------------------------------------------------------------------
//4.3. Trailing and escaping closures
/*
func calculate(a: Int, b: Int,
               using operation: (Int, Int) -> Int) -> Int {
    operation(a, b)
}

let product = calculate(a: 6, b: 7) {$0 * $1}
print(product) // 2

var savedCompletion : (() -> Void)?

func register(completion: @escaping () -> Void) {
    savedCompletion = completion
}

register {
    print("This runs later")
}
savedCompletion?()
*/


//---------------------------------------------------------------------------------------------
//4.4. Capturing self and avoiding cycles
/*
class ScreenController {
    var onFinish: (() -> Void)?

    func configure() {
        onFinish = { [weak self] in
            self?.finish()
        }

    }

    func finish() {
        print("Finished")
    }
}
//let controller = ScreenController()
//
//controller.configure()
//controller.onFinish?()  // Finished
*/


//                       5. EXTENSIONS
//---------------------------------------------------------------------------------------------
// 1.
/*
extension String{
    var trimmed: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }
    var isBlank: Bool {
        trimmed.isEmpty
    }
}

let message = "     Swift is fun     "
print(message.trimmed)
print("     ".isBlank)
*/

//---------------------------------------------------------------------------------------------
// 2. Extending Int and Array
/*
extension Int{
    var isEven: Bool { self % 2 == 0}
    
    func squared() -> Int {
        self * self
    }
}

print(8.isEven)
print(5.squared())

extension Array where Element == Int {
    var total: Int {
        reduce(0, +)
    }
}

print([2, 4, 6].total)
*/



//                       6. ERROR HANDLING: DO, TRY AND CATCH
//---------------------------------------------------------------------------------------------


enum BankError: Error {
    case invalidAmount
    case insufficientFunds
}

struct Wallet {
    var balance: Double
    
    mutating func withdraw( amount: Double) throws {
        guard amount > 0 else {
            throw BankError.invalidAmount
        }
        guard amount <= balance else {
            throw BankError.insufficientFunds
        }
        balance -= amount
    }
}

var wallet = Wallet(balance: 1000)

do{
    try wallet.withdraw(amount: 300)
    print("Remaining: \(wallet.balance)")
} catch BankError
