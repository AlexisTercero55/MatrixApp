import Foundation

@MainActor
enum MatrixCalculatorRouter {
    static func makePresenter(for operation: MatrixOperation) -> MatrixCalculatorPresenter {
        let interactor = MatrixMultiplicationInteractor()
        return MatrixCalculatorPresenter(operation: operation, interactor: interactor)
    }
}
