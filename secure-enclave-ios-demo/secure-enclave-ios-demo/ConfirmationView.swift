import ConfirmationKit
import SwiftUI

struct ConfirmationView: View {
    @State private var viewModel: ConfirmationViewModel

    init(viewModel: ConfirmationViewModel = ConfirmationViewModel()) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                actionCard
                status
            }
            .padding()
        }
        .safeAreaInset(edge: .bottom) {
            controls
                .padding()
        }
        .background(Color(.systemGroupedBackground))
    }

    private var actionCard: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(viewModel.action.title)
                .font(.title2.bold())
            Text(viewModel.action.details)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.background, in: .rect(cornerRadius: 16))
    }

    @ViewBuilder
    private var status: some View {
        if let failure = viewModel.failure {
            Label(failure.message, systemImage: "exclamationmark.triangle.fill")
                .foregroundStyle(.red)
        } else {
            switch viewModel.phase {
            case .notRegistered:
                Label("Device not registered", systemImage: "iphone.slash")
                    .foregroundStyle(.secondary)
            case .registering:
                ProgressView("Registering…")
            case .ready:
                Label("Device registered", systemImage: "iphone")
            case .confirming:
                ProgressView("Confirming…")
            case .confirmed:
                Label("Verified by server", systemImage: "checkmark.seal.fill")
                    .foregroundStyle(.green)
            }
        }
    }

    private var controls: some View {
        VStack(spacing: 16) {
            #if targetEnvironment(simulator)
            Text("Software key, no Face ID")
                .font(.footnote)
                .foregroundStyle(.secondary)
            #endif

            mainButton
                .buttonStyle(.borderedProminent)
                .controlSize(.large)

            if viewModel.phase == .ready || viewModel.phase == .confirmed {
                Button("Reset and register again", role: .destructive) {
                    viewModel.reset()
                }
            }
        }
    }

    @ViewBuilder
    private var mainButton: some View {
        switch viewModel.phase {
        case .notRegistered, .registering:
            Button {
                Task { await viewModel.register() }
            } label: {
                Text("Register this device")
                    .frame(maxWidth: .infinity)
            }
            .disabled(viewModel.phase == .registering)
        case .ready, .confirming, .confirmed:
            Button {
                Task { await viewModel.confirm() }
            } label: {
                Label("Confirm with Face ID", systemImage: "faceid")
                    .frame(maxWidth: .infinity)
            }
            .disabled(viewModel.phase == .confirming)
        }
    }
}

#Preview("Not registered") {
    ConfirmationView()
}

#Preview("Registering") {
    ConfirmationView(viewModel: ConfirmationViewModel(phase: .registering))
}

#Preview("Ready") {
    ConfirmationView(viewModel: ConfirmationViewModel(phase: .ready))
}

#Preview("Confirming") {
    ConfirmationView(viewModel: ConfirmationViewModel(phase: .confirming))
}

#Preview("Confirmed") {
    ConfirmationView(viewModel: ConfirmationViewModel(phase: .confirmed))
}

#Preview("Cancelled") {
    ConfirmationView(viewModel: ConfirmationViewModel(phase: .ready, failure: .cancelled))
}

#Preview("Locked out") {
    ConfirmationView(viewModel: ConfirmationViewModel(phase: .ready, failure: .lockedOut))
}

#Preview("Face ID not set up") {
    ConfirmationView(viewModel: ConfirmationViewModel(phase: .ready, failure: .faceIDNotSetUp))
}

#Preview("Rejected by server") {
    ConfirmationView(viewModel: ConfirmationViewModel(phase: .ready, failure: .rejectedByServer))
}

#Preview("Unknown failure") {
    ConfirmationView(viewModel: ConfirmationViewModel(phase: .ready, failure: .unknown))
}
