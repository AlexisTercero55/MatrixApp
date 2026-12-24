import Foundation

protocol MatrixMultiplicationInteracting {
    func multiply(_ lhs: Matrix, by rhs: Matrix) -> Result<Matrix, MatrixMultiplicationError>
}

enum MatrixMultiplicationError: Error {
    case incompatibleDimensions
}

struct MatrixMultiplicationInteractor: MatrixMultiplicationInteracting {
    func multiply(_ lhs: Matrix, by rhs: Matrix) -> Result<Matrix, MatrixMultiplicationError> {
        guard lhs.columnCount == rhs.rowCount else {
            return .failure(.incompatibleDimensions)
        }

        var product = Array(
            repeating: Array(repeating: 0.0, count: rhs.columnCount),
            count: lhs.rowCount
        )

        for row in 0..<lhs.rowCount {
            for column in 0..<rhs.columnCount {
                for innerIndex in 0..<lhs.columnCount {
                    product[row][column] += lhs[row, innerIndex] * rhs[innerIndex, column]
                }
            }
        }

        return .success(Matrix(values: product))
    }
}
