import Observation
import SwiftUI

@Observable
@MainActor
final class MatrixCalculatorPresenter {
    private(set) var firstInput = [["1", "2"], ["3", "4"]]
    private(set) var secondInput = [["5", "6"], ["7", "8"]]
    private(set) var result: Matrix?
    private(set) var statusMessage: LocalizedStringResource?

    private let interactor: any MatrixMultiplicationInteracting

    init(interactor: any MatrixMultiplicationInteracting) {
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

    func multiplyMatrices() {
        guard let firstMatrix = parse(firstInput), let secondMatrix = parse(secondInput) else {
            result = nil
            statusMessage = "Enter a valid number in every cell."
            return
        }

        switch interactor.multiply(firstMatrix, by: secondMatrix) {
        case .success(let product):
            result = product
            statusMessage = "Product calculated successfully."
        case .failure(.incompatibleDimensions):
            result = nil
            statusMessage = "The number of columns in Matrix A must match the rows in Matrix B."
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
                guard let number = Double(value), number.isFinite else { return nil }
                parsedRow.append(number)
            }
            parsedRows.append(parsedRow)
        }

        return Matrix(values: parsedRows)
    }
}
