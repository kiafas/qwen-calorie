import Foundation
import Combine

// MARK: - Main App ViewModel
class AppViewModel: ObservableObject {
    @Published var dataManager = DataManager()
    @Published var settingsManager = SettingsManager()
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        setupBindings()
    }
    
    private func setupBindings() {
        // Sync settings with daily logs when they change
        $settingsManager
            .sink { [weak self] settings in
                // Update existing logs with new goal if needed
                self?.updateLogGoalsIfNeeded(to: settings.dailyCalorieGoal)
            }
            .store(in: &cancellables)
    }
    
    private func updateLogGoalsIfNeeded(to newGoal: Int) {
        // Update today's goal if different
        if let todayIndex = dataManager.dailyLogs.firstIndex(where: { Calendar.current.isDate($0.date, inSameDayAs: Date()) }) {
            dataManager.dailyLogs[todayIndex].goalCalories = newGoal
        }
    }
}

// MARK: - Home View ViewModel
class HomeViewModel: ObservableObject {
    @Published var dailyLog: DailyLog?
    @Published var dailyProgress: Double = 0.0
    @Published var weekLogs: [DailyLog] = []
    
    private var dataManager: DataManager
    private var settingsManager: SettingsManager
    private var cancellables = Set<AnyCancellable>()
    
    init(dataManager: DataManager, settingsManager: SettingsManager) {
        self.dataManager = dataManager
        self.settingsManager = settingsManager
        
        setupBindings()
        updateData()
    }
    
    private func setupBindings() {
        // Update when data changes
        dataManager.$dailyLogs
            .sink { [weak self] _ in
                self?.updateData()
            }
            .store(in: &cancellables)
        
        // Update when settings change
        settingsManager.$dailyCalorieGoal
            .sink { [weak self] _ in
                self?.updateData()
            }
            .store(in: &cancellables)
    }
    
    private func updateData() {
        dailyLog = dataManager.getTodaysLog()
        dailyProgress = calculateDailyProgress()
        
        if let today = dataManager.dailyLogs.first?.date {
            let calendar = Calendar.current
            let weekStart = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: today))!
            weekLogs = dataManager.getLogsForWeek(from: weekStart)
        }
    }
    
    private func calculateDailyProgress() -> Double {
        guard let log = dailyLog else { return 0 }
        let progress = Double(log.totalCalories) / Double(settingsManager.dailyCalorieGoal)
        return min(progress, 1.0)
    }
    
    var remainingCalories: Int {
        guard let log = dailyLog else { return settingsManager.dailyCalorieGoal }
        return max(0, settingsManager.dailyCalorieGoal - log.totalCalories)
    }
    
    var isOverCalorieGoal: Bool {
        guard let log = dailyLog else { return false }
        return log.totalCalories > settingsManager.dailyCalorieGoal
    }
}

// MARK: - Food Diary ViewModel
class FoodDiaryViewModel: ObservableObject {
    @Published var selectedDate = Date()
    @Published var dailyLog: DailyLog?
    
    private var dataManager: DataManager
    private var cancellables = Set<AnyCancellable>()
    
    init(dataManager: DataManager) {
        self.dataManager = dataManager
        
        setupBindings()
        updateData()
    }
    
    private func setupBindings() {
        $selectedDate
            .sink { [weak self] _ in
                self?.updateData()
            }
            .store(in: &cancellables)
        
        dataManager.$dailyLogs
            .sink { [weak self] _ in
                self?.updateData()
            }
            .store(in: &cancellables)
    }
    
    private func updateData() {
        dailyLog = dataManager.getLogs(for: selectedDate)
    }
    
    func addMealItem(mealType: MealType, mealItem: MealItem) {
        dataManager.addMealItem(to: selectedDate, mealType: mealType, mealItem: mealItem)
    }
    
    func getMealItems(for mealType: MealType) -> [MealItem] {
        return dailyLog?.mealItems[mealType] ?? []
    }
    
    func getTotalCalories(for mealType: MealType) -> Int {
        return getMealItems(for: mealType).reduce(0) { $0 + $1.totalCalories }
    }
}

// MARK: - Add Food ViewModel
class AddFoodViewModel: ObservableObject {
    @Published var searchText = ""
    @Published var selectedMealType: MealType = .breakfast
    @Published var selectedFood: Food?
    @Published var quantity: Double = 1.0
    @Published var searchResults: [Food] = []
    
    private var dataManager: DataManager
    private var cancellables = Set<AnyCancellable>()
    
