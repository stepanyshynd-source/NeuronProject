import SwiftUI

struct AuthWarningBannerView: View {
    @EnvironmentObject var sessionManager: SessionManager
    
    var body: some View {
        if !sessionManager.isLoggedIn {
            VStack {
                Spacer()

                HStack {
                    Image(systemName: "lock.fill")
                        .foregroundColor(.white)
                    
                    Text("Увійдіть, щоб зберігати контент")
                        .font(.subheadline)
                        .foregroundColor(.white)
                        .bold()
                    
                    Spacer()
                    
                    Button("Вхід") {
                        sessionManager.showAuthRequiredAlert = true
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.white.opacity(0.3))
                    .cornerRadius(8)
                }
                .padding()
                .background(Color.orange)
                .cornerRadius(10)
                .padding(.horizontal)
                .padding(.bottom, 70)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
            .animation(.default, value: sessionManager.isLoggedIn)
        }
    }
}
