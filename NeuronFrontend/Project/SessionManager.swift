import Foundation
import SwiftUI
import Combine

class SessionManager: ObservableObject {
    
    private let sessionKey = "user_session_data"
    private var favoritesManager: FavoritesManager?
    
    @Published var currentUser: UserSession?
    @Published var showAuthRequiredAlert: Bool = false
    
    var isLoggedIn: Bool { currentUser != nil }
    
    init(favoritesManager: FavoritesManager? = nil) {
        self.favoritesManager = favoritesManager
        loadSession()
    }
    
    private func saveSession() {
        if let userSession = currentUser,
           let encoded = try? JSONEncoder().encode(userSession) {
            UserDefaults.standard.set(encoded, forKey: sessionKey)
        }
    }
    
    private func loadSession() {
        if let savedData = UserDefaults.standard.data(forKey: sessionKey) {
            if let decodedSession = try? JSONDecoder().decode(UserSession.self, from: savedData) {
                self.currentUser = decodedSession
            }
        }
    }
    
    private func clearSession() {
        UserDefaults.standard.removeObject(forKey: sessionKey)
    }
    
    func login(session: UserSession) {
        self.currentUser = session
        saveSession()
    }
    
    func logout() {
        self.currentUser = nil
        clearSession()
    }
}
