//
//  ClothingRecommendation.swift
//  WeatherNotifier
//
//  Smart clothing recommendations based on weather
//

import Foundation

struct ClothingRecommendation {
    let outfit: String
    let accessories: [String]
    let advice: String
    let emoji: String
    
    static func getRecommendation(temperature: Double, condition: String, windSpeed: Double) -> ClothingRecommendation {
        let tempF = temperature
        let isRainy = condition.lowercased().contains("rain")
        let isSnowy = condition.lowercased().contains("snow")
        let isWindy = windSpeed > 15
        
        var outfit = ""
        var accessories: [String] = []
        var advice = ""
        var emoji = ""
        
        // Temperature-based recommendations
        switch tempF {
        case ...32:
            outfit = "Heavy winter coat, thermal layers, warm pants"
            accessories.append("Gloves")
            accessories.append("Scarf")
            accessories.append("Winter hat")
            advice = "Bundle up! It's freezing outside. Layer up with thermals."
            emoji = "🧥❄️"
            
        case 33...45:
            outfit = "Winter jacket, long sleeves, jeans"
            accessories.append("Light gloves")
            accessories.append("Scarf")
            advice = "It's quite cold. A warm jacket is essential."
            emoji = "🧥"
            
        case 46...55:
            outfit = "Light jacket or sweater, long pants"
            accessories.append("Light scarf (optional)")
            advice = "Cool weather. A light jacket should keep you comfortable."
            emoji = "🧥"
            
        case 56...65:
            outfit = "Long sleeve shirt, jeans or pants"
            advice = "Mild temperature. Long sleeves recommended."
            emoji = "👔"
            
        case 66...75:
            outfit = "T-shirt, jeans or light pants"
            advice = "Pleasant weather! Dress comfortably."
            emoji = "👕"
            
        case 76...85:
            outfit = "T-shirt, shorts or light pants"
            accessories.append("Sunglasses")
            advice = "Warm and comfortable. Light clothing recommended."
            emoji = "👕🩳"
            
        case 86...:
            outfit = "Tank top or light t-shirt, shorts"
            accessories.append("Sunglasses")
            accessories.append("Hat")
            advice = "It's hot! Wear light, breathable clothing. Stay hydrated!"
            emoji = "🩳☀️"
            
        default:
            outfit = "Check weather and dress accordingly"
            advice = "Weather data unavailable"
            emoji = "🤷‍♂️"
        }
        
        // Weather condition modifiers
        if isRainy {
            accessories.append("Umbrella ☔")
            accessories.append("Rain jacket")
            if !advice.isEmpty {
                advice += " Don't forget your umbrella!"
            }
        }
        
        if isSnowy {
            accessories.append("Waterproof boots")
            accessories.append("Warm socks")
            if !advice.isEmpty {
                advice += " Snow expected - wear waterproof gear!"
            }
        }
        
        if isWindy {
            accessories.append("Windbreaker")
            if !advice.isEmpty {
                advice += " It's windy out there!"
            }
        }
        
        return ClothingRecommendation(
            outfit: outfit,
            accessories: accessories,
            advice: advice,
            emoji: emoji
        )
    }
}
