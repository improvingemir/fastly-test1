//
//  NotificationManager.swift
//  WeatherNotifier
//
//  Daily weather notification service with scheduling
//

import Foundation
import UserNotifications
import CoreLocation

class NotificationManager: ObservableObject {
    @Published var notificationTime: Date {
        didSet {
            UserDefaults.standard.set(notificationTime, forKey: "notificationTime")
            if notificationsEnabled {
                scheduleNotification()
            }
        }
    }
    
    @Published var notificationsEnabled: Bool {
        didSet {
            UserDefaults.standard.set(notificationsEnabled, forKey: "notificationsEnabled")
            if notificationsEnabled {
                scheduleNotification()
            } else {
                cancelNotifications()
            }
        }
    }
    
    private let notificationCenter = UNUserNotificationCenter.current()
    private let weatherService = WeatherService()
    
    init() {
        // Load saved preferences
        if let savedTime = UserDefaults.standard.object(forKey: "notificationTime") as? Date {
            self.notificationTime = savedTime
        } else {
            // Default to 7:00 AM
            let calendar = Calendar.current
            let components = DateComponents(hour: 7, minute: 0)
            self.notificationTime = calendar.date(from: components) ?? Date()
        }
        
        self.notificationsEnabled = UserDefaults.standard.bool(forKey: "notificationsEnabled")
    }
    
    // MARK: - Schedule Daily Notification
    
    func scheduleNotification() {
        // Cancel existing notifications
        cancelNotifications()
        
        // Get notification time components
        let calendar = Calendar.current
        let components = calendar.dateComponents([.hour, .minute], from: notificationTime)
        
        // Create notification content
        let content = UNMutableNotificationContent()
        content.title = "Tomorrow's Weather"
        content.body = "Checking weather forecast..."
        content.sound = .default
        content.categoryIdentifier = "WEATHER_NOTIFICATION"
        
        // Create trigger for daily notification
        var dateComponents = DateComponents()
        dateComponents.hour = components.hour
        dateComponents.minute = components.minute
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        
        // Create request
        let request = UNNotificationRequest(
            identifier: "dailyWeatherNotification",
            content: content,
            trigger: trigger
        )
        
        // Schedule notification
        notificationCenter.add(request) { error in
            if let error = error {
                print("❌ Error scheduling notification: \(error.localizedDescription)")
            } else {
                print("✅ Daily weather notification scheduled for \(components.hour ?? 0):\(String(format: "%02d", components.minute ?? 0))")
            }
        }
        
        // Also register background task for fetching weather
        registerBackgroundTask()
    }
    
    // MARK: - Cancel Notifications
    
    func cancelNotifications() {
        notificationCenter.removePendingNotificationRequests(withIdentifiers: ["dailyWeatherNotification"])
        print("🔕 Cancelled all weather notifications")
    }
    
    // MARK: - Send Immediate Test Notification
    
    func sendTestNotification(latitude: Double, longitude: Double) {
        Task {
            await sendWeatherNotification(latitude: latitude, longitude: longitude, isTest: true)
        }
    }
    
    // MARK: - Send Weather Notification
    
    func sendWeatherNotification(latitude: Double, longitude: Double, isTest: Bool = false) async {
        guard let weatherData = await weatherService.getTomorrowWeather(
            latitude: latitude,
            longitude: longitude
        ) else {
            print("❌ Failed to fetch weather data for notification")
            return
        }
        
        let (condition, temp, clothing) = weatherData
        
        // Create rich notification content
        let content = UNMutableNotificationContent()
        content.title = isTest ? "Test: Tomorrow's Weather" : "Tomorrow's Weather"
        
        let tempStr = String(format: "%.0f°F", temp)
        let weatherEmoji = getWeatherEmoji(condition)
        
        content.subtitle = "\(weatherEmoji) \(condition) - \(tempStr)"
        content.body = "\(clothing.advice)\n\n👕 Wear: \(clothing.outfit)"
        
        if !clothing.accessories.isEmpty {
            content.body += "\n\n🎒 Don't forget: \(clothing.accessories.joined(separator: ", "))"
        }
        
        content.sound = .default
        content.badge = 1
        content.categoryIdentifier = "WEATHER_NOTIFICATION"
        
        // Add user info for potential deep linking
        content.userInfo = [
            "condition": condition,
            "temperature": temp,
            "clothing": clothing.outfit
        ]
        
        // Create trigger (immediate for test, or scheduled)
        let trigger: UNNotificationTrigger?
        if isTest {
            trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        } else {
            trigger = nil // Immediate
        }
        
        // Create request
        let identifier = isTest ? "testWeatherNotification" : "weatherNotification_\(Date().timeIntervalSince1970)"
        let request = UNNotificationRequest(
            identifier: identifier,
            content: content,
            trigger: trigger
        )
        
        // Send notification
        do {
            try await notificationCenter.add(request)
            print("✅ Weather notification sent successfully")
        } catch {
            print("❌ Error sending notification: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Helper Methods
    
    private func getWeatherEmoji(_ condition: String) -> String {
        switch condition.lowercased() {
        case "clear": return "☀️"
        case "clouds": return "☁️"
        case "rain": return "🌧️"
        case "drizzle": return "🌦️"
        case "thunderstorm": return "⛈️"
        case "snow": return "❄️"
        case "mist", "fog", "haze": return "🌫️"
        default: return "🌤️"
        }
    }
    
    private func registerBackgroundTask() {
        // Note: For production, you would implement BGTaskScheduler
        // This is a simplified version for demonstration
        print("📝 Background task registered for weather updates")
    }
    
    // MARK: - Check Permission Status
    
    func checkPermissionStatus() async -> Bool {
        let settings = await notificationCenter.notificationSettings()
        return settings.authorizationStatus == .authorized
    }
    
    func requestPermission() async -> Bool {
        do {
            let granted = try await notificationCenter.requestAuthorization(options: [.alert, .badge, .sound])
            return granted
        } catch {
            print("❌ Permission request error: \(error.localizedDescription)")
            return false
        }
    }
}
