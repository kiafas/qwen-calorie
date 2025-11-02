import SwiftUI
import Charts
import PlaygroundSupport

// MARK: - Models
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

// MARK: - Settings Manager
class SettingsManager: ObservableObject {
    @Published var dailyCalorieGoal: Int = 2000
    @Published var dailyProteinGoal: Double = 150.0
    @Published var dailyCarbGoal: Double = 250.0
    @Published var dailyFatGoal: Double = 67.0
    @Published var unitSystem: UnitSystem = .metric
    @Published var startDayAt: Int = 5
    @Published var showMacros: Bool = true
}

enum UnitSystem: String {
    case metric = "metric"
    case imperial = "imperial"
}

// MARK: - Data Manager
class DataManager: ObservableObject {
    @Published var dailyLogs: [DailyLog] = []
    
    init() {
        // Initialize with sample data for playground
        let today = Date()
        var dailyLog = DailyLog(date: today, goalCalories: 2000)
        
        // Add sample food entries
        let apple = Food(
            name: "Apple",
            calories: 52,
            protein: 0.3,
            carbs: 14,
            fat: 0.2,
            servingSize: "1 medium (182g)",
            brand: nil
        )
        
        let banana = Food(
            name: "Banana",
            calories: 89,
            protein: 1.1,
            carbs: 23,
            fat: 0.3,
            servingSize: "1 medium (118g)",
            brand: nil
        )
        
        dailyLog.mealItems[.breakfast]?.append(MealItem(food: apple, quantity: 1.0, timestamp: Date()))
        dailyLog.mealItems[.lunch]?.append(MealItem(food: banana, quantity: 1.5, timestamp: Date()))
        
        dailyLogs.append(dailyLog)
    }
    
    func addMealItem(to date: Date, mealType: MealType, mealItem: MealItem) {
        if let index = dailyLogs.firstIndex(where: { Calendar.current.isDate($0.date, inSameDayAs: date) }) {
            dailyLogs[index].mealItems[mealType]?.append(mealItem)
        } else {
            var newLog = DailyLog(date: date, goalCalories: 2000)
            newLog.mealItems[mealType]?.append(mealItem)
            dailyLogs.append(newLog)
        }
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
}

// MARK: - Mock Food Database
struct MockFoodDatabase {
    static let foods = [
        Food(name: "Apple", calories: 52, protein: 0.3, carbs: 14, fat: 0.2, servingSize: "1 medium (182g)", brand: nil),
        Food(name: "Banana", calories: 89, protein: 1.1, carbs: 23, fat: 0.3, servingSize: "1 medium (118g)", brand: nil),
        Food(name: "Chicken Breast", calories: 165, protein: 31, carbs: 0, fat: 3.6, servingSize: "100g", brand: nil),
        Food(name: "Brown Rice", calories: 112, protein: 2.6, carbs: 23, fat: 0.9, servingSize: "100g cooked", brand: nil),
        Food(name: "Broccoli", calories: 34, protein: 2.8, carbs: 7, fat: 0.4, servingSize: "100g", brand: nil),
        Food(name: "Salmon", calories: 208, protein: 20, carbs: 0, fat: 13, servingSize: "100g", brand: nil),
        Food(name: "Avocado", calories: 160, protein: 2, carbs: 9, fat: 15, servingSize: "1 medium (200g)", brand: nil),
        Food(name: "Greek Yogurt", calories: 59, protein: 10, carbs: 3.6, fat: 0.4, servingSize: "100g", brand: nil),
        Food(name: "Almonds", calories: 579, protein: 21, carbs: 22, fat: 50, servingSize: "100g", brand: nil),
        Food(name: "Oatmeal", calories: 68, protein: 2.4, carbs: 12, fat: 1.4, servingSize: "100g cooked", brand: nil),
        Food(name: "Eggs", calories: 155, protein: 13, carbs: 1.1, fat: 11, servingSize: "2 large (68g each)", brand: nil),
        Food(name: "Bread", calories: 265, protein: 9, carbs: 49, fat: 3.2, servingSize: "2 slices (62g)", brand: nil),
        Food(name: "Milk", calories: 42, protein: 3.4, carbs: 5, fat: 1, servingSize: "100ml", brand: nil),
        Food(name: "Beef", calories: 250, protein: 26, carbs: 0, fat: 15, servingSize: "100g cooked", brand: nil),
        Food(name: "Pasta", calories: 131, protein: 5, carbs: 25, fat: 1.1, servingSize: "100g cooked", brand: nil)
    ]
}

// MARK: - UI Components
struct ProgressCircleView: View {
    let value: Double
    let maxValue: Double
    let lineWidth: CGFloat
    let color: Color
    let size: CGFloat
    
