import Foundation

enum InspirationType: String, CaseIterable, Hashable, Codable {
    case none
    case settings
    case quote
    case reflect
    case knowledge
    case favorites
    
    var iconName: String {
        switch self {
        case .reflect:
            return "brain.head.profile"
        case .quote:
            return "quote.bubble"
        case .none:
            return "square.dashed"
        case .settings:
            return "gear"
        case .knowledge:
            return "lightbulb"
        case .favorites:
            return "heart"
        }
    }
}
