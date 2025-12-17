import Foundation

class AuthenticationService {
    private let baseURL = "http://192.168.0.170:3000/api/auth"
    
    func register(data: RegistrationData) async throws -> UserSession {
        guard let url = URL(string: "\(baseURL)/register") else {
            throw URLError(.badURL)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(data)
        
        let (responseData, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.cannotParseResponse)
        }
        
        guard httpResponse.statusCode == 201 else {
            
            let errorResponse = try? JSONDecoder().decode([String: String].self, from: responseData)
            let errorMessage = errorResponse?["message"] ?? "Невідома помилка сервера (Status \(httpResponse.statusCode))"
            throw NSError(domain: "AuthError", code: httpResponse.statusCode, userInfo: [NSLocalizedDescriptionKey: errorMessage])
        }
        
        let session = try JSONDecoder().decode(UserSession.self, from: responseData)
        return session
    }
    
    func login(data: RegistrationData) async throws -> UserSession {
        guard let url = URL(string: "\(baseURL)/login") else {
            throw URLError(.badURL)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(data)
        
        let (responseData, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.cannotParseResponse)
        }
        
        guard httpResponse.statusCode == 200 else {
            let errorResponse = try? JSONDecoder().decode([String: String].self, from: responseData)
            let errorMessage = errorResponse?["message"] ?? "Невідома помилка сервера (Status \(httpResponse.statusCode))"
            throw NSError(domain: "AuthError", code: httpResponse.statusCode, userInfo: [NSLocalizedDescriptionKey: errorMessage])
        }
        
        let session = try JSONDecoder().decode(UserSession.self, from: responseData)
        return session
    }
}
