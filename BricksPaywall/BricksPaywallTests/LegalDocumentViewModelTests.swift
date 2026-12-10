import Foundation
import Testing
@testable import BricksPaywall

@MainActor
@Suite struct LegalDocumentViewModelTests {
    private func makeSUT(_ kind: LegalDocumentKind) -> LegalDocumentViewModel {
        LegalDocumentViewModel(
            kind: kind,
            service: StubLegalDocumentService(latency: .zero),
            dateFormatter: DocumentDateFormatter(locale: Locale(identifier: "en_US"))
        )
    }

    @Test func startsLoadingWithTitle() {
        let sut = makeSUT(.termsOfUse)
        #expect(sut.state == .loading)
        #expect(sut.title == "Terms of Use")
    }

    @Test func loadPublishesUpdatedDateAndBody() async {
        let sut = makeSUT(.termsOfUse)
        await sut.load()
        #expect(sut.state == .loaded(.init(updatedText: "Updated Dec 4, 2026", body: L10n.Legal.termsOfUseBody)))
        #expect(!L10n.Legal.termsOfUseBody.isEmpty)
    }

    @Test func everyKindHasBodyAndDistinctTitle() async {
        for kind in LegalDocumentKind.allCases {
            let sut = makeSUT(kind)
            await sut.load()
            guard case .loaded(let content) = sut.state else {
                Issue.record("not loaded: \(kind)")
                continue
            }
            #expect(!content.body.isEmpty)
        }
        let titles = Set(LegalDocumentKind.allCases.map(\.title))
        #expect(titles.count == LegalDocumentKind.allCases.count)
    }
}
