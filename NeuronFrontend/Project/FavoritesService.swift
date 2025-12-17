import Foundation

class FavoritesService {
    
    private let baseURL = "http://192.168.0.170:3000/api/favorites"

    private func getAuthHeader(session: UserSession?) -> [String: String] {
        guard let token = session?.token else {
            return [:]
        }
        return ["Authorization": "Bearer \(token)"]
    }

    func fetchFavorites(session: UserSession) async throws -> [FavoriteItem] {
        guard let url = URL(string: "\(baseURL)/get") else { throw URLError(.badURL) }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        getAuthHeader(session: session).forEach { key, value in
            request.setValue(value, forHTTPHeaderField: key)
        }
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw URLError(.cannotParseResponse)
        }
        
        let responseStruct = try JSONDecoder().decode([String: [FavoriteItem]].self, from: data)
        return responseStruct["favorites"] ?? []
    }

    func toggleFavorite(session: UserSession, item: FavoriteItem, isFavorite: Bool) async throws -> [FavoriteItem] {
        guard let url = URL(string: "\(baseURL)/toggle") else { throw URLError(.badURL) }

        struct TogglePayload: Encodable {
            let item: FavoriteItem
            let isFavorite: Bool
        }
        let payload = TogglePayload(item: item, isFavorite: isFavorite)
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        getAuthHeader(session: session).forEach { key, value in
            request.setValue(value, forHTTPHeaderField: key)
        }

        request.httpBody = try JSONEncoder().encode(payload)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw URLError(.cannotParseResponse)
        }
        
        let responseStruct = try JSONDecoder().decode([String: [FavoriteItem]].self, from: data)
        return responseStruct["favorites"] ?? []
    }
}

extension Encodable {
    var jsonDictionary: [String: Any]? {
        guard let data = try? JSONEncoder().encode(self),
              let dictionary = try? JSONSerialization.jsonObject(with: data, options: .allowFragments) as? [String: Any] else {
            return nil
        }
        return dictionary
    }
}