    var progress: Double {
        maxValue > 0 ? min(value / maxValue, 1.0) : 0
    }
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.gray.opacity(0.2), lineWidth: lineWidth)
            
            Circle()
                .trim(from: 0, to: progress)
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.8), value: progress)
            
            Text("\(Int(progress * 100))%")
                .font(.caption)
                .fontWeight(.semibold)
        }
        .frame(width: size, height: size)
    }
}

struct NutritionCard: View {
    let title: String
    let value: String
    let goal: String
    let progress: Double
    let color: Color
    
    var body: some View {
        VStack(alignment: .center, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(color)
            
            Text("/\(goal)")
                .font(.caption)
                .foregroundColor(.secondary)
            
            ProgressView(value: progress, total: 1.0)
                .progressViewStyle(LinearProgressViewStyle(tint: color))
                .scaleEffect(x: 1, y: 2, anchor: .center)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .gray.opacity(0.1), radius: 5, x: 0, y: 2)
    }
}

struct NutritionHeaderView: View {
    @EnvironmentObject var dataManager: DataManager
    @EnvironmentObject var settingsManager: SettingsManager
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                if let todayLog = dataManager.getTodaysLog() {
                    Text("\(todayLog.totalCalories)/\(settingsManager.dailyCalorieGoal) CAL")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(todayLog.totalCalories > settingsManager.dailyCalorieGoal ? .red : .primary)
                    
                    Text("toward your daily goal")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            if let todayLog = dataManager.getTodaysLog() {
                let progress = min(Double(todayLog.totalCalories) / Double(settingsManager.dailyCalorieGoal), 1.0)
                ProgressCircleView(
                    value: Double(todayLog.totalCalories),
                    maxValue: Double(settingsManager.dailyCalorieGoal),
                    lineWidth: 8,
                    color: todayLog.totalCalories > settingsManager.dailyCalorieGoal ? .red : .blue,
                    size: 70
                )
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .gray.opacity(0.1), radius: 5, x: 0, y: 2)
    }
}

struct EmptyStateView: View {
    let title: String
    let message: String
    let imageName: String
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: imageName)
                .font(.largeTitle)
                .foregroundColor(.secondary)
            
            VStack(spacing: 8) {
                Text(title)
                    .font(.title2)
                    .fontWeight(.medium)
                
                Text(message)
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.secondary)
            }
        }
        .padding(40)
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Main Views
struct ContentView: View {
    @StateObject private var dataManager = DataManager()
    @StateObject private var settingsManager = SettingsManager()
    @State private var selection = 0
    
    var body: some View {
        TabView(selection: $selection) {
            HomeView()
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("Home")
                }
                .tag(0)
            
            FoodDiaryView()
                .tabItem {
                    Image(systemName: "book.fill")
                    Text("Diary")
                }
                .tag(1)
            
            AddFoodView()
                .tabItem {
                    Image(systemName: "plus.circle.fill")
                    Text("Add")
                }
                .tag(2)
            
            SettingsView()
                .tabItem {
                    Image(systemName: "gearshape.fill")
                    Text("Settings")
                }
                .tag(3)
        }
        .environmentObject(dataManager)
        .environmentObject(settingsManager)
    }
}

struct HomeView: View {
    @EnvironmentObject var dataManager: DataManager
    @EnvironmentObject var settingsManager: SettingsManager
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    // Header with overall progress
                    NutritionHeaderView()
                        .padding(.horizontal)
                    
