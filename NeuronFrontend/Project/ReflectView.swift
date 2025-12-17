import SwiftUI

struct ReflectView: View {
    @EnvironmentObject var viewModel: ReflectViewModel
    @EnvironmentObject var favoritesManager: FavoritesManager
    @EnvironmentObject var sessionManager: SessionManager
    
    @State private var underlineWidth: CGFloat = 0
    
    let titleText = "Запитай Себе"
    
    var body: some View {
        ZStack {
            LinearGradient(gradient: Gradient(colors: [
                Color.white.opacity(0.9),
                Color.teal.opacity(0.05)
            ]), startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
            
            VStack {
                Text(titleText)
                    .font(.title)
                    .foregroundColor(.teal)
                    .padding(.bottom, 30)
                
                VStack {
                    Text(viewModel.currentPrompt)
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(Color(UIColor.label))
                        .multilineTextAlignment(.center)
                        .padding(30)
                }
                .frame(maxWidth: .infinity, minHeight: 150)
                .background(Color.white)
                .cornerRadius(20)
                .shadow(color: Color.teal.opacity(0.3), radius: 10, x: 0, y: 5)
                .padding(.horizontal, 20)
                
                Spacer().frame(height: 50)
                
                let currentContent = viewModel.currentPrompt
                let isFav = favoritesManager.isFavorite(content: currentContent)
                
                Button(action: {
                    let itemToSave = FavoriteItem(
                        id: UUID(),
                        type: .reflect,
                        content: currentContent,
                        originalAuthor: nil
                    )
                    
                    favoritesManager.toggleFavorite(item: itemToSave, sessionManager: sessionManager)
                    
                }) {
                    HStack {
                        Image(systemName: isFav ? "heart.fill" : "heart")
                        Text(isFav ? "Збережено" : "У вибране")
                    }
                    .font(.headline)
                    .foregroundColor(isFav ? .white : .teal)
                    .frame(width: 250, height: 45)
                    .background(isFav ? Color.teal : Color.white)
                    .cornerRadius(12)
                    .shadow(color: Color.teal.opacity(0.2), radius: 5, x: 0, y: 3)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.teal, lineWidth: isFav ? 0 : 2)
                    )
                }
                .padding(.bottom, 15)
                
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.5)) {
                        viewModel.fetchNextPrompt()
                    }
                }) {
                    Text("Нове Запитання")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(width: 250, height: 45)
                        .background(Color.gray.opacity(0.8))
                        .cornerRadius(12)
                        .shadow(radius: 3)
                }
                .padding(.bottom, 50)
            }
            
            AuthWarningBannerView()
        }
        .onAppear {
        }
        .onChange(of: viewModel.currentPrompt) { _, _ in
        }
        .alert("Потрібна Авторизація", isPresented: $sessionManager.showAuthRequiredAlert) {
            Button("Увійти", action: {
            })
            Button("Скасувати", role: .cancel) { }
        } message: {
            Text("Для збереження контенту в 'Вибране' необхідно увійти або створити обліковий запис.")
        }
    }
}
