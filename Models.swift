import Foundation
import SwiftUI

struct Food: Identifiable, Codable {
    let id = UUID()
    let name: String
    let calories: Int
    let protein: Double
    let carbs: Double
    let fat: Double
    let servingSize: String
    let brand: String?
    
    var macros: String {
        "P: \(protein)g | C: \(carbs)g | F: \(fat)g"
    }
}

struct MealItem: Identifiable, Codable {
    let id = UUID()
    let food: Food
    let quantity: Double
    let timestamp: Date
    
    var totalCalories: Int {
        Int(Double(food.calories) * quantity)
    }
    
    var totalProtein: Double {
        food.protein * quantity
    }
    
    var totalCarbs: Double {
        food.carbs * quantity
    }
    
    var totalFat: Double {
        food.fat * quantity
    }
}

enum MealType: String, CaseIterable, Codable {
    case breakfast = "Breakfast"
    case lunch = "Lunch"
    case dinner = "Dinner"
    case snack = "Snack"
}

struct DailyLog: Identifiable, Codable {
    let id = UUID()
    let date: Date
    var mealItems: [MealType: [MealItem]]
    var goalCalories: Int
    
    var totalCalories: Int {
        mealItems.values.flatMap { $0 }.reduce(0) { $0 + $1.totalCalories }
    }
    
    var totalProtein: Double {
        mealItems.values.flatMap { $0 }.reduce(0) { $0 + $1.totalProtein }
    }
    
    var totalCarbs: Double {
        mealItems.values.flatMap { $0 }.reduce(0) { $0 + $1.totalCarbs }
    }
    
    var totalFat: Double {
        mealItems.values.flatMap { $0 }.reduce(0) { $0 + $1.totalFat }
    }
    
    init(date: Date, goalCalories: Int = 2000) {
        self.date = date
        self.goalCalories = goalCalories
        self.mealItems = [:]
        for mealType in MealType.allCases {
            self.mealItems[mealType] = []
        }
    }
}