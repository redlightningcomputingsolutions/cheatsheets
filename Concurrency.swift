import SwiftUI
import Observation

//Notes: https://tinyurl.com/3dxd97yv. <- There's no gosh darn version of this site yet but this site is really really good
//Notes: https://www.emergetools.com/blog/posts/swift-async-await-the-full-toolkit
//While I understand Task is an antipattern because we are trying to let Apple handle any heavy lifting I still feel like the AsyncButton feels ick 

actor Counter {
    private var value = 0
    
    func increment() {
        value += 1
    }
    
    func get() -> Int {
        value
    }
    
    nonisolated var debugTag: String {
        "Counter"
    }
}

@Observable
@MainActor
class CounterViewModel {
    @ObservationIgnored private let counter: Counter = .init()
    var count:Int = 0
    @Sendable
    func increment() async {
        await counter.increment()
        let newValue = await counter.get()
        await MainActor.run { 
            self.count = newValue
        }
    }

    init() {}
}

struct ContentView: View {
    @State var counterVM: CounterViewModel = .init()
    @State var shouldIncrement: Bool = false
    var body: some View {
        VStack {
            Image(systemName: "globe")
                .imageScale(.large)
                .foregroundColor(.accentColor)
            Text("Hello, world!")
            //I hate this lets see if we can wrap it in an AsyncButton
            Button("Increment count: \(counterVM.count)"){
                shouldIncrement = true            
            }.task(id: shouldIncrement) { 
                if shouldIncrement{
                    await counterVM.increment()
                    shouldIncrement = false
                }
            }
            //The button above turns into the following:
            AsyncButton("Increment count: \(counterVM.count)") { 
                await counterVM.increment()
            }
        }
    }
}
public typealias AsyncTapHandler = () async -> Void
public struct AsyncButton<Label:View>: View {
    private var label: Label? = nil
    private var title: LocalizedStringKey? = nil
    private var tapHandler: AsyncTapHandler
    @State private var shouldAct: Bool = false
    public init(@ViewBuilder label: () -> Label, tapHandler: @escaping AsyncTapHandler) {
        self.label = label()
        self.tapHandler = tapHandler
    }
   
    func action() {
        shouldAct = true
    }
    public var body: some View {
        Group{
            if let title {
                Button(title, action: action)
            }
            if let label {
                Button(action: action){
                    label
                }
            }
        }.task(id: shouldAct){
            guard shouldAct else { return }
            await tapHandler()
        }
        
    }
}

extension AsyncButton where Label == EmptyView{
    public init(_ title: LocalizedStringKey, tapHandler:@escaping AsyncTapHandler){
        self.title = title
        self.tapHandler = tapHandler
    }
}
