//
//  WeatherService.swift
//  WeatherNotifier
//
//  Weather API service with OpenWeatherMap integration
//

import Foundation
import CoreLocation

class WeatherService: ObservableObject {
    @Published var currentWeather: WeatherViewModel?
    @Published var forecast: [DailyForecast] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    // IMPORTANT: Replace with your OpenWeatherMap API key
    // Get free API key at: https://openweathermap.org/api
    private let apiKey = "YOUR_API_KEY_HERE"
    private let baseURL = "https://api.openweathermap.org/data/2.5"
    
    // MARK: - Fetch Current Weather
    
    func fetchWeather(latitude: Double, longitude: Double) async {
        guard apiKey != "YOUR_API_KEY_HERE" else {
            await MainActor.run {
                self.errorMessage = "Please add your OpenWeatherMap API key in WeatherService.swift"
            }
            return
        }
        
        await MainActor.run { self.isLoading = true }
        
        let urlString = "\(baseURL)/weather?lat=\(latitude)&lon=\(longitude)&appid=\(apiKey)&units=imperial"
        
        guard let url = URL(string: urlString) else {
            await MainActor.run {
                self.errorMessage = "Invalid URL"
                self.isLoading = false
            }
            return
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                throw URLError(.badServerResponse)
            }
            
            let weatherResponse = try JSONDecoder().decode(WeatherResponse.self, from: data)
            
            await MainActor.run {
                self.currentWeather = WeatherViewModel(from: weatherResponse)
                self.errorMessage = nil
                self.isLoading = false
            }
            
            // Also fetch forecast
            await fetchForecast(latitude: latitude, longitude: longitude)
            
        } catch {
            await MainActor.run {
                self.errorMessage = "Failed to fetch weather: \(error.localizedDescription)"
                self.isLoading = false
            }
        }
    }
    
    // MARK: - Fetch 5-Day Forecast
    
    func fetchForecast(latitude: Double, longitude: Double) async {
        guard apiKey != "YOUR_API_KEY_HERE" else { return }
        
        let urlString = "\(baseURL)/forecast?lat=\(latitude)&lon=\(longitude)&appid=\(apiKey)&units=imperial"
        
        guard let url = URL(string: urlString) else { return }
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                throw URLError(.badServerResponse)
            }
            
            let forecastResponse = try JSONDecoder().decode(ForecastResponse.self, from: data)
            
            // Process forecast data - group by day and get min/max temps
            let dailyForecasts = processForecastData(forecastResponse.list)
            
            await MainActor.run {
                self.forecast = dailyForecasts
            }
            
        } catch {
            print("Failed to fetch forecast: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Process Forecast Data
    
    private func processForecastData(_ items: [ForecastItem]) -> [DailyForecast] {
        let calendar = Calendar.current
        var dailyData: [Date: (temps: [Double], conditions: [String], icons: [String])] = [:]
        
        for item in items {
            let date = Date(timeIntervalSince1970: TimeInterval(item.dt))
            let dayStart = calendar.startOfDay(for: date)
            
            if dailyData[dayStart] == nil {
                dailyData[dayStart] = ([], [], [])
            }
            
            dailyData[dayStart]?.temps.append(item.main.temp)
            if let condition = item.weather.first?.main {
                dailyData[dayStart]?.conditions.append(condition)
            }
            if let icon = item.weather.first?.icon {
                dailyData[dayStart]?.icons.append(icon)
            }
        }
        
        let forecasts = dailyData.map { (date, data) -> DailyForecast in
            let maxTemp = data.temps.max() ?? 0
            let minTemp = data.temps.min() ?? 0
            let mostCommonCondition = data.conditions.mostCommon() ?? "Unknown"
            let icon = data.icons.first ?? ""
            
            return DailyForecast(
                date: date,
                tempHigh: maxTemp,
                tempLow: minTemp,
                condition: mostCommonCondition,
                description: mostCommonCondition,
                icon: icon
            )
        }
        
        return forecasts.sorted { $0.date < $1.date }.prefix(5).map { $0 }
    }
    
    // MARK: - Get Tomorrow's Weather for Notification
    
    func getTomorrowWeather(latitude: Double, longitude: Double) async -> (condition: String, temp: Double, clothing: ClothingRecommendation)? {
        guard apiKey != "YOUR_API_KEY_HERE" else { return nil }
        
        let urlString = "\(baseURL)/forecast?lat=\(latitude)&lon=\(longitude)&appid=\(apiKey)&units=imperial"
        
        guard let url = URL(string: urlString) else { return nil }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let forecastResponse = try JSONDecoder().decode(ForecastResponse.self, from: data)
            
            // Get tomorrow's date
            let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date()
            let tomorrowStart = Calendar.current.startOfDay(for: tomorrow)
            
            // Find forecasts for tomorrow
            let tomorrowForecasts = forecastResponse.list.filter { item in
                let itemDate = Date(timeIntervalSince1970: TimeInterval(item.dt))
                return Calendar.current.isDate(itemDate, inSameDayAs: tomorrow)
            }
            
            guard !tomorrowForecasts.isEmpty else { return nil }
            
            // Get noon forecast or closest to noon
            let noonForecast = tomorrowForecasts.sorted { abs($0.dt - Int(tomorrowStart.timeIntervalSince1970 + 43200)) < abs($1.dt - Int(tomorrowStart.timeIntervalSince1970 + 43200)) }.first
            
            guard let forecast = noonForecast,
                  let weather = forecast.weather.first else { return nil }
            
            let temp = forecast.main.temp
            let windSpeed = forecast.wind.speed
            let clothing = ClothingRecommendation.getRecommendation(
                temperature: temp,
                condition: weather.main,
                windSpeed: windSpeed
            )
            
            return (weather.main, temp, clothing)
        } catch {
            print("Failed to fetch tomorrow's weather: \(error.localizedDescription)")
            return nil
        }
    }
}

// MARK: - Array Extension

extension Array where Element == String {
    func mostCommon() -> String? {
        let counts = self.reduce(into: [:]) { $0[$1, default: 0] += 1 }
        return counts.max(by: { $0.value < $1.value })?.key
    }
}
