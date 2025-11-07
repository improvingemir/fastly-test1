//
//  ContentView.swift
//  WeatherNotifier
//
//  Main weather display view with modern UI
//

import SwiftUI
import CoreLocation

struct ContentView: View {
    @EnvironmentObject var weatherService: WeatherService
    @EnvironmentObject var locationManager: LocationManager
    @EnvironmentObject var notificationManager: NotificationManager
    
    @State private var showingSettings = false
    @State private var selectedTab = 0
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background gradient
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.blue.opacity(0.6),
                        Color.purple.opacity(0.4)
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        if weatherService.isLoading {
                            ProgressView("Loading weather...")
                                .foregroundColor(.white)
                                .padding()
                        } else if let error = weatherService.errorMessage {
                            ErrorView(message: error) {
                                refreshWeather()
                            }
                        } else if let weather = weatherService.currentWeather {
                            CurrentWeatherView(weather: weather)
                            
                            if let location = locationManager.location {
                                ClothingAdviceView(
                                    temperature: weather.temperature,
                                    condition: weather.condition,
                                    windSpeed: weather.windSpeed
                                )
                            }
                            
                            if !weatherService.forecast.isEmpty {
                                ForecastView(forecast: weatherService.forecast)
                            }
                        } else {
                            WelcomeView {
                                refreshWeather()
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Weather Notifier")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: refreshWeather) {
                        Image(systemName: "arrow.clockwise")
                            .foregroundColor(.white)
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingSettings = true }) {
                        Image(systemName: "gearshape.fill")
                            .foregroundColor(.white)
                    }
                }
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView()
            }
            .onChange(of: locationManager.location) { newLocation in
                if let location = newLocation {
                    Task {
                        await weatherService.fetchWeather(
                            latitude: location.coordinate.latitude,
                            longitude: location.coordinate.longitude
                        )
                    }
                }
            }
        }
    }
    
    private func refreshWeather() {
        locationManager.requestLocation()
    }
}

// MARK: - Current Weather View

struct CurrentWeatherView: View {
    let weather: WeatherViewModel
    
    var body: some View {
        VStack(spacing: 15) {
            // Location
            Text(weather.location)
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.white)
            
            // Weather emoji
            Text(weather.weatherEmoji)
                .font(.system(size: 80))
            
            // Temperature
            Text(weather.temperatureFahrenheit)
                .font(.system(size: 70, weight: .thin))
                .foregroundColor(.white)
            
            // Condition
            Text(weather.description)
                .font(.title3)
                .foregroundColor(.white.opacity(0.9))
            
            // Feels like
            Text("Feels like \(weather.feelsLikeFahrenheit)")
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.8))
            
            // Additional info
            HStack(spacing: 30) {
                WeatherInfoItem(
                    icon: "humidity.fill",
                    value: "\(weather.humidity)%",
                    label: "Humidity"
                )
                
                WeatherInfoItem(
                    icon: "wind",
                    value: String(format: "%.1f mph", weather.windSpeed),
                    label: "Wind"
                )
            }
            .padding(.top, 10)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white.opacity(0.2))
                .shadow(radius: 10)
        )
    }
}

// MARK: - Weather Info Item

struct WeatherInfoItem: View {
    let icon: String
    let value: String
    let label: String
    
    var body: some View {
        VStack(spacing: 5) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.white)
            
            Text(value)
                .font(.headline)
                .foregroundColor(.white)
            
            Text(label)
                .font(.caption)
                .foregroundColor(.white.opacity(0.8))
        }
    }
}

// MARK: - Clothing Advice View

struct ClothingAdviceView: View {
    let temperature: Double
    let condition: String
    let windSpeed: Double
    
    var recommendation: ClothingRecommendation {
        ClothingRecommendation.getRecommendation(
            temperature: temperature,
            condition: condition,
            windSpeed: windSpeed
        )
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Text(recommendation.emoji)
                    .font(.title)
                
                Text("What to Wear")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
            
            VStack(alignment: .leading, spacing: 10) {
                Text(recommendation.advice)
                    .font(.body)
                    .foregroundColor(.white.opacity(0.95))
                
                Divider()
                    .background(Color.white.opacity(0.3))
                
                VStack(alignment: .leading, spacing: 8) {
                    Label(recommendation.outfit, systemImage: "tshirt.fill")
                        .font(.subheadline)
                        .foregroundColor(.white)
                    
                    if !recommendation.accessories.isEmpty {
                        Divider()
                            .background(Color.white.opacity(0.3))
                        
                        Text("Accessories:")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.white.opacity(0.8))
                        
                        ForEach(recommendation.accessories, id: \.self) { accessory in
                            Label(accessory, systemImage: "checkmark.circle.fill")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.9))
                        }
                    }
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white.opacity(0.2))
                .shadow(radius: 10)
        )
    }
}

// MARK: - Forecast View

struct ForecastView: View {
    let forecast: [DailyForecast]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("5-Day Forecast")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .padding(.horizontal)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 15) {
                    ForEach(forecast.indices, id: \.self) { index in
                        ForecastDayCard(day: forecast[index])
                    }
                }
                .padding(.horizontal)
            }
        }
    }
}

// MARK: - Forecast Day Card

struct ForecastDayCard: View {
    let day: DailyForecast
    
    var body: some View {
        VStack(spacing: 10) {
            Text(day.dayOfWeek)
                .font(.headline)
                .foregroundColor(.white)
            
            Text(day.weatherEmoji)
                .font(.system(size: 40))
            
            Text(day.highTempFahrenheit)
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(.white)
            
            Text(day.lowTempFahrenheit)
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.7))
            
            Text(day.condition)
                .font(.caption)
                .foregroundColor(.white.opacity(0.8))
        }
        .padding()
        .frame(width: 120)
        .background(
            RoundedRectangle(cornerRadius: 15)
                .fill(Color.white.opacity(0.2))
        )
    }
}

// MARK: - Welcome View

struct WelcomeView: View {
    let onRefresh: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "cloud.sun.fill")
                .font(.system(size: 80))
                .foregroundColor(.white)
            
            Text("Welcome to Weather Notifier")
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
            
            Text("Get daily weather updates and clothing recommendations")
                .font(.body)
                .foregroundColor(.white.opacity(0.9))
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button(action: onRefresh) {
                Label("Get Weather", systemImage: "location.fill")
                    .font(.headline)
                    .foregroundColor(.blue)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(15)
            }
            .padding(.top)
        }
        .padding()
    }
}

// MARK: - Error View

struct ErrorView: View {
    let message: String
    let onRetry: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 60))
                .foregroundColor(.yellow)
            
            Text("Oops!")
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(.white)
            
            Text(message)
                .font(.body)
                .foregroundColor(.white.opacity(0.9))
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button(action: onRetry) {
                Label("Try Again", systemImage: "arrow.clockwise")
                    .font(.headline)
                    .foregroundColor(.blue)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(15)
            }
        }
        .padding()
    }
}

#Preview {
    ContentView()
        .environmentObject(WeatherService())
        .environmentObject(LocationManager())
        .environmentObject(NotificationManager())
}
