import SwiftUI

struct MatrixCalculatorView: View {
    @Bindable var presenter: MatrixCalculatorPresenter

    var body: some View {
        ZStack {
            MatrixPalette.canvas.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    MatrixPageTitle(
                        title: presenter.operation.title,
                        subtitle: presenter.operation.subtitle
                    )

                    if presenter.operation.usesTwoMatrices {
                        HStack(alignment: .top, spacing: 12) {
                            MatrixEditorCard(
                                operand: .first,
                                title: "Matrix A",
                                tint: MatrixPalette.teal,
                                presenter: presenter
                            )
                            MatrixEditorCard(
                                operand: .second,
                                title: "Matrix B",
                                tint: MatrixPalette.blue,
                                presenter: presenter
                            )
                        }
                    } else {
                        MatrixEditorCard(
                            operand: .first,
                            title: "Matrix A",
                            tint: MatrixPalette.teal,
                            presenter: presenter
                        )
                    }

                    Button(action: presenter.performOperation) {
                        Label {
                            Text(presenter.operation.actionTitle)
                        } icon: {
                            Image(systemName: presenter.operation.symbol)
                        }
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(MatrixPalette.navy, in: RoundedRectangle(cornerRadius: 18))
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint(presenter.operation.actionTitle)

                    if let statusMessage = presenter.statusMessage {
                        MatrixStatusMessage(
                            message: statusMessage,
                            isSuccess: presenter.result != nil
                        )
                    }

                    MatrixResultPanel(
                        result: presenter.result,
                        operationTitle: presenter.operation.title
                    )
                    MatrixTipCard(tip: presenter.operation.tip)
                }
                .padding(.horizontal, 20)
                .padding(.top, 14)
                .padding(.bottom, 32)
                .frame(maxWidth: 620)
                .frame(maxWidth: .infinity)
            }
        }
        .tint(MatrixPalette.teal)
        .navigationTitle(presenter.operation.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
    }
}

private struct MatrixPageTitle: View {
    let title: LocalizedStringResource
    let subtitle: LocalizedStringResource

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.title2.weight(.bold))
                .foregroundStyle(MatrixPalette.ink)
            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(MatrixPalette.secondaryInk)
        }
        .padding(.top, 2)
    }
}

private struct MatrixEditorCard: View {
    let operand: MatrixOperand
    let title: LocalizedStringResource
    let tint: Color
    let presenter: MatrixCalculatorPresenter

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(MatrixPalette.ink)
                Spacer(minLength: 4)
                Text("2 × 2")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(MatrixPalette.secondaryInk)
            }

            VStack(spacing: 8) {
                ForEach(0..<2, id: \.self) { row in
                    HStack(spacing: 8) {
                        ForEach(0..<2, id: \.self) { column in
                            MatrixInputCell(
                                presenter: presenter,
                                operand: operand,
                                row: row,
                                column: column
                            )
                        }
                    }
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white, in: RoundedRectangle(cornerRadius: 20))
        .overlay {
            RoundedRectangle(cornerRadius: 20)
                .stroke(tint.opacity(0.22), lineWidth: 1)
        }
    }
}

private struct MatrixInputCell: View {
    let presenter: MatrixCalculatorPresenter
    let operand: MatrixOperand
    let row: Int
    let column: Int

    var body: some View {
        let textBinding = Binding(
            get: { presenter.value(for: operand, row: row, column: column) },
            set: { presenter.setValue($0, for: operand, row: row, column: column) }
        )

        TextField("0", text: textBinding)
            .font(.title3.weight(.semibold).monospacedDigit())
            .multilineTextAlignment(.center)
            .keyboardType(.decimalPad)
            .padding(.vertical, 10)
            .background(MatrixPalette.cell, in: RoundedRectangle(cornerRadius: 10))
            .accessibilityLabel(accessibilityLabel)
    }

