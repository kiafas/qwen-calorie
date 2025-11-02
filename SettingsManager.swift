import Foundation
import Combine

class SettingsManager: ObservableObject {
    @Published var dailyCalorieGoal: Int = 2000 {
        didSet {
            UserDefaults.standard.set(dailyCalorieGoal, forKey: "dailyCalorieGoal")
        }
    }
    
    @Published var dailyProteinGoal: Double = 150.0 {
        didSet {
            UserDefaults.standard.set(dailyProteinGoal, forKey: "dailyProteinGoal")
        }
    }
    
    @Published var dailyCarbGoal: Double = 250.0 {
        didSet {
            UserDefaults.standard.set(dailyCarbGoal, forKey: "dailyCarbGoal")
        }
    }
    
    @Published var dailyFatGoal: Double = 67.0 {
        didSet {
            UserDefaults.standard.set(dailyFatGoal, forKey: "dailyFatGoal")
        }
    }
    
    @Published var unitSystem: UnitSystem = .metric {
        didSet {
            UserDefaults.standard.set(unitSystem.rawValue, forKey: "unitSystem")
        }
    }
    
    @Published var startDayAt: Int = 5 {  // 5 AM as start of day
        didSet {
            UserDefaults.standard.set(startDayAt, forKey: "startDayAt")
        }
    }
    
    @Published var showMacros: Bool = true {
        didSet {
            UserDefaults.standard.set(showMacros, forKey: "showMacros")
        }
    }
    
    init() {
        self.dailyCalorieGoal = UserDefaults.standard.integer(forKey: "dailyCalorieGoal")
        self.dailyProteinGoal = UserDefaults.standard.double(forKey: "dailyProteinGoal")
        self.dailyCarbGoal = UserDefaults.standard.double(forKey: "dailyCarbGoal")
        self.dailyFatGoal = UserDefaults.standard.double(forKey: "dailyFatGoal")
        self.unitSystem = UnitSystem(rawValue: UserDefaults.standard.string(forKey: "unitSystem") ?? "metric") ?? .metric
        self.startDayAt = UserDefaults.standard.integer(forKey: "startDayAt")
        self.showMacros = UserDefaults.standard.bool(forKey: "showMacros")
        
        // Set default values if not set
        if self.dailyCalorieGoal == 0 {
            self.dailyCalorieGoal = 2000
        }
        if self.dailyProteinGoal == 0 {
            self.dailyProteinGoal = 150.0
        }
        if self.dailyCarbGoal == 0 {
            self.dailyCarbGoal = 250.0
        }
        if self.dailyFatGoal == 0 {
            self.dailyFatGoal = 67.0
        }
    }
}

enum UnitSystem: String {
    case metric = "metric"
    case imperial = "imperial"
}