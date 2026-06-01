import Foundation
var r = Review()
let now = Date()
for day in [1,6,15] {
    r.grade(4, at:now)
    precondition(r.days == day && r.due > now)
}
for _ in 0..<10 { r.grade(1) }
precondition(r.streak == 0 && r.ease == 1.3)
precondition(similarity("Straße!", " STRASSE ") == 100)
precondition(similarity("Haus", "Maus") == 75)
precondition(similarity("Hallo","") == 0)
precondition(Set(deck.map(\.id)).count == 50)
print("Passed")
