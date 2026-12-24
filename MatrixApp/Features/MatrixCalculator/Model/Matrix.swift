import Foundation

struct Matrix: Equatable, Sendable {
    let values: [[Double]]

    var rowCount: Int {
        values.count
    }

    var columnCount: Int {
        values.first?.count ?? 0
    }

    subscript(row: Int, column: Int) -> Double {
        values[row][column]
    }
}

enum MatrixOperand: Sendable {
    case first
    case second
}
