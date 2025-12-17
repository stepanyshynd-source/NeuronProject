import SwiftUI
import Combine
import UserNotifications

class SettingsViewModel: ObservableObject {
    @Published var isReminderEnabled: Bool {
        didSet {
            UserDefaults.standard.set(isReminderEnabled, forKey: SettingsViewModel.reminderKey)
            if isReminderEnabled {
                scheduleDailyReminder()
            } else {
                removeReminder()
            }
        }
    }
    
    @Published var reminderTime: Date {
        didSet {
            saveReminderTime()
            if isReminderEnabled {
                scheduleDailyReminder()
            }
        }
    }
    
    private static let reminderKey = "isReminderEnabled"
    private static let reminderTimeKey = "reminderTime"
    
    init() {
        let initialIsReminderEnabled = UserDefaults.standard.bool(forKey: SettingsViewModel.reminderKey)
        
        let initialReminderTime: Date = {
            if let time = UserDefaults.standard.object(forKey: SettingsViewModel.reminderTimeKey) as? Date {
                return time
            } else {
                var components = DateComponents()
                components.hour = 9
                components.minute = 0
                return Calendar.current.date(from: components) ?? Date()
            }
        }()
        
        self.isReminderEnabled = initialIsReminderEnabled
        self.reminderTime = initialReminderTime
        
        if initialIsReminderEnabled {
            scheduleDailyReminder()
        }
    }
    
    func scheduleDailyReminder() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { [weak self] granted, _ in
            guard granted, let self else { return }
            self.createDailyNotification()
        }
    }
    
    private func createDailyNotification() {
        removeReminder()
        let content = UNMutableNotificationContent()
        content.title = "Натхнення на день"
        content.body = "Час для підняття мотивації!"
        content.sound = .default

        let calendar = Calendar.current
        let timeComponents = calendar.dateComponents([.hour, .minute], from: reminderTime)
        var dateComponents = DateComponents()
        dateComponents.hour = timeComponents.hour
        dateComponents.minute = timeComponents.minute
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        
        let request = UNNotificationRequest(identifier: "dailyQuoteReminder", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }
    
    func removeReminder() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["dailyQuoteReminder"])
    }
    
    private func saveReminderTime() {
        UserDefaults.standard.set(reminderTime, forKey: SettingsViewModel.reminderTimeKey)
    }
}
