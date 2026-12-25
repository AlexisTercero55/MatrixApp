import Foundation

protocol MatrixOperationsInteracting {
    func perform(
        _ operation: MatrixOperation,
        first: Matrix,
        second: Matrix?
    ) -> Result<MatrixOperationResult, MatrixOperationError>
}

struct MatrixMultiplicationInteractor: MatrixOperationsInteracting {
    func perform(
        _ operation: MatrixOperation,
        first: Matrix,
        second: Matrix?
    ) -> Result<MatrixOperationResult, MatrixOperationError> {
        switch operation {
        case .product:
            guard let second else {
                return .failure(.incompatibleDimensions)
            }
            return multiply(first, by: second)
        case .addition:
            guard let second,
                  first.rowCount == second.rowCount,
                  first.columnCount == second.columnCount else {
                return .failure(.incompatibleDimensions)
            }
            let sum = zip(first.values, second.values).map { firstRow, secondRow in
                zip(firstRow, secondRow).map(+)
            }
            return .success(.matrix(Matrix(values: sum)))
        case .determinant:
            guard first.rowCount == 2, first.columnCount == 2 else {
                return .failure(.incompatibleDimensions)
            }
            return .success(.determinant(first[0, 0] * first[1, 1] - first[0, 1] * first[1, 0]))
        case .diagonalization:
            return diagonalize(first)
        }
    }

    private func multiply(_ lhs: Matrix, by rhs: Matrix) -> Result<MatrixOperationResult, MatrixOperationError> {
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

        return .success(.matrix(Matrix(values: product)))
    }

    private func diagonalize(_ matrix: Matrix) -> Result<MatrixOperationResult, MatrixOperationError> {
        guard matrix.rowCount == 2, matrix.columnCount == 2 else {
            return .failure(.incompatibleDimensions)
        }

        let a = matrix[0, 0]
        let b = matrix[0, 1]
        let c = matrix[1, 0]
        let d = matrix[1, 1]
        let scale = [abs(a), abs(b), abs(c), abs(d), 1].max() ?? 1
        let tolerance = 1e-10 * scale
        let discriminant = (a + d) * (a + d) - 4 * (a * d - b * c)

        guard discriminant >= -tolerance * scale else {
            return .failure(.nonRealEigenvalues)
        }

        let root = sqrt(max(0, discriminant))
        let firstEigenvalue = (a + d + root) / 2
        let secondEigenvalue = (a + d - root) / 2

        if abs(firstEigenvalue - secondEigenvalue) <= tolerance {
            guard abs(b) <= tolerance,
                  abs(c) <= tolerance,
                  abs(a - d) <= tolerance else {
                return .failure(.notDiagonalizable)
            }
            return .success(
                .diagonalization(
                    eigenvectors: Matrix(values: [[1, 0], [0, 1]]),
                    diagonal: Matrix(values: [[firstEigenvalue, 0], [0, firstEigenvalue]])
                )
            )
        }

        guard let firstVector = eigenvector(
            for: firstEigenvalue,
            a: a,
            b: b,
            c: c,
            d: d,
            tolerance: tolerance
        ), let secondVector = eigenvector(
            for: secondEigenvalue,
            a: a,
            b: b,
            c: c,
            d: d,
            tolerance: tolerance
        ) else {
            return .failure(.notDiagonalizable)
        }

        let eigenvectors = Matrix(values: [
            [firstVector.0, secondVector.0],
            [firstVector.1, secondVector.1]
        ])
        let basisDeterminant = eigenvectors[0, 0] * eigenvectors[1, 1]
            - eigenvectors[0, 1] * eigenvectors[1, 0]

        guard abs(basisDeterminant) > 1e-10 else {
            return .failure(.notDiagonalizable)
        }

        return .success(
            .diagonalization(
                eigenvectors: eigenvectors,
                diagonal: Matrix(values: [[firstEigenvalue, 0], [0, secondEigenvalue]])
            )
        )
    }

    private func eigenvector(
        for eigenvalue: Double,
        a: Double,
        b: Double,
        c: Double,
        d: Double,
        tolerance: Double
    ) -> (Double, Double)? {
        let firstRow = (a - eigenvalue, b)
        let secondRow = (c, d - eigenvalue)
        let row = firstRow.0 * firstRow.0 + firstRow.1 * firstRow.1
            >= secondRow.0 * secondRow.0 + secondRow.1 * secondRow.1
            ? firstRow
            : secondRow
        let magnitude = hypot(row.0, row.1)

        guard magnitude > tolerance else {
            return nil
        }
        return (-row.1 / magnitude, row.0 / magnitude)
    }
}
