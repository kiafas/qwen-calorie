import SwiftUI
import Charts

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

struct MacroDistributionView: View {
    let totalProtein: Double
    let totalCarbs: Double
    let totalFat: Double
    
    var body: some View {
        VStack(alignment: .leading) {
            Text("Macro Distribution")
                .font(.headline)
                .padding(.horizontal)
            
            HStack {
                // Protein
                VStack {
                    Text("\(Int(totalProtein))g")
                        .font(.headline)
                    Text("Protein")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                
                // Carbs
                VStack {
                    Text("\(Int(totalCarbs))g")
                        .font(.headline)
                    Text("Carbs")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                
                // Fat
                VStack {
                    Text("\(Int(totalFat))g")
                        .font(.headline)
                    Text("Fat")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.horizontal)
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

struct ChartView_Previews: PreviewProvider {
    static var previews: some View {
        VStack {
            WeeklyChartView()
            DetailedProgressView()
                .environmentObject(DataManager())
                .environmentObject(SettingsManager())
        }
    }
}