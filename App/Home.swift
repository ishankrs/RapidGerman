import SwiftUI

final class ProgressStore: ObservableObject {
    @Published var cards: [String:Review] = [:]
    @Published var warning = ""
    private var file: URL?
    init() {
        do {
            var folder = URL.applicationSupportDirectory.appending(path:"Study")
            try FileManager.default.createDirectory(at:folder, withIntermediateDirectories:true)
            var flags = URLResourceValues()
            flags.isExcludedFromBackup = true
            try folder.setResourceValues(flags)
            let url = folder.appending(path:"reviews.json")
            if FileManager.default.fileExists(atPath:url.path) {
                cards = try JSONDecoder().decode([String:Review].self, from:Data(contentsOf:url))
            }
            file = url
        } catch { warning = "Local progress unavailable. Changes will last this session only." }
    }
    func rate(_ p: Phrase, _ grade: Int) {
        cards[p.id, default:Review()].grade(grade)
        guard let file else { return }
        do {
            try JSONEncoder().encode(cards).write(to:file, options:[.atomic,.completeFileProtection])
            warning = ""
        } catch { warning = "Unable to save progress." }
    }
    var queue: [Phrase] {
        let now = Date()
        return deck.filter { (cards[$0.id]?.due ?? .distantPast) <= now }
            .sorted { (cards[$0.id]?.due ?? .distantFuture) < (cards[$1.id]?.due ?? .distantFuture) }
    }
}

@main struct RapidGerman: App {
    @StateObject var study = ProgressStore()
    @StateObject var voice = Voice()
    @Environment(\.scenePhase) var phase
    var body: some Scene {
        WindowGroup {
            TabView {
                NavigationStack { Today() }.tabItem { Label("Review",systemImage:"rectangle.stack") }
                NavigationStack { Library() }.tabItem { Label("Speak",systemImage:"waveform") }
                NavigationStack { Exam() }.tabItem { Label("Goethe A1",systemImage:"book") }
            }
            .environmentObject(study).environmentObject(voice)
            .tint(Color(red:0.05,green:0.51,blue:0.45))
            .onChange(of:phase) { _,value in
                if value == .background { voice.clear() }
                if value == .active { study.objectWillChange.send() }
            }
        }
    }
}

struct Today: View {
    @EnvironmentObject var study: ProgressStore
    @EnvironmentObject var voice: Voice
    @State var flipped = false
    var body: some View {
        ScrollView {
            VStack(alignment:.leading,spacing:22) {
                let queue = study.queue
                Text("A1    /    EVERYDAY GERMAN").font(.caption.bold()).tracking(1.5)
                ProgressView(value:Double(deck.count-queue.count),total:Double(deck.count))
                Text("\(queue.count) ready  ·  \(study.cards.count) of \(deck.count) started")
                    .foregroundStyle(.secondary)
                if let p = queue.first {
                    VStack(spacing:22) {
                        Text("HOW DO YOU SAY…").font(.caption.bold()).foregroundStyle(.mint)
                        Text(p.en).font(.system(.title,design:.rounded,weight:.bold))
                        if flipped {
                            Divider().overlay(.white.opacity(0.4))
                            Text(p.de).font(.title2)
                            Button { voice.play(p.de) } label: { Label("Listen",systemImage:"speaker.wave.2.fill") }.tint(.mint)
                        } else {
                            Button("Show German") { flipped = true }.buttonStyle(.borderedProminent)
                        }
                    }.multilineTextAlignment(.center).padding(28).frame(maxWidth:.infinity,minHeight:270)
                        .foregroundStyle(.white).background(Color(red:0.06,green:0.16,blue:0.23),in:RoundedRectangle(cornerRadius:26))
                    Text(voice.notice)
                    if flipped {
                        Text("How well did you remember?").font(.headline)
                        LazyVGrid(columns:[GridItem(.flexible()),GridItem(.flexible())]) {
                            ForEach([1,3,4,5],id:\.self) { q in
                                Button {
                                    voice.clear()
                                    flipped = false
                                    study.rate(p,q)
                                } label: {
                                    Text([1:"Forgot",3:"Hard",4:"Good",5:"Easy"][q]!)
                                        .frame(maxWidth:.infinity).padding(.vertical,6)
                                }.buttonStyle(.bordered)
                            }
                        }
                    }
                } else if let next = study.cards.values.map(\.due).min() {
                    Label("All caught up!",systemImage:"checkmark.seal.fill").font(.title2)
                    Text("Next review \(next.formatted())")
                }
                Text(study.warning).foregroundStyle(.orange)
                Label("On this device only",systemImage:"lock.fill").font(.footnote)
            }.padding(22)
        }.navigationTitle("RapidGerman").onDisappear { voice.clear() }
    }
}
struct Library: View {
    @State var search = ""
    var body: some View {
        List(deck.filter { search.isEmpty || ($0.de+" "+$0.en).localizedCaseInsensitiveContains(search) }) { p in
            NavigationLink { ScrollView { Practice(phrase:p).padding() } } label: {
                VStack(alignment:.leading,spacing:5) {
                    Text(p.de).font(.headline)
                    Text(p.en).foregroundStyle(.secondary)
                }.padding(.vertical,5)
            }
        }.searchable(text:$search).navigationTitle("Speak")
    }
}
struct Practice: View {
    let phrase: Phrase
    @EnvironmentObject var voice: Voice
    var body: some View {
        VStack(alignment:.leading,spacing:18) {
            Text(phrase.en).foregroundStyle(.secondary)
            Text(phrase.de).font(.title.bold())
            Button { voice.play(phrase.de) } label: { Label("Listen",systemImage:"speaker.wave.2") }.disabled(voice.busy)
            Button { if voice.busy { voice.finish() } else { voice.record() } } label: {
                Label(voice.busy ? "Finish" : "Speak",systemImage:voice.busy ? "stop.fill" : "mic.fill")
            }.buttonStyle(.borderedProminent)
            Text(voice.notice)
            if !voice.heard.isEmpty {
                Text("Heard “\(voice.heard)”")
                if !voice.busy {
                    Text("\(similarity(phrase.de,voice.heard))% text match").font(.title2.bold())
                    Text("This compares recognized words. It cannot judge your accent or individual sounds.").font(.footnote)
                }
            }
        }.onDisappear { voice.clear() }
    }
}
