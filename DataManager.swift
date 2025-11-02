import Foundation
import Combine

class DataManager: ObservableObject {
    @Published var dailyLogs: [DailyLog] = []
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        loadData()
        
        // Listen for changes in settings to potentially update defaults
        NotificationCenter.default.publisher(for: UserDefaults.didChangeNotification)
            .sink { _ in
                self.loadData()
            }
            .store(in: &cancellables)
    }
    
    func addMealItem(to date: Date, mealType: MealType, mealItem: MealItem) {
        if let index = dailyLogs.firstIndex(where: { Calendar.current.isDate($0.date, inSameDayAs: date) }) {
            dailyLogs[index].mealItems[mealType]?.append(mealItem)
        } else {
            var newLog = DailyLog(date: date, goalCalories: 2000) // Will be updated with actual goal
            newLog.mealItems[mealType]?.append(mealItem)
            dailyLogs.append(newLog)
        }
        saveData()
    }
    
    func updateDailyGoal(for date: Date, goal: Int) {
        if let index = dailyLogs.firstIndex(where: { Calendar.current.isDate($0.date, inSameDayAs: date) }) {
            dailyLogs[index].goalCalories = goal
        } else {
            let newLog = DailyLog(date: date, goalCalories: goal)
            dailyLogs.append(newLog)
        }
        saveData()
    }
    
    func getTodaysLog() -> DailyLog? {
        let today = Date()
        return dailyLogs.first { Calendar.current.isDate($0.date, inSameDayAs: today) }
    }
    
    func getLogs(for date: Date) -> DailyLog? {
        return dailyLogs.first { Calendar.current.isDate($0.date, inSameDayAs: date) }
    }
    
    func getLogsForWeek(from startDate: Date) -> [DailyLog] {
        var weekLogs: [DailyLog] = []
        let calendar = Calendar.current
        
        for i in 0..<7 {
            let day = calendar.date(byAdding: .day, value: i, to: startDate)!
            if let log = getLogs(for: day) {
                weekLogs.append(log)
            } else {
                // Create an empty log for days without entries
                let newLog = DailyLog(date: day, goalCalories: 2000)
                weekLogs.append(newLog)
            }
        }
        return weekLogs.sorted { $0.date < $1.date }
    }
    
    func getNutritionProgress(for date: Date) -> (calories: Int, protein: Double, carbs: Double, fat: Double) {
        guard let log = getLogs(for: date) else {
            return (0, 0, 0, 0)
        }
        
        return (log.totalCalories, log.totalProtein, log.totalCarbs, log.totalFat)
    }
    
    private func saveData() {
        if let encoded = try? JSONEncoder().encode(dailyLogs) {
            UserDefaults.standard.set(encoded, forKey: "dailyLogs")
        }
    }
    
    private func loadData() {
        if let data = UserDefaults.standard.data(forKey: "dailyLogs") {
            if let decoded = try? JSONDecoder().decode([DailyLog].self, from: data) {
                dailyLogs = decoded
            }
        }
    }
}