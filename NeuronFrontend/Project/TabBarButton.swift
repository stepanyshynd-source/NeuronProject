import SwiftUI

struct TabBarButton: View {
    let type: InspirationType
    @Binding var currentSelection: InspirationType
    
    private var isSelected: Bool {
        currentSelection == type
    }
    
    var body: some View {
        Button {
            withAnimation(.easeInOut) {
                currentSelection = type
            }
        } label: {
            VStack(spacing: 6) {
                Image(systemName: type.iconName)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(isSelected ? .teal : .gray)
                Text(title(for: type))
                    .font(.caption2)
                    .foregroundColor(isSelected ? .teal : .gray)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color.teal.opacity(0.12) : Color.clear)
            )
        }
        .buttonStyle(.plain)
    }
    
    private func title(for type: InspirationType) -> String {
        switch type {
        case .quote: return "Цитати"
        case .reflect: return "Рефлексія"
        case .knowledge: return "Знання"
        case .favorites: return "Вибране"
        case .settings: return "Налашт."
        case .none: return ""
        }
    }
}
