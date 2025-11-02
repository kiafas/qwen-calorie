import SwiftUI
import Charts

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

struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        HomeView()
            .environmentObject(DataManager())
            .environmentObject(SettingsManager())
    }
}