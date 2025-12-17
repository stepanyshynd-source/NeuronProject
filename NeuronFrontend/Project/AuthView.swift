import SwiftUI

struct AuthView: View {
    
    @EnvironmentObject var sessionManager: SessionManager
    
    @State private var username = ""
    @State private var password = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var isLoginMode = true
    
    private let authService = AuthenticationService()
    
    @Environment(\.dismiss) var dismiss
    
    var isFormValid: Bool {
        !username.isEmpty && password.count >= 6 && !isLoading
    }
    
    var body: some View {
        VStack(spacing: 20) {
            
            Text(isLoginMode ? "Увійти в Акаунт" : "Створити Акаунт")
                .font(.largeTitle).bold()
            
            TextField("Логін", text: $username)
                .keyboardType(.emailAddress)
                .autocapitalization(.none)
                .padding()
                .background(Color(.secondarySystemBackground))
                .cornerRadius(8)
            
            SecureField("Пароль (мінімум 6 символів)", text: $password)
                .padding()
                .background(Color(.secondarySystemBackground))
                .cornerRadius(8)
            
            if let errorMessage = errorMessage {
                Text(errorMessage)
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
            }
            
            Button {
                authenticateUser()
            } label: {
                if isLoading {
                    ProgressView()
                        .padding(.vertical, 8)
                } else {
                    Text(isLoginMode ? "Увійти" : "Зареєструватися").bold()
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(isFormValid ? Color.teal : Color.gray)
            .foregroundColor(.white)
            .cornerRadius(10)
            .disabled(!isFormValid)
            
            Button {
                withAnimation {
                    isLoginMode.toggle()
                    errorMessage = nil
                }
            } label: {
                Text(isLoginMode ? "Створити новий обліковий запис" : "Вже маю акаунт")
                    .foregroundColor(.teal)
            }
        }
        .padding()
        .navigationTitle(isLoginMode ? "Вхід" : "Реєстрація")
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Скасувати") {
                    dismiss()
                }
            }
        }
        
    }

    func authenticateUser() {
        Task { @MainActor in
            isLoading = true
            errorMessage = nil

            let data = RegistrationData(username: username, password: password)

            do {
                let userSession: UserSession

                if isLoginMode {
                    userSession = try await authService.login(data: data)
                } else {
                    userSession = try await authService.register(data: data)
                }

                sessionManager.login(session: userSession)
                dismiss()

            } catch {
                self.errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }
}
