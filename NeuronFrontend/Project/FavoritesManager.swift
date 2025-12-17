import SwiftUI
import Combine

class FavoritesManager: ObservableObject {
    @Published var favorites: [FavoriteItem] = []
    
    private let favoritesService = FavoritesService()
    private var sessionManager: SessionManager?
    private var cancellables = Set<AnyCancellable>()
    
    init(sessionManager: SessionManager? = nil) {
        self.sessionManager = sessionManager
        
        sessionManager?.$currentUser
            .sink { [weak self] newUserSession in
                self?.loadFavorites(session: newUserSession)
            }
            .store(in: &cancellables)
        
        loadFavorites(session: sessionManager?.currentUser)
    }
    
    private func loadFavorites(session: UserSession?) {
        guard let session = session else {
            DispatchQueue.main.async {
                self.favorites = []
            }
            return
        }

        Task { @MainActor in
            do {
                let items = try await favoritesService.fetchFavorites(session: session)
                self.favorites = items
                print("Вибране завантажено з сервера для \(session.username).")
            } catch {
                print("Помилка завантаження Вибраного з сервера: \(error.localizedDescription)")
            }
        }
    }
    
   
    
    func add(item: FavoriteItem) {
        if !favorites.contains(where: { $0.content == item.content && $0.type == item.type }) {
            favorites.append(item)
        }
        syncToggle(item: item, shouldBeFavorite: true)
    }
    
    func remove(item: FavoriteItem) {
        favorites.removeAll { $0.content == item.content && $0.type == item.type }
        syncToggle(item: item, shouldBeFavorite: false)
    }
    
    func toggleFavorite(item: FavoriteItem, sessionManager: SessionManager) {
        guard sessionManager.isLoggedIn else {
            DispatchQueue.main.async {
                sessionManager.showAuthRequiredAlert = true
            }
            print("Дія заблокована: користувач не авторизований.")
            return
        }
        let isCurrentlyFavorite = favorites.contains { $0.content == item.content && $0.type == item.type }
        
        if isCurrentlyFavorite {
            remove(item: item)
        } else {
            add(item: item)
        }
    }
    
    func isFavorite(content: String) -> Bool {
        return favorites.contains { $0.content == content }
    }
    
    func clearFavorites() {
        DispatchQueue.main.async {
            self.favorites = []
        }
    }
    
    private func syncToggle(item: FavoriteItem, shouldBeFavorite: Bool) {
        guard let session = sessionManager?.currentUser else {
            print("Інфо: Офлайн/без сесії — зміни збережені локально.")
            return
        }
        
        Task { @MainActor in
            do {
                let updatedItems = try await favoritesService.toggleFavorite(
                    session: session,
                    item: item,
                    isFavorite: shouldBeFavorite
                )
                self.favorites = updatedItems
            } catch {
                print("Помилка оновлення Вибраного на сервері: \(error.localizedDescription). Локальні зміни залишено.")
            }
        }
    }
}
