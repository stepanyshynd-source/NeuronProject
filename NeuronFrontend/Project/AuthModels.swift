import Foundation

struct UserSession: Codable {
    let username: String
    let token: String
}

struct RegistrationData: Encodable {
    let username: String
    let password: String
}
