//
//  WeatherNotifierApp.swift
//  WeatherNotifier
//
//  Created by Weather Notifier
//  Production-ready Weather App with Notifications
//

import SwiftUI
import UserNotifications

@main
struct WeatherNotifierApp: App {
    @StateObject private var weatherService = WeatherService()
    @StateObject private var locationManager = LocationManager()
    @StateObject private var notificationManager = NotificationManager()
    
    init() {
        // Request notification permissions on app launch
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if granted {
                print("✅ Notification permission granted")
            } else if let error = error {
                print("❌ Notification permission error: \(error.localizedDescription)")
            }
        }
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(weatherService)
                .environmentObject(locationManager)
                .environmentObject(notificationManager)
                .onAppear {
                    // Request location permission
                    locationManager.requestLocation()
                }
        }
    }
}
