import SwiftUI

struct QuoteContentView: View {
    @ObservedObject var viewModel: QuoteViewModel
    @EnvironmentObject var favoritesManager: FavoritesManager
    @EnvironmentObject var sessionManager: SessionManager
    
    @State private var offset: CGSize = .zero
    
    var body: some View {
        ZStack {
            VStack {
                Text("Цитата для Натхнення")
                    .font(.title)
                    .foregroundColor(.teal)
                    .padding(.bottom, 30)
                
                VStack {
                    Text(viewModel.currentQuote.content)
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
                .offset(x: offset.width, y: 0)
                .gesture(
                    DragGesture()
                        .onChanged { gesture in
                            offset = gesture.translation
                        }
                        .onEnded { gesture in
                            if abs(gesture.translation.width) > 100 {
                                handleNextQuote(translation: gesture.translation.width)
                            } else {
                                withAnimation(.spring()) { offset = .zero }
                            }
                        }
                )
                
                Spacer().frame(height: 50)
                
                let currentContent = viewModel.currentQuote.content
                let isFav = favoritesManager.isFavorite(content: currentContent)
                
                Button(action: {
                    let itemToSave = FavoriteItem(
                        id: UUID(),
                        type: .quote,
                        content: currentContent,
                        originalAuthor: viewModel.currentQuote.author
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
            }
            AuthWarningBannerView()
        }
        .alert("Потрібна Авторизація", isPresented: $sessionManager.showAuthRequiredAlert) {
            Button("Увійти", action: {
                print("Перенаправлення в Налаштування потрібне!")
            })
            Button("Скасувати", role: .cancel) { }
        } message: {
            Text("Для збереження контенту в 'Вибране' необхідно увійти або створити обліковий запис.")
        }
    }
    
    private func handleNextQuote(translation: CGFloat) {
        let direction: CGFloat = translation > 0 ? 1 : -1
        
        withAnimation(.easeIn(duration: 0.15)) {
            offset.width = direction * 600
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) {
            viewModel.fetchNextQuote()
            offset.width = -direction * 600
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                offset = .zero
            }
        }
    }
}