                    // Macro cards
                    if settingsManager.showMacros {
                        HStack(spacing: 12) {
                            NutritionCard(
                                title: "Protein",
                                value: "\(Int(dataManager.getTodaysLog()?.totalProtein ?? 0))",
                                goal: "\(Int(settingsManager.dailyProteinGoal))",
                                progress: min((dataManager.getTodaysLog()?.totalProtein ?? 0) / settingsManager.dailyProteinGoal, 1.0),
                                color: .orange
                            )
                            
                            NutritionCard(
                                title: "Carbs",
                                value: "\(Int(dataManager.getTodaysLog()?.totalCarbs ?? 0))",
                                goal: "\(Int(settingsManager.dailyCarbGoal))",
                                progress: min((dataManager.getTodaysLog()?.totalCarbs ?? 0) / settingsManager.dailyCarbGoal, 1.0),
                                color: .green
                            )
                        }
                        
                        HStack(spacing: 12) {
                            NutritionCard(
                                title: "Fat",
                                value: "\(Int(dataManager.getTodaysLog()?.totalFat ?? 0))",
                                goal: "\(Int(settingsManager.dailyFatGoal))",
                                progress: min((dataManager.getTodaysLog()?.totalFat ?? 0) / settingsManager.dailyFatGoal, 1.0),
                                color: .yellow
                            )
                            
                            // Show remaining calories card
                            NutritionCard(
                                title: "Remaining",
                                value: "\(max(0, settingsManager.dailyCalorieGoal - (dataManager.getTodaysLog()?.totalCalories ?? 0)))",
                                goal: "Cal",
                                progress: max(0, Double(settingsManager.dailyCalorieGoal - (dataManager.getTodaysLog()?.totalCalories ?? 0))) / Double(settingsManager.dailyCalorieGoal),
                                color: .blue
                            )
                        }
                    }
                    
                    WeeklyChartView()
                        .environmentObject(dataManager)
                        .environmentObject(settingsManager)
                    
                    DetailedProgressView()
                        .environmentObject(dataManager)
                        .environmentObject(settingsManager)
                    
                    RecentFoodsCard()
                }
                .padding(.top)
            }
            .navigationTitle("Calorie Tracker")
        }
    }
}

struct WeeklyChartView: View {
    @EnvironmentObject var dataManager: DataManager
    @EnvironmentObject var settingsManager: SettingsManager
    
    var body: some View {
        VStack(alignment: .leading) {
            Text("Weekly Overview")
                .font(.headline)
                .padding(.horizontal)
            
            if let today = dataManager.dailyLogs.first?.date {
                let calendar = Calendar.current
                let weekStart = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: today))!
                let weekLogs = dataManager.getLogsForWeek(from: weekStart)
                
                Chart(weekLogs) { log in
                    BarMark(
                        x: .value("Day", Calendar.current.shortWeekdaySymbols[Calendar.current.component(.weekday, from: log.date) - 1]),
                        y: .value("Calories", log.totalCalories)
                    )
                    .foregroundStyle(by: .value("Status", log.totalCalories > settingsManager.dailyCalorieGoal ? "Over" : "Under"))
                    .cornerRadius(4)
                }
                .chartForegroundStyleScale([
                    "Over": Color.red.opacity(0.7),
                    "Under": Color.green.opacity(0.7)
                ])
                .chartYAxis(.hidden)
                .frame(height: 200)
                
                HStack {
                    HStack {
                        Rectangle()
                            .fill(Color.green.opacity(0.7))
                            .frame(width: 15, height: 15)
                        Text("Under Goal")
                            .font(.caption)
                    }
                    
                    HStack {
                        Rectangle()
                            .fill(Color.red.opacity(0.7))
                            .frame(width: 15, height: 15)
                        Text("Over Goal")
                            .font(.caption)
                    }
                    
                    Spacer()
                }
                .padding(.horizontal)
            } else {
                Text("No data available")
                    .foregroundColor(.secondary)
                    .frame(height: 200)
            }
        }
        .padding(.vertical)
    }
}

struct DetailedProgressView: View {
    @EnvironmentObject var dataManager: DataManager
    @EnvironmentObject var settingsManager: SettingsManager
    
    var body: some View {
        VStack(alignment: .leading) {
            Text("Today's Progress")
                .font(.headline)
                .padding(.horizontal)
            
            if let todayLog = dataManager.getTodaysLog() {
                VStack(spacing: 10) {
                    ProgressChartView(
                        value: Double(todayLog.totalCalories),
                        maxValue: Double(settingsManager.dailyCalorieGoal),
                        label: "Calories",
                        color: todayLog.totalCalories > settingsManager.dailyCalorieGoal ? .red : .blue
                    )
                    
                    ProgressChartView(
                        value: todayLog.totalProtein,
                        maxValue: settingsManager.dailyProteinGoal,
                        label: "Protein",
                        color: .orange
                    )
                    
                    ProgressChartView(
                        value: todayLog.totalCarbs,
                        maxValue: settingsManager.dailyCarbGoal,
                        label: "Carbs",
                        color: .green
                    )
                    
                    ProgressChartView(
                        value: todayLog.totalFat,
                        maxValue: settingsManager.dailyFatGoal,
                        label: "Fat",
                        color: .yellow
                    )
                }
                .padding(.horizontal)
            } else {
                Text("No entries today")
                    .foregroundColor(.secondary)
                    .padding(.horizontal)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(.vertical)
    }
}

struct ProgressChartView: View {
    let value: Double
    let maxValue: Double
    let label: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Text(label)
                    .font(.subheadline)
                Spacer()
                Text("\(Int(value))/\(Int(maxValue))")
                    .font(.subheadline)
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 5)
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 10)
                    
