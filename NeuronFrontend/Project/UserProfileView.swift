import SwiftUI

struct UserProfileView: View {
    @EnvironmentObject var sessionManager: SessionManager
    
    let user: UserSession
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            
            HStack {
                Image(systemName: "person.circle.fill")
                    .resizable()
                    .frame(width: 40, height: 40)
                    .foregroundColor(.teal)
                
                Text(user.username)
                    .font(.headline)
            }
            
            Button("Вийти з Акаунту") {
                sessionManager.logout()
            }
            .foregroundColor(.red)
            .buttonStyle(.plain)
        }
        .padding(.vertical, 5)
    }
}
