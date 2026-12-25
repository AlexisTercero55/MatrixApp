import Observation
import SwiftUI

@Observable
@MainActor
final class MatrixCalculatorPresenter {
    let operation: MatrixOperation
    private(set) var firstInput = [["1", "2"], ["3", "4"]]
    private(set) var secondInput = [["5", "6"], ["7", "8"]]
    private(set) var result: MatrixOperationResult?
    private(set) var statusMessage: LocalizedStringResource?

    private let interactor: any MatrixOperationsInteracting

    init(operation: MatrixOperation, interactor: any MatrixOperationsInteracting) {
        self.operation = operation
        self.interactor = interactor
    }

    func value(for operand: MatrixOperand, row: Int, column: Int) -> String {
        input(for: operand)[row][column]
    }

    func setValue(_ value: String, for operand: MatrixOperand, row: Int, column: Int) {
        switch operand {
        case .first:
            guard firstInput.indices.contains(row), firstInput[row].indices.contains(column) else { return }
            firstInput[row][column] = value
        case .second:
            guard secondInput.indices.contains(row), secondInput[row].indices.contains(column) else { return }
            secondInput[row][column] = value
        }

        result = nil
        statusMessage = nil
    }

    func performOperation() {
        guard let firstMatrix = parse(firstInput),
              !operation.usesTwoMatrices || parse(secondInput) != nil else {
            result = nil
            statusMessage = "Enter a valid number in every cell."
            return
        }

        let secondMatrix = operation.usesTwoMatrices ? parse(secondInput) : nil
        switch interactor.perform(operation, first: firstMatrix, second: secondMatrix) {
        case .success(let operationResult):
            result = operationResult
            statusMessage = "Calculation completed successfully."
        case .failure(.incompatibleDimensions):
            result = nil
            statusMessage = operation == .product
                ? "The number of columns in Matrix A must match the rows in Matrix B."
                : "The matrices must have matching 2 × 2 dimensions."
        case .failure(.nonRealEigenvalues):
            result = nil
            statusMessage = "This matrix has complex eigenvalues and cannot be diagonalized over the real numbers."
        case .failure(.notDiagonalizable):
            result = nil
            statusMessage = "This matrix does not have enough independent eigenvectors to be diagonalized."
        }
    }

    private func input(for operand: MatrixOperand) -> [[String]] {
        switch operand {
        case .first: firstInput
        case .second: secondInput
        }
    }

    private func parse(_ input: [[String]]) -> Matrix? {
        var parsedRows: [[Double]] = []

        for row in input {
            var parsedRow: [Double] = []
            for value in row {
                guard let number = try? Double(value, format: .number, lenient: true),
                      number.isFinite else { return nil }
                parsedRow.append(number)
            }
            parsedRows.append(parsedRow)
        }

        return Matrix(values: parsedRows)
    }
}
