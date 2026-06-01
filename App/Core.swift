import Foundation

struct Review: Codable {
    var due = Date.distantPast
    var streak = 0, days = 0
    var ease = 2.5
    mutating func grade(_ q: Int, at now: Date = Date()) {
        if q < 3 {
            days = 1
            streak = 0
        } else {
            days = streak == 0 ? 1 : streak == 1 ? 6 : Int((Double(days) * ease).rounded())
            streak += 1
        }
        let miss = Double(5 - q)
        ease = max(1.3, ease + 0.1 - miss * (0.08 + miss * 0.02))
        due = Calendar.current.date(byAdding: .day, value: days, to: now) ?? now
    }
}

func similarity(_ target: String, _ heard: String) -> Int {
    func clean(_ s: String) -> [Character] {
        Array(s.lowercased().replacingOccurrences(of: "ß", with: "ss")
            .split { !$0.isLetter && !$0.isNumber }.joined(separator: " "))
    }
    let a = clean(target), b = clean(heard)
    guard !a.isEmpty && !b.isEmpty else { return 0 }
    var row = Array(0...b.count)
    for (i,x) in a.enumerated() {
        var next = [i+1]
        for (j,y) in b.enumerated() {
            next.append(min(row[j+1]+1, next[j]+1, row[j]+(x == y ? 0 : 1)))
        }
        row = next
    }
    let distance: Double = Double(row[b.count])
    let length: Double = Double(max(a.count, b.count))
    let ratio: Double = distance / length
    let score: Double = 100.0 * (1.0 - ratio)
    return Int(score.rounded())
}

struct Phrase: Identifiable {
    let de: String, en: String
    var id: String { de }
}
let deck = """
Guten Morgen!|Good morning!
Wie heißen Sie?|What is your name? (formal)
Ich heiße Anna.|My name is Anna.
Woher kommst du?|Where are you from?
Ich komme aus Indien.|I come from India.
Ich wohne in Berlin.|I live in Berlin.
Wie geht es dir?|How are you?
Mir geht es gut, danke.|I'm well, thanks.
Freut mich!|Nice to meet you!
Bis morgen!|See you tomorrow!
Sprechen Sie Englisch?|Do you speak English?
Ich lerne Deutsch.|I'm learning German.
Bitte sprechen Sie langsamer.|Please speak more slowly.
Können Sie das wiederholen?|Can you repeat that?
Ich verstehe das nicht.|I don't understand that.
Wie schreibt man das?|How do you spell that?
Wo ist der Bahnhof?|Where is the station?
Wann fährt der Zug ab?|When does the train leave?
Eine Fahrkarte nach Köln, bitte.|One ticket to Cologne, please.
Ist dieser Platz frei?|Is this seat free?
Ich muss hier umsteigen.|I have to change here.
Gehen Sie geradeaus.|Go straight ahead.
Dann nach links.|Then to the left.
Die Apotheke ist rechts.|The pharmacy is on the right.
Was kostet das?|How much is that?
Ich hätte gern ein Brot.|I'd like a loaf of bread.
Ein Glas Wasser, bitte.|A glass of water, please.
Die Rechnung, bitte.|The bill, please.
Kann ich mit Karte bezahlen?|Can I pay by card?
Ich brauche eine Tasche.|I need a bag.
Haben Sie heute geöffnet?|Are you open today?
Ich suche eine Wohnung.|I'm looking for an apartment.
Wie hoch ist die Miete?|How much is the rent?
Ich möchte mich anmelden.|I'd like to register.
Hier ist mein Pass.|Here is my passport.
Ich brauche einen Termin.|I need an appointment.
Ich bin krank.|I'm sick.
Mein Kopf tut weh.|My head hurts.
Können Sie mir helfen?|Can you help me?
Wie spät ist es?|What time is it?
Es ist halb acht.|It's half past seven.
Hast du am Freitag Zeit?|Are you free on Friday?
Wollen wir uns treffen?|Shall we meet?
Ich komme etwas später.|I'll be a little late.
Leider kann ich nicht kommen.|Unfortunately I can't come.
Vielen Dank für die Einladung.|Thank you for the invitation.
Das ist meine Schwester.|This is my sister.
Ich arbeite im Büro.|I work in an office.
Ich spiele gern Fußball.|I like playing football.
Was machst du am Wochenende?|What are you doing this weekend?
""".split(separator:"\n").map { line -> Phrase in
    let parts = line.components(separatedBy:"|")
    return Phrase(de:parts[0], en:parts[1])
}
