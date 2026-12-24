import Foundation

@MainActor
enum MatrixCalculatorRouter {
    static func makePresenter() -> MatrixCalculatorPresenter {
        let interactor = MatrixMultiplicationInteractor()
        return MatrixCalculatorPresenter(interactor: interactor)
    }
}
