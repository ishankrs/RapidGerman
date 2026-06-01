import SwiftUI

struct Question {
    let passage: String, prompt: String, choices: [String], key: Int
    init(_ passage: String,_ prompt: String,_ choices: [String],_ key: Int) {
        self.passage = passage
        self.prompt = prompt
        self.choices = choices
        self.key = key
    }
}
let reading = [
    Question("Heute geschlossen. Ab Dienstag sind wir wieder für Sie da.","Wann öffnet der Laden wieder?",["Montag","Dienstag","Mittwoch"],1),
    Question("Hallo Mia, bitte bring Brot mit. Milch und Obst habe ich schon. Max","Was soll Mia kaufen?",["Obst","Milch","Brot"],2),
    Question("Zimmer frei! 400 Euro im Monat. Bitte nur abends anrufen.","Wann können Sie anrufen?",["Am Abend","Am Morgen","Mittags"],0)
]
let listening = [
    Question("Achtung! Der Zug nach Bonn fährt heute von Gleis fünf, nicht von Gleis zwei.","Wo fährt der Zug ab?",["Gleis zwei","Gleis fünf","Gleis drei"],1),
    Question("Hallo Paul, hier ist Lisa. Um sechs muss ich arbeiten. Treffen wir uns um acht im Café?","Wann möchte Lisa Paul treffen?",["Um acht","Um sechs","Um sieben"],0),
    Question("Heute im Angebot: Ein Kilo Äpfel für zwei Euro. Ein Kilo Bananen kostet einen Euro.","Was kostet ein Kilo Bananen?",["Drei Euro","Zwei Euro","Ein Euro"],2)
]
struct Exam: View {
    var body: some View {
        List {
            Section("Short practice sets") {
                NavigationLink("Lesen · Reading") { Quiz(audio:false) }
                NavigationLink("Hören · Listening") { Quiz(audio:true) }
                NavigationLink("Schreiben · Writing") { Writing() }
                NavigationLink("Sprechen · Speaking") {
                    ScrollView {
                        VStack(alignment:.leading,spacing:24) {
                            Text("Introduce yourself. Give your name, country and city. Then practise a question and a request.").font(.headline)
                            ForEach([2,4,5,41,38],id:\.self) { i in
                                Divider()
                                NavigationLink(deck[i].en) { ScrollView { Practice(phrase:deck[i]).padding() } }
                            }
                        }.padding()
                    }
                }
            }
            Text("Independent A1 practice. These original exercises do not predict an official Goethe exam result.").font(.footnote)
        }.navigationTitle("Goethe A1")
    }
}
struct Quiz: View {
    let audio: Bool
    var items: [Question] { audio ? listening : reading }
    @EnvironmentObject var voice: Voice
    @State var index = 0
    @State var choice: Int?
    @State var score = 0
    var body: some View {
        ScrollView {
            VStack(alignment:.leading,spacing:20) {
                if index < items.count {
                    let q = items[index]
                    Text("Question \(index+1) of \(items.count)").foregroundStyle(.secondary)
                    if audio {
                        Button { voice.play(q.passage) } label: { Label("Play audio",systemImage:"play.circle.fill") }
                        Text(voice.notice)
                    }
                    if !audio || choice != nil { Text(q.passage).padding().background(.thinMaterial,in:RoundedRectangle(cornerRadius:16)) }
                    Text(q.prompt).font(.title2.bold())
                    ForEach(q.choices.indices,id:\.self) { i in
                        Button(q.choices[i]) {
                            choice = i
                            if i == q.key { score += 1 }
                        }.buttonStyle(.bordered).disabled(choice != nil)
                    }
                    if let choice {
                        Text(choice == q.key ? "Correct!" : "Answer — "+q.choices[q.key])
                        Button("Continue") { voice.clear(); index += 1; self.choice = nil }.buttonStyle(.borderedProminent)
                    }
                } else {
                    Text("\(score) of \(items.count) correct").font(.title.bold())
                    Button("Try again") { index = 0; score = 0 }
                }
            }.padding().frame(maxWidth:.infinity,alignment:.leading)
        }.navigationTitle(audio ? "Hören" : "Lesen").onDisappear { voice.clear() }
    }
}
struct Writing: View {
    @State var draft = ""
    var body: some View {
        Form {
            Text("Write about 30 words to a friend. Invite them to dinner, suggest a time and place, and ask them to bring a drink.")
            TextEditor(text:$draft).frame(minHeight:160).autocorrectionDisabled()
            Text("\(draft.split(whereSeparator: { $0.isWhitespace }).count) words")
            DisclosureGroup("Compare with a sample") {
                Text("Liebe Lena,\nich möchte dich am Samstag zum Abendessen einladen. Wir essen um sieben Uhr bei mir zu Hause. Kannst du bitte etwas zu trinken mitbringen?\nLiebe Grüße\nAli")
            }
            Text("Check your greeting, all three details and your sign-off. Your draft is discarded when you leave.")
        }.navigationTitle("Schreiben")
    }
}