                    RoundedRectangle(cornerRadius: 5)
                        .fill(color)
                        .frame(width: max(0, geometry.size.width * CGFloat(min(value / maxValue, 1.0))), height: 10)
                }
            }
            .frame(height: 10)
        }
    }
}

struct RecentFoodsCard: View {
    @EnvironmentObject var dataManager: DataManager
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Foods")
                .font(.headline)
                .padding(.horizontal)
            
            if let todayLog = dataManager.getTodaysLog(),
               !todayLog.mealItems.values.flatMap({ $0 }).isEmpty {
                LazyVStack(spacing: 8) {
                    ForEach(todayLog.mealItems.values.flatMap({ $0 }).prefix(5)) { mealItem in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(mealItem.food.name)
                                    .font(.body)
                                    .fontWeight(.medium)
                                Text(mealItem.food.servingSize)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text(mealItem.food.macros)
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            VStack(alignment: .trailing) {
                                Text("\(mealItem.totalCalories) cal")
                                    .font(.body)
                                    .fontWeight(.semibold)
                                Text("x\(mealItem.quantity, specifier: "%.1f")")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding()
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(10)
                    }
                }
            } else {
                EmptyStateView(
                    title: "No Recent Entries",
                    message: "Add your first food item to start tracking your nutrition",
                    imageName: "fork.knife"
                )
            }
        }
        .padding(.horizontal)
    }
}

struct FoodDiaryView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var selectedDate = Date()
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    DatePicker("Select Date", selection: $selectedDate, displayedComponents: .date)
                        .datePickerStyle(GraphicalDatePickerStyle())
                        .padding(.horizontal)
                    
                    ForEach(MealType.allCases, id: \.self) { mealType in
                        MealSection(mealType: mealType, date: selectedDate)
                    }
                }
                .padding()
            }
            .navigationTitle("Food Diary")
        }
    }
}

struct MealSection: View {
    let mealType: MealType
    let date: Date
    @EnvironmentObject var dataManager: DataManager
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(mealType.rawValue)
                    .font(.headline)
                Spacer()
                Text("\(totalCalories) cal")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            if !mealItems.isEmpty {
                ForEach(mealItems) { mealItem in
                    MealItemRow(mealItem: mealItem)
                }
            } else {
                Text("No \(mealType.rawValue.lowercased()) items")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 8)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(10)
    }
    
    private var mealItems: [MealItem] {
        guard let log = dataManager.getLogs(for: date) else { return [] }
        return log.mealItems[mealType] ?? []
    }
    
    private var totalCalories: Int {
        mealItems.reduce(0) { $0 + $1.totalCalories }
    }
}

