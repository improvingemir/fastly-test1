//
//  WeatherData.swift
//  WeatherNotifier
//
//  Weather data models for API responses
//

import Foundation

// MARK: - Weather Response Models

struct WeatherResponse: Codable {
    let coord: Coordinate
    let weather: [Weather]
    let main: MainWeather
    let wind: Wind
    let clouds: Clouds
    let dt: Int
    let sys: Sys
    let timezone: Int
    let name: String
}

struct ForecastResponse: Codable {
    let list: [ForecastItem]
    let city: City
}

struct ForecastItem: Codable {
    let dt: Int
    let main: MainWeather
    let weather: [Weather]
    let wind: Wind
    let clouds: Clouds
    let dt_txt: String
}

struct Coordinate: Codable {
    let lon: Double
    let lat: Double
}

struct Weather: Codable {
    let id: Int
    let main: String
    let description: String
    let icon: String
}

struct MainWeather: Codable {
    let temp: Double
    let feels_like: Double
    let temp_min: Double
    let temp_max: Double
    let pressure: Int
    let humidity: Int
}

struct Wind: Codable {
    let speed: Double
    let deg: Int?
}

struct Clouds: Codable {
    let all: Int
}

struct Sys: Codable {
    let country: String?
    let sunrise: Int
    let sunset: Int
}

struct City: Codable {
    let name: String
    let coord: Coordinate
    let country: String
}

// MARK: - View Models

struct WeatherViewModel {
    let location: String
    let temperature: Double
    let feelsLike: Double
    let condition: String
    let description: String
    let humidity: Int
    let windSpeed: Double
    let icon: String
    
    var temperatureFahrenheit: String {
        String(format: "%.0f°F", temperature)
    }
    
    var feelsLikeFahrenheit: String {
        String(format: "%.0f°F", feelsLike)
    }
    
    var weatherEmoji: String {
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
    
    init(from response: WeatherResponse) {
        self.location = response.name
        self.temperature = response.main.temp
        self.feelsLike = response.main.feels_like
        self.condition = response.weather.first?.main ?? "Unknown"
        self.description = response.weather.first?.description.capitalized ?? "No description"
        self.humidity = response.main.humidity
        self.windSpeed = response.wind.speed
        self.icon = response.weather.first?.icon ?? ""
    }
}

struct DailyForecast {
    let date: Date
    let tempHigh: Double
    let tempLow: Double
    let condition: String
    let description: String
    let icon: String
    
    var dayOfWeek: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE"
        return formatter.string(from: date)
    }
    
    var highTempFahrenheit: String {
        String(format: "%.0f°F", tempHigh)
    }
    
    var lowTempFahrenheit: String {
        String(format: "%.0f°F", tempLow)
    }
    
    var weatherEmoji: String {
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
}
