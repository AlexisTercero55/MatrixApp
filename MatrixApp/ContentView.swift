import SwiftUI

struct ContentView: View {
    @State private var presenter: MatrixCalculatorPresenter

    @MainActor
    init() {
        _presenter = State(initialValue: MatrixCalculatorRouter.makePresenter())
    }

    var body: some View {
        MatrixCalculatorView(presenter: presenter)
    }
}

#Preview {
    ContentView()
}
