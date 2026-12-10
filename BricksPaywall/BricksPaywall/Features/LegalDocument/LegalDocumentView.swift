import SwiftUI

struct LegalDocumentView: View {
    private enum Layout {
        // Standard grouped-screen inset and paragraph gap.
        static let padding: CGFloat = 16
        static let spacing: CGFloat = 16
    }

    @StateObject private var viewModel: LegalDocumentViewModel

    init(viewModel: @autoclosure @escaping () -> LegalDocumentViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel())
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Layout.spacing) {
                // The title is content, not a navigation-bar large title: the paywall hides the bar, so a
                // bar title animates on its own during push / pop and can vanish after a cancelled back swipe.
                Text(viewModel.title)
                    .font(Typography.documentTitle)
                    .foregroundStyle(.textHeading)
                    .accessibilityAddTraits(.isHeader)
                switch viewModel.state {
                case .loading:
                    ProgressView().frame(maxWidth: .infinity)
                case .loaded(let content):
                    Text(content.updatedText)
                        .font(Typography.footnote)
                        .foregroundStyle(.textSecondary)
                    Text(content.body)
                        .font(Typography.body)
                        .foregroundStyle(.textPrimary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(Layout.padding)
        }
        .background(Color.backgroundPrimary.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .task { await viewModel.load() }
    }
}

#Preview {
    NavigationStack {
        LegalDocumentView(viewModel: LegalDocumentViewModel(
            kind: .termsOfUse,
            service: StubLegalDocumentService()
        ))
    }
}
