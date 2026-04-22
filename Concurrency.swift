import SwiftUI
import Observation

//Notes: https://tinyurl.com/3dxd97yv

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
    
    
    
    
    init() {
        
    }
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
            
            Button("Increment count: \(counterVM.count)"){
                shouldIncrement = true            
            }
        }.task(id: shouldIncrement) { 
            if shouldIncrement{
                await counterVM.increment()
                shouldIncrement = false
            }
            
        }
    }
}