    init(dataManager: DataManager) {
        self.dataManager = dataManager
        
        setupBindings()
        updateSearchResults()
    }
    
    private func setupBindings() {
        $searchText
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
            .sink { [weak self] query in
                self?.updateSearchResults()
            }
            .store(in: &cancellables)
    }
    
    private func updateSearchResults() {
        if searchText.isEmpty {
            searchResults = MockFoodDatabase.foods
        } else {
            searchResults = MockFoodDatabase.foods.filter { food in
                food.name.localizedCaseInsensitiveContains(searchText) ||
                (food.brand?.localizedCaseInsensitiveContains(searchText) ?? false)
            }
        }
    }
    
    func selectFood(_ food: Food) {
        selectedFood = food
    }
    
    func addSelectedFood() {
        guard let food = selectedFood else { return }
        
        let mealItem = MealItem(
            food: food,
            quantity: quantity,
            timestamp: Date()
        )
        
        dataManager.addMealItem(to: Date(), mealType: selectedMealType, mealItem: mealItem)
    }
    
    var totalCalories: Int {
        guard let food = selectedFood else { return 0 }
        return Int(Double(food.calories) * quantity)
    }
}

// MARK: - Settings ViewModel
class SettingsViewModel: ObservableObject {
    @Published var dailyCalorieGoal: Int = 2000
    @Published var dailyProteinGoal: Double = 150.0
    @Published var dailyCarbGoal: Double = 250.0
    @Published var dailyFatGoal: Double = 67.0
    @Published var unitSystem: UnitSystem = .metric
    @Published var startDayAt: Int = 5
    @Published var showMacros: Bool = true
    
    private var settingsManager: SettingsManager
    private var cancellables = Set<AnyCancellable>()
    
    init(settingsManager: SettingsManager) {
        self.settingsManager = settingsManager
        loadSettings()
        
        setupBindings()
    }
    
    private func setupBindings() {
        // Sync published properties with settings manager
        $dailyCalorieGoal
            .sink { [weak self] value in
                self?.settingsManager.dailyCalorieGoal = value
            }
            .store(in: &cancellables)
        
        $dailyProteinGoal
            .sink { [weak self] value in
                self?.settingsManager.dailyProteinGoal = value
            }
            .store(in: &cancellables)
        
        $dailyCarbGoal
            .sink { [weak self] value in
                self?.settingsManager.dailyCarbGoal = value
            }
            .store(in: &cancellables)
        
        $dailyFatGoal
            .sink { [weak self] value in
                self?.settingsManager.dailyFatGoal = value
            }
            .store(in: &cancellables)
        
        $unitSystem
            .sink { [weak self] value in
                self?.settingsManager.unitSystem = value
            }
            .store(in: &cancellables)
        
        $startDayAt
            .sink { [weak self] value in
                self?.settingsManager.startDayAt = value
            }
            .store(in: &cancellables)
        
        $showMacros
            .sink { [weak self] value in
                self?.settingsManager.showMacros = value
            }
            .store(in: &cancellables)
        
        // Listen for changes from settings manager
        settingsManager.$dailyCalorieGoal
            .sink { [weak self] value in
                self?.dailyCalorieGoal = value
            }
            .store(in: &cancellables)
        
        settingsManager.$dailyProteinGoal
            .sink { [weak self] value in
                self?.dailyProteinGoal = value
            }
            .store(in: &cancellables)
        
        settingsManager.$dailyCarbGoal
            .sink { [weak self] value in
                self?.dailyCarbGoal = value
            }
            .store(in: &cancellables)
        
        settingsManager.$dailyFatGoal
            .sink { [weak self] value in
                self?.dailyFatGoal = value
            }
            .store(in: &cancellables)
        
        settingsManager.$unitSystem
            .sink { [weak self] value in
                self?.unitSystem = value
            }
            .store(in: &cancellables)
        
        settingsManager.$startDayAt
            .sink { [weak self] value in
                self?.startDayAt = value
            }
            .store(in: &cancellables)
        
        settingsManager.$showMacros
            .sink { [weak self] value in
                self?.showMacros = value
            }
            .store(in: &cancellables)
    }
    
    private func loadSettings() {
        dailyCalorieGoal = settingsManager.dailyCalorieGoal
        dailyProteinGoal = settingsManager.dailyProteinGoal
        dailyCarbGoal = settingsManager.dailyCarbGoal
        dailyFatGoal = settingsManager.dailyFatGoal
        unitSystem = settingsManager.unitSystem
        startDayAt = settingsManager.startDayAt
        showMacros = settingsManager.showMacros
    }
}