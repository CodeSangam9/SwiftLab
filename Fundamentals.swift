//functional + O0PL
// function class X


//                                      1. function
/*
func sum (_ name: String) -> String{
    return name
}
let result = sum("Sangam")
print (result)
*/

//--------------------------------------------------------------------------------------
/*
func sum (name: String, age : Int ) -> String{
    return name
}
let result = sum("Sangam")
print (result)
*/

//--------------------------------------------------------------------------------------
/*
func sum (_ name:String, age: Int=10)-> (firstName:String, agel:Int){
    return (name, age)
}
let result = sum("Pariwesh")
print(result)
*/

//--------------------------------------------------------------------------------------


//                              2. Closure -> function
/*
let numbers = [3,-1, 5,2]
let sortedArray = numbers.sorted()
print(sortedArray)
*/

//--------------------------------------------------------------------------------------
/*
let numbers = [3,-1, 5,2]
let sortedArray = numbers.sorted(by: {first , second in return first > second})
print(sortedArray)
*/

//--------------------------------------------------------------------------------------
/*
let numbers = [3,-1, 5,2]
func closuresortDesc (first:Int, second:Int) -> Bool {return first > second } //option 1
let sortedArray = numbers.sorted (by:closuresortDesc)
// let sortedArray = numbers.sorted (by: {first, second in return first > second }) // option 2 print (sortedArray)
let array2 = [4,-5,2,42]
let sortedArray2 = array2.sorted (by: { $0 > $1}) // option 3, shortest way
print(sortedArray2)
let multiplied = sortedArray2.map({$0*2})
print (multiplied)
*/

//--------------------------------------------------------------------------------------
/*
struct Student{
    var name: String 
    var marks: Int
}
let students = [Student (name: "Kishor", marks: 89),
                Student (name: "Vijay", marks: 81), 
                Student (name: "Pariwesh", marks: 78)]

//sort students array in ascending order of marks?
let Asc_sorted_students =  students.sorted(by: {$0.marks < $1.marks}) //ascending order
let desc_sorted_tudents =  students.sorted(by: {$0.marks > $1.marks}) //descending order
print(students)
print(Asc_sorted_students)
print(desc_sorted_tudents)
*/

//--------------------------------------------------------------------------------------
/*
struct Student{
    var name: String 
    var marks: Int
}
let students = [Student (name: "Kishor", marks: 89),
                Student (name: "Vijay", marks: 81), 
                Student (name: "Pariwesh", marks: 78)]

//sort students array in ascending order of marks?
let Asc_sorted_students =  students.sorted(by: {$0.marks < $1.marks}) //ascending order
let desc_sorted_tudents =  students.sorted(by: {$0.marks > $1.marks}) //descending order

for student in students{
    print(student.name, student.marks)
}
*/

//--------------------------------------------------------------------------------------
/*
for i in 1...5 {
    for j in 1...i {
        print("*", terminator: " ")
    }
    print()
}
*/

//                                   3. Array
//--------------------------------------------------------------------------------------
/*
var names : [String] = ["Amit", "Rahul", "Priyanka"]
names.append("Ram")      //add 
names.insert("Sangam", at : 1)      //add
names.insert("Tanvi", at : 2)       // add
names[0] = "Om"                    // replace
names.remove(at:0)                 // remove
print(names)

// Print count of characters for each strings
for name in names{
    print(name.count, terminator: " ")
}
*/

//                                   4.Set
//--------------------------------------------------------------------------------------
/*
var numbers : Set = [1,4,7,9,3]       // var numbers: Set<Int> = [1,4,7,9,3]

numbers.insert(34)
let result = numbers.remove(3)       
print(result)                       // Optional(3)
print(result!)                      // 3 (unrapped optional)
let result1 = numbers.remove(11)    
print(result1)                      // nil

print(numbers)
*/


//                                   5. Dictionary
//--------------------------------------------------------------------------------------
/*
var students : Dictionary =  ["Sangam" : 22, "Rahul" : 23] 
print(students["Rahul"])
print(students["Rahul"]!)

students["Priya"] = 20
students.removeValue(forKey: "Rahul")
print(students)

print(students.keys)
print(students.values)
*/

//--------------------------------------------------------------------------------------
// DataStructure every student has three subjects + marks (every student has 3 subjects)

//Write a function which accept this collection and 
//returns a new map with the total marks against each student how will you do that 
/*
let students: [String: [String: Int]] = [
    "Sangam": ["Physics": 85, "Maths": 89, "Chemistry": 76],
    "Ram": ["Physics": 65, "Maths": 95, "Chemistry": 68] ]

func calculateTotal(students: [String: [String: Int]]) -> [String: Int] {
    var result: [String: Int] = [:]

    for (student, marks) in students {
        let total = marks.values.reduce(0, +)
        result[student] = total
    }
    return result
}

let totalMarks = calculateTotal(students: students)
print(totalMarks)
*/


//                                   6. Inheritance
//--------------------------------------------------------------------------------------
/*
class Animal {
    func speak (){
        print(".....") 
    }
}
class Dog : Animal{
    override func speak(){
        print ("Woof")
}
}
let animal : Animal = Dog()
animal.speak()
*/

//--------------------------------------------------------------------------------------
/*
class Box: Equatable, Comparable {

    var name: String
    // Initializer
    init(_ name1: String) {
        name = name1
        print("In init")
    }
    // Deinitializer
    deinit {
        print("Object is destroyed")
    }

    // Equatable: Compare two objects for equality
    static func == (lhs: Box, rhs: Box) -> Bool {
        return lhs.name == rhs.name
    }
    // Comparable: Compare two objects
    static func < (lhs: Box, rhs: Box) -> Bool {
        return lhs.name < rhs.name
    }
}

// Creating objects
let b1 = Box("box1")
let b2 = Box("box2")

// Storing objects in an array
let boxes = [b1, b2]
// Sorting objects
let result = boxes.sorted()
print(result.map { $0.name })
*/