    private var accessibilityLabel: LocalizedStringResource {
        switch operand {
        case .first:
            "Matrix A, row \(row + 1), column \(column + 1)"
        case .second:
            "Matrix B, row \(row + 1), column \(column + 1)"
        }
    }
}

private struct MatrixStatusMessage: View {
    let message: LocalizedStringResource
    let isSuccess: Bool

    var body: some View {
        Label {
            Text(message)
                .font(.subheadline)
        } icon: {
            Image(systemName: isSuccess ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
        }
        .foregroundStyle(isSuccess ? MatrixPalette.success : MatrixPalette.error)
        .padding(.horizontal, 2)
    }
}

private struct MatrixResultPanel: View {
    let result: MatrixOperationResult?
    let operationTitle: LocalizedStringResource

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("RESULT")
                        .font(.caption.weight(.bold))
                        .tracking(1.3)
                        .foregroundStyle(MatrixPalette.mint)
                    Text(operationTitle)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.white)
                }
                Spacer()
                Image(systemName: "arrow.right")
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.76))
                    .accessibilityHidden(true)
            }

            if let result {
                switch result {
                case .matrix(let matrix):
                    MatrixValueGrid(matrix: matrix)
                case .determinant(let value):
                    Text("det(A) = \(value, format: .number.precision(.fractionLength(0...8)))")
                        .font(.largeTitle.weight(.semibold).monospacedDigit())
                        .foregroundStyle(.white)
                        .padding(.vertical, 12)
                case .diagonalization(let eigenvectors, let diagonal):
                    VStack(alignment: .leading, spacing: 16) {
                        MatrixValueGrid(title: "Eigenvectors P", matrix: eigenvectors)
                        MatrixValueGrid(title: "Diagonal D", matrix: diagonal)
                        Text("A = P D P⁻¹")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.white.opacity(0.8))
                    }
                }
            } else {
                Text("Your answer will appear here.")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.72))
                    .padding(.vertical, 12)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(MatrixPalette.navy, in: RoundedRectangle(cornerRadius: 22))
    }
}

private struct MatrixValueGrid: View {
    var title: LocalizedStringResource? = nil
    let matrix: Matrix

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let title {
                Text(title)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white.opacity(0.8))
            }

            VStack(spacing: 8) {
                ForEach(0..<matrix.rowCount, id: \.self) { row in
                    HStack(spacing: 8) {
                        ForEach(0..<matrix.columnCount, id: \.self) { column in
                            Text(matrix[row, column], format: .number.precision(.fractionLength(0...6)))
                                .font(.title3.weight(.semibold).monospacedDigit())
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 10))
                        }
                    }
                }
            }
        }
    }
}

private struct MatrixTipCard: View {
    let tip: LocalizedStringResource

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "lightbulb")
                .font(.headline)
                .foregroundStyle(MatrixPalette.teal)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text("QUICK NOTE")
                    .font(.caption.weight(.bold))
                    .tracking(1.1)
                    .foregroundStyle(MatrixPalette.ink)
                Text(tip)
                    .font(.footnote)
                    .foregroundStyle(MatrixPalette.secondaryInk)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(MatrixPalette.mint.opacity(0.38), in: RoundedRectangle(cornerRadius: 18))
    }
}

private enum MatrixPalette {
    static let canvas = Color(red: 0.96, green: 0.97, blue: 0.98)
    static let navy = Color(red: 0.08, green: 0.14, blue: 0.24)
    static let blue = Color(red: 0.12, green: 0.27, blue: 0.40)
    static let teal = Color(red: 0.08, green: 0.56, blue: 0.51)
    static let mint = Color(red: 0.67, green: 0.94, blue: 0.83)
    static let cell = Color(red: 0.94, green: 0.96, blue: 0.97)
    static let ink = Color(red: 0.10, green: 0.15, blue: 0.22)
    static let secondaryInk = Color(red: 0.40, green: 0.46, blue: 0.53)
    static let success = Color(red: 0.08, green: 0.48, blue: 0.32)
    static let error = Color(red: 0.73, green: 0.22, blue: 0.20)
}
