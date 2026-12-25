import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            MatrixDashboardView()
                .navigationDestination(for: MatrixOperation.self) { operation in
                    MatrixCalculatorDestination(operation: operation)
                }
        }
    }
}

private struct MatrixCalculatorDestination: View {
    @State private var presenter: MatrixCalculatorPresenter

    @MainActor
    init(operation: MatrixOperation) {
        _presenter = State(initialValue: MatrixCalculatorRouter.makePresenter(for: operation))
    }

    var body: some View {
        MatrixCalculatorView(presenter: presenter)
    }
}

private struct MatrixDashboardView: View {
    private let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14)
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                MatrixDashboardHero()

                VStack(alignment: .leading, spacing: 6) {
                    Text("Choose an operation")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(MatrixDashboardPalette.ink)
                    Text("Scientific matrix tools, ready when you are.")
                        .font(.subheadline)
                        .foregroundStyle(MatrixDashboardPalette.secondaryInk)
                }

                LazyVGrid(columns: columns, spacing: 14) {
                    ForEach(MatrixOperation.allCases) { operation in
                        NavigationLink(value: operation) {
                            MatrixOperationCard(operation: operation)
                        }
                        .buttonStyle(.plain)
                    }
                }

                Text("All calculations run on your device.")
                    .font(.footnote)
                    .foregroundStyle(MatrixDashboardPalette.secondaryInk)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 4)
            }
            .padding(.horizontal, 20)
            .padding(.top, 14)
            .padding(.bottom, 32)
            .frame(maxWidth: 620)
            .frame(maxWidth: .infinity)
        }
        .background(MatrixDashboardPalette.canvas.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }
}

private struct MatrixDashboardHero: View {
    var body: some View {
        HStack(alignment: .center, spacing: 16) {
            VStack(alignment: .leading, spacing: 10) {
                Text("MATRIX LAB")
                    .font(.caption.weight(.bold))
                    .tracking(1.5)
                    .foregroundStyle(MatrixDashboardPalette.mint)
                Text("Matrix tools\nfor big ideas.")
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(.white)
                    .fixedSize(horizontal: false, vertical: true)
                Text("Explore, calculate, and understand.")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.78))
            }

            Spacer(minLength: 0)

            Image(systemName: "square.grid.3x3.fill")
                .font(.system(size: 46, weight: .light))
                .foregroundStyle(MatrixDashboardPalette.mint)
                .accessibilityHidden(true)
        }
        .padding(22)
        .background(
            LinearGradient(
                colors: [MatrixDashboardPalette.navy, MatrixDashboardPalette.blue],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 26)
        )
    }
}

private struct MatrixOperationCard: View {
    let operation: MatrixOperation

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Image(systemName: operation.symbol)
                .font(.title3.weight(.semibold))
                .foregroundStyle(MatrixDashboardPalette.teal)
                .frame(width: 46, height: 46)
                .background(MatrixDashboardPalette.mint.opacity(0.48), in: RoundedRectangle(cornerRadius: 14))
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 5) {
                Text(operation.title)
                    .font(.headline)
                    .foregroundStyle(MatrixDashboardPalette.ink)
                    .multilineTextAlignment(.leading)
                Text(operation.subtitle)
                    .font(.caption)
                    .foregroundStyle(MatrixDashboardPalette.secondaryInk)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }

            HStack {
                Spacer()
                Image(systemName: "arrow.up.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(MatrixDashboardPalette.teal)
                    .accessibilityHidden(true)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, minHeight: 168, alignment: .leading)
        .background(.white, in: RoundedRectangle(cornerRadius: 20))
        .overlay {
            RoundedRectangle(cornerRadius: 20)
                .stroke(MatrixDashboardPalette.teal.opacity(0.12), lineWidth: 1)
        }
        .contentShape(RoundedRectangle(cornerRadius: 20))
        .accessibilityElement(children: .combine)
    }
}

private enum MatrixDashboardPalette {
    static let canvas = Color(red: 0.96, green: 0.97, blue: 0.98)
    static let navy = Color(red: 0.08, green: 0.14, blue: 0.24)
    static let blue = Color(red: 0.12, green: 0.27, blue: 0.40)
    static let teal = Color(red: 0.08, green: 0.56, blue: 0.51)
    static let mint = Color(red: 0.67, green: 0.94, blue: 0.83)
    static let ink = Color(red: 0.10, green: 0.15, blue: 0.22)
    static let secondaryInk = Color(red: 0.40, green: 0.46, blue: 0.53)
}

#Preview {
    ContentView()
}
