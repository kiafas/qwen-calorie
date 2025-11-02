import XCTest
@testable import CalorieTracker

class CalorieTrackerTests: XCTestCase {
    
    // MARK: - Data Model Tests
    func testFoodModel() {
        let food = Food(
            name: "Apple",
            calories: 52,
            protein: 0.3,
            carbs: 14,
            fat: 0.2,
            servingSize: "1 medium (182g)",
            brand: nil
        )
        
        XCTAssertEqual(food.name, "Apple")
        XCTAssertEqual(food.calories, 52)
        XCTAssertEqual(food.protein, 0.3)
        XCTAssertEqual(food.carbs, 14)
        XCTAssertEqual(food.fat, 0.2)
        XCTAssertEqual(food.servingSize, "1 medium (182g)")
        XCTAssertNil(food.brand)
        XCTAssertEqual(food.macros, "P: 0.3g | C: 14.0g | F: 0.2g")
    }
    
    func testMealItemModel() {
        let food = Food(
            name: "Banana",
            calories: 89,
            protein: 1.1,
            carbs: 23,
            fat: 0.3,
            servingSize: "1 medium (118g)",
            brand: nil
        )
        
        let mealItem = MealItem(food: food, quantity: 2.0, timestamp: Date())
        
        XCTAssertEqual(mealItem.food.name, "Banana")
        XCTAssertEqual(mealItem.quantity, 2.0)
        XCTAssertEqual(mealItem.totalCalories, 178) // 89 * 2
        XCTAssertEqual(mealItem.totalProtein, 2.2)  // 1.1 * 2
        XCTAssertEqual(mealItem.totalCarbs, 46.0)   // 23 * 2
        XCTAssertEqual(mealItem.totalFat, 0.6)      // 0.3 * 2
    }
    
    func testDailyLogModel() {
        let date = Date()
        var dailyLog = DailyLog(date: date, goalCalories: 2000)
        
        XCTAssertEqual(dailyLog.date, date)
        XCTAssertEqual(dailyLog.goalCalories, 2000)
        XCTAssertEqual(dailyLog.totalCalories, 0)
        XCTAssertEqual(dailyLog.totalProtein, 0)
        XCTAssertEqual(dailyLog.totalCarbs, 0)
        XCTAssertEqual(dailyLog.totalFat, 0)
        
        // Add a meal item
        let food = Food(
            name: "Chicken",
            calories: 165,
            protein: 31,
            carbs: 0,
            fat: 3.6,
            servingSize: "100g",
            brand: nil
        )
        
        let mealItem = MealItem(food: food, quantity: 1.0, timestamp: Date())
        dailyLog.mealItems[.lunch]?.append(mealItem)
        
        XCTAssertEqual(dailyLog.totalCalories, 165)
        XCTAssertEqual(dailyLog.totalProtein, 31)
        XCTAssertEqual(dailyLog.totalCarbs, 0)
        XCTAssertEqual(dailyLog.totalFat, 3.6)
    }
    
    // MARK: - DataManager Tests
    func testAddMealItem() {
        let dataManager = DataManager()
        let food = Food(
            name: "Test Food",
            calories: 100,
            protein: 5,
            carbs: 10,
            fat: 2,
            servingSize: "100g",
            brand: nil
        )
        
        let mealItem = MealItem(food: food, quantity: 1.5, timestamp: Date())
        let testDate = Calendar.current.startOfDay(for: Date())
        
        dataManager.addMealItem(to: testDate, mealType: .breakfast, mealItem: mealItem)
        
        let log = dataManager.getLogs(for: testDate)
        XCTAssertNotNil(log)
        XCTAssertEqual(log?.mealItems[.breakfast]?.count, 1)
        XCTAssertEqual(log?.totalCalories, 150) // 100 * 1.5
    }
    
    func testGetTodaysLog() {
        let dataManager = DataManager()
        let today = Date()
        
        XCTAssertNil(dataManager.getTodaysLog())
        
        let food = Food(
            name: "Test Food",
            calories: 50,
            protein: 2,
            carbs: 5,
            fat: 1,
            servingSize: "50g",
            brand: nil
        )
        
        let mealItem = MealItem(food: food, quantity: 1.0, timestamp: today)
        dataManager.addMealItem(to: today, mealType: .snack, mealItem: mealItem)
        
        let todaysLog = dataManager.getTodaysLog()
        XCTAssertNotNil(todaysLog)
        XCTAssertEqual(todaysLog?.totalCalories, 50)
    }
    
    func testGetLogsForWeek() {
        let dataManager = DataManager()
        let calendar = Calendar.current
        let today = Date()
        let weekStart = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: today))!
        
        let weekLogs = dataManager.getLogsForWeek(from: weekStart)
        XCTAssertEqual(weekLogs.count, 7)
        
        // All should be empty logs with default goal
        for log in weekLogs {
            XCTAssertEqual(log.totalCalories, 0)
            XCTAssertEqual(log.goalCalories, 2000)
        }
    }
    
    // MARK: - SettingsManager Tests
    func testSettingsManagerDefaultValues() {
        let settingsManager = SettingsManager()
        
        XCTAssertEqual(settingsManager.dailyCalorieGoal, 2000)
        XCTAssertEqual(settingsManager.dailyProteinGoal, 150.0)
        XCTAssertEqual(settingsManager.dailyCarbGoal, 250.0)
        XCTAssertEqual(settingsManager.dailyFatGoal, 67.0)
        XCTAssertEqual(settingsManager.unitSystem, .metric)
        XCTAssertEqual(settingsManager.startDayAt, 5)
        XCTAssertTrue(settingsManager.showMacros)
    }
    
    func testSettingsManagerValueUpdate() {
        let settingsManager = SettingsManager()
        
        settingsManager.dailyCalorieGoal = 2500
        XCTAssertEqual(settingsManager.dailyCalorieGoal, 2500)
        
        settingsManager.dailyProteinGoal = 200.0
        XCTAssertEqual(settingsManager.dailyProteinGoal, 200.0)
        
        settingsManager.unitSystem = .imperial
        XCTAssertEqual(settingsManager.unitSystem, .imperial)
        
        settingsManager.showMacros = false
        XCTAssertFalse(settingsManager.showMacros)
    }
    
    // MARK: - Food Search Tests
    func testMockFoodDatabase() {
        let foods = MockFoodDatabase.foods
        
        XCTAssertFalse(foods.isEmpty)
        XCTAssertTrue(foods.count >= 10) // We expect at least 10 sample foods
        
        let apple = foods.first { $0.name == "Apple" }
        XCTAssertNotNil(apple)
        XCTAssertEqual(apple?.calories, 52)
        
        let salmon = foods.first { $0.name == "Salmon" }
        XCTAssertNotNil(salmon)
        XCTAssertEqual(salmon?.protein, 20)
    }
    
    // MARK: - Utility Tests
    func testMealTypeAllCases() {
        let allMealTypes = MealType.allCases
        XCTAssertEqual(allMealTypes.count, 4)
        XCTAssertTrue(allMealTypes.contains(.breakfast))
        XCTAssertTrue(allMealTypes.contains(.lunch))
        XCTAssertTrue(allMealTypes.contains(.dinner))
        XCTAssertTrue(allMealTypes.contains(.snack))
    }
}