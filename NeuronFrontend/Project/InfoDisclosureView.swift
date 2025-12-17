import SwiftUI 

struct InfoDisclosureView: View {
    let title: String
    let description: String
    let iconName: String
    
    @State private var isExpanded: Bool = false
    
    var body: some View {
        DisclosureGroup(isExpanded: $isExpanded) {
            Text(description)
                .font(.callout)
                .foregroundColor(.gray)
                .padding(.vertical, 5)
        } label: {
            HStack {
                Image(systemName: iconName)
                    .foregroundColor(.teal)
                Text(title)
                    .foregroundColor(.black)
            }
        }
    }
}
