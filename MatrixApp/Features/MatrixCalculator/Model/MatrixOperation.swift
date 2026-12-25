import Foundation

enum MatrixOperation: String, CaseIterable, Hashable, Identifiable, Sendable {
    case product
    case addition
    case determinant
    case diagonalization

    var id: String { rawValue }

    var title: LocalizedStringResource {
        switch self {
        case .product: "Matrix product"
        case .addition: "Matrix addition"
        case .determinant: "Determinant"
        case .diagonalization: "Diagonalization"
        }
    }

    var subtitle: LocalizedStringResource {
        switch self {
        case .product: "Multiply two matrices, A × B."
        case .addition: "Add matrices of the same size, A + B."
        case .determinant: "Find the determinant of a 2 × 2 matrix."
        case .diagonalization: "Diagonalize a real 2 × 2 matrix as P D P⁻¹."
        }
    }

    var actionTitle: LocalizedStringResource {
        switch self {
        case .product: "Calculate product"
        case .addition: "Add matrices"
        case .determinant: "Calculate determinant"
        case .diagonalization: "Diagonalize matrix"
        }
    }

    var tip: LocalizedStringResource {
        switch self {
        case .product: "Each result cell is the dot product of one row and one column."
        case .addition: "Add corresponding entries in the two matrices."
        case .determinant: "For a 2 × 2 matrix, det(A) = ad − bc."
        case .diagonalization: "A = P D P⁻¹ when A has a full set of real eigenvectors."
        }
    }

    var symbol: String {
        switch self {
        case .product: "multiply"
        case .addition: "plus"
        case .determinant: "function"
        case .diagonalization: "arrow.triangle.branch"
        }
    }

    var usesTwoMatrices: Bool {
        self == .product || self == .addition
    }
}

enum MatrixOperationResult: Equatable, Sendable {
    case matrix(Matrix)
    case determinant(Double)
    case diagonalization(eigenvectors: Matrix, diagonal: Matrix)
}

enum MatrixOperationError: Error {
    case incompatibleDimensions
    case nonRealEigenvalues
    case notDiagonalizable
}
