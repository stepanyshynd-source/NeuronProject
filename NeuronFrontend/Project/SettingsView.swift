import SwiftUI

struct SettingsView: View {
    
    @EnvironmentObject var settingsVM: SettingsViewModel
    @EnvironmentObject var sessionManager: SessionManager
    
    @State private var showingRegistration = false
    
    var body: some View {
        NavigationView {
            List {
                Section("Обліковий Запис") {
                    if sessionManager.isLoggedIn, let user = sessionManager.currentUser {
                        UserProfileView(user: user)
                    } else {
                        Button {
                            print("Action: Спроба відкрити RegistrationView")
                            showingRegistration = true
                        } label: {
                            HStack {
                                Text("Створити/Увійти в Акаунт")
                                    .foregroundColor(.primary)
                                Spacer()
                            }
                        }
                    }
                }

                Section("Нагадування") {
                    HStack {
                        Text("Щоденне нагадування")
                        Spacer()
                        Toggle("", isOn: $settingsVM.isReminderEnabled)
                            .labelsHidden()
                    }
                    
                    if settingsVM.isReminderEnabled {
                        DatePicker(
                            "Час нагадування",
                            selection: $settingsVM.reminderTime,
                            displayedComponents: .hourAndMinute
                        )
                    }
                }
                
                Section("Про функції") {
                    
                    InfoDisclosureView(
                        title: "Цитати для натхнення",
                        description: "Ця секція надає вам короткі, мотивуючі цитати. Просто проведіть по екрану вбік, щоб отримати нову ідею або думку, і зберігайте найкращі у 'Вибране'",
                        iconName: "quote.bubble.fill"
                    )
                    
                    InfoDisclosureView(
                        title: "Питання для рефлексії",
                        description: "Цей інструмент допомагає зупинитися і заглибитися у свій внутрішній світ. Кожне питання спонукає до самоаналізу, планування та особистого зростання.",
                        iconName: "brain.head.profile"
                    )
                    
                    InfoDisclosureView(
                        title: "Доміно знань",
                        description: "Замість простих фактів, ця секція пропонує ланцюжки пов'язаних знань. Натискайте 'Дізнатись далі', щоб розкрити наступний пов'язаний факт і отримати глибоке натхнення",
                        iconName: "puzzlepiece.extension.fill"
                    )
                }
                
                Section("Інше") {
                    HStack {
                        Text("Версія застосунку")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.gray)
                    }
                }
            }
            .listStyle(InsetGroupedListStyle())
            .navigationTitle("Налаштування")
            
           
            .sheet(isPresented: $showingRegistration) {
                NavigationView {
                    AuthView()
                        .environmentObject(sessionManager)
                }
            }
        }
    }
}
