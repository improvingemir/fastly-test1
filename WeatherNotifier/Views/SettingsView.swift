//
//  SettingsView.swift
//  WeatherNotifier
//
//  Settings for notification time and preferences
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var notificationManager: NotificationManager
    @EnvironmentObject var locationManager: LocationManager
    @Environment(\.dismiss) var dismiss
    
    @State private var showingPermissionAlert = false
    @State private var permissionMessage = ""
    
    var body: some View {
        NavigationView {
            Form {
                // MARK: - Notifications Section
                
                Section(header: Text("Daily Notifications")) {
                    Toggle("Enable Notifications", isOn: $notificationManager.notificationsEnabled)
                        .tint(.blue)
                    
                    if notificationManager.notificationsEnabled {
                        DatePicker(
                            "Notification Time",
                            selection: $notificationManager.notificationTime,
                            displayedComponents: .hourAndMinute
                        )
                        .datePickerStyle(.compact)
                        
                        Text("You'll receive daily weather updates at this time")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                // MARK: - Test Notification Section
                
                if notificationManager.notificationsEnabled {
                    Section(header: Text("Test")) {
                        Button(action: sendTestNotification) {
                            HStack {
                                Image(systemName: "bell.badge.fill")
                                    .foregroundColor(.blue)
                                Text("Send Test Notification")
                                    .foregroundColor(.primary)
                            }
                        }
                        
                        Text("Send a test notification with current weather")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                // MARK: - Location Section
                
                Section(header: Text("Location")) {
                    HStack {
                        Text("Status")
                        Spacer()
                        Text(locationStatusText)
                            .foregroundColor(locationStatusColor)
                    }
                    
                    if let location = locationManager.location {
                        VStack(alignment: .leading, spacing: 5) {
                            Text("Current Location")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            Text("Lat: \(location.coordinate.latitude, specifier: "%.4f")")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            Text("Lon: \(location.coordinate.longitude, specifier: "%.4f")")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    if locationManager.authorizationStatus == .denied ||
                       locationManager.authorizationStatus == .restricted {
                        Button(action: openSettings) {
                            HStack {
                                Image(systemName: "gear")
                                Text("Open Settings")
                            }
                        }
                    }
                }
                
                // MARK: - About Section
                
                Section(header: Text("About")) {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("Weather Data")
                        Spacer()
                        Text("OpenWeatherMap")
                            .foregroundColor(.secondary)
                    }
                    
                    Link(destination: URL(string: "https://openweathermap.org")!) {
                        HStack {
                            Text("API Provider")
                            Spacer()
                            Image(systemName: "arrow.up.right.square")
                                .foregroundColor(.blue)
                        }
                    }
                }
                
                // MARK: - Info Section
                
                Section(header: Text("How It Works")) {
                    VStack(alignment: .leading, spacing: 10) {
                        InfoRow(
                            icon: "location.fill",
                            title: "Location",
                            description: "Uses your current location to fetch accurate weather"
                        )
                        
                        Divider()
                        
                        InfoRow(
                            icon: "bell.fill",
                            title: "Notifications",
                            description: "Sends daily weather alerts with clothing recommendations"
                        )
                        
                        Divider()
                        
                        InfoRow(
                            icon: "tshirt.fill",
                            title: "Smart Advice",
                            description: "Suggests what to wear based on temperature and conditions"
                        )
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .alert("Permission Required", isPresented: $showingPermissionAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(permissionMessage)
            }
        }
    }
    
    // MARK: - Helper Methods
    
    private var locationStatusText: String {
        switch locationManager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            return "Authorized"
        case .denied:
            return "Denied"
        case .restricted:
            return "Restricted"
        case .notDetermined:
            return "Not Determined"
        @unknown default:
            return "Unknown"
        }
    }
    
    private var locationStatusColor: Color {
        switch locationManager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            return .green
        case .denied, .restricted:
            return .red
        case .notDetermined:
            return .orange
        @unknown default:
            return .gray
        }
    }
    
    private func sendTestNotification() {
        guard let location = locationManager.location else {
            permissionMessage = "Location not available. Please enable location services."
            showingPermissionAlert = true
            return
        }
        
        Task {
            let hasPermission = await notificationManager.checkPermissionStatus()
            
            if hasPermission {
                notificationManager.sendTestNotification(
                    latitude: location.coordinate.latitude,
                    longitude: location.coordinate.longitude
                )
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    permissionMessage = "Test notification sent! Check your notifications."
                    showingPermissionAlert = true
                }
            } else {
                let granted = await notificationManager.requestPermission()
                if granted {
                    notificationManager.sendTestNotification(
                        latitude: location.coordinate.latitude,
                        longitude: location.coordinate.longitude
                    )
                } else {
                    permissionMessage = "Notification permission denied. Please enable in Settings."
                    showingPermissionAlert = true
                }
            }
        }
    }
    
    private func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }
}

// MARK: - Info Row

struct InfoRow: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 15) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.blue)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.headline)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(NotificationManager())
        .environmentObject(LocationManager())
}