struct MealItemRow: View {
    let mealItem: MealItem
    
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(mealItem.food.name)
                    .font(.body)
                Text(mealItem.food.servingSize)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing) {
                Text("\(mealItem.totalCalories) cal")
                    .font(.body)
                    .fontWeight(.medium)
                Text(mealItem.food.macros)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

struct AddFoodView: View {
    @EnvironmentObject var dataManager: DataManager
    @Environment(\.presentationMode) var presentationMode
    @State private var searchText = ""
    @State private var selectedMealType: MealType = .breakfast
    @State private var selectedFood: Food?
    @State private var quantity: Double = 1.0
    
    var filteredFoods: [Food] {
        if searchText.isEmpty {
            return MockFoodDatabase.foods
        } else {
            return MockFoodDatabase.foods.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Search Food")) {
                    TextField("Search for food...", text: $searchText)
                }
                
                Section(header: Text("Meal Type")) {
                    Picker("Meal Type", selection: $selectedMealType) {
                        ForEach(MealType.allCases, id: \.self) { mealType in
                            Text(mealType.rawValue).tag(mealType)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }
                
                if let selectedFood = selectedFood {
                    Section(header: Text("Selected Food")) {
                        HStack {
                            VStack(alignment: .leading) {
                                Text(selectedFood.name)
                                    .font(.headline)
                                Text(selectedFood.servingSize)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            Text("\(selectedFood.calories) cal")
                                .font(.headline)
                        }
                        
                        HStack {
                            Text("Quantity:")
                            Spacer()
                            Stepper(value: $quantity, in: 0.1...10.0, step: 0.1) {
                                Text("\(quantity, specifier: "%.1f")")
                            }
                        }
                        
                        HStack {
                            Text("Total Calories:")
                            Spacer()
                            Text("\(Int(Double(selectedFood.calories) * quantity)) cal")
                                .fontWeight(.medium)
                        }
                        
                        Button("Add to Diary") {
                            let mealItem = MealItem(food: selectedFood, quantity: quantity, timestamp: Date())
                            dataManager.addMealItem(to: Date(), mealType: selectedMealType, mealItem: mealItem)
                            // For playground, just reset selection
                            selectedFood = nil
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                }
                
                Section(header: Text("Food Suggestions")) {
                    ForEach(filteredFoods.prefix(10)) { food in
                        Button(action: {
                            selectedFood = food
                        }) {
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(food.name)
                                        .font(.body)
                                    Text(food.servingSize)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                                Text("\(food.calories) cal")
                                    .font(.body)
                            }
                        }
                        .foregroundColor(.primary)
                    }
                }
            }
            .navigationTitle("Add Food")
        }
    }
}

struct SettingsView: View {
    @EnvironmentObject var settingsManager: SettingsManager
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Daily Goals")) {
                    HStack {
                        Text("Calories")
                        Spacer()
                        TextField("Calories", value: $settingsManager.dailyCalorieGoal, formatter: NumberFormatter())
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .frame(width: 100)
                            .multilineTextAlignment(.trailing)
                    }
                    
                    HStack {
                        Text("Protein (g)")
                        Spacer()
                        TextField("Protein", value: $settingsManager.dailyProteinGoal, formatter: NumberFormatter())
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .frame(width: 100)
                            .multilineTextAlignment(.trailing)
                    }
                    
                    HStack {
                        Text("Carbs (g)")
                        Spacer()
                        TextField("Carbs", value: $settingsManager.dailyCarbGoal, formatter: NumberFormatter())
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .frame(width: 100)
                            .multilineTextAlignment(.trailing)
                    }
                    
                    HStack {
                        Text("Fat (g)")
                        Spacer()
                        TextField("Fat", value: $settingsManager.dailyFatGoal, formatter: NumberFormatter())
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .frame(width: 100)
                            .multilineTextAlignment(.trailing)
                    }
                }
                
                Section(header: Text("Preferences")) {
                    Picker("Unit System", selection: $settingsManager.unitSystem) {
                        Text("Metric").tag(UnitSystem.metric)
                        Text("Imperial").tag(UnitSystem.imperial)
                    }
                    
                    Toggle("Show Macros", isOn: $settingsManager.showMacros)
                    
                    VStack(alignment: .leading) {
                        Text("Start Day At")
                        Text("Hour when the day starts (e.g. 5 AM)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Stepper("Start at \(settingsManager.startDayAt) AM", value: $settingsManager.startDayAt, in: 0...12)
                        Spacer()
                        Text("\(settingsManager.startDayAt) AM")
                    }
                }
                
                Section(header: Text("App Information")) {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Version")
                            Spacer()
                            Text("1.0.0")
                                .foregroundColor(.secondary)
                        }
                        
                        HStack {
                            Text("Developer")
                            Spacer()
                            Text("Your Name")
                                .foregroundColor(.secondary)
                        }
                        
                        Button("Rate this App") {
                            print("Rate the app tapped")
                        }
                        
                        Button("Send Feedback") {
                            print("Send feedback tapped")
                        }
                    }
                }
                
                Section {
                    Button("Reset All Data") {
                        print("Reset data tapped")
                    }
                    .foregroundColor(.red)
                }
            }
            .navigationTitle("Settings")
        }
    }
}

// MARK: - App Entry Point for Playground
struct CalorieTrackerAppView: View {
    var body: some View {
        ContentView()
    }
}

// Present the view
PlaygroundPage.current.setLiveView(CalorieTrackerAppView())
PlaygroundPage.current.needsIndefiniteExecution = true