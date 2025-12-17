import Foundation
import Combine

class AppState: ObservableObject {
    @Published var pendingQuoteShortcut: Bool = false
}
