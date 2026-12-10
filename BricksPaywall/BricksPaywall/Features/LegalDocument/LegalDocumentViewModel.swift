import Combine
import Foundation

final class LegalDocumentViewModel: ObservableObject {
    struct Content: Equatable {
        let updatedText: String
        let body: String
    }

    enum State: Equatable {
        case loading
        case loaded(Content)
    }

    @Published private(set) var state: State = .loading
    let title: String

    private let kind: LegalDocumentKind
    private let service: LegalDocumentProviding
    private let dateFormatter: DocumentDateFormatter

    init(kind: LegalDocumentKind, service: LegalDocumentProviding, dateFormatter: DocumentDateFormatter = DocumentDateFormatter()) {
        self.kind = kind
        self.service = service
        self.dateFormatter = dateFormatter
        self.title = kind.title
    }

    func load() async {
        guard state == .loading else { return }
        let document = await service.document(for: kind)
        state = .loaded(Content(
            updatedText: L10n.Legal.updated(dateFormatter.string(from: document.updatedAt)),
            body: document.body
        ))
    }
}
