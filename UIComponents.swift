import SwiftUI

// MARK: - Enhanced UI Components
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

struct MacroRingView: View {
    let protein: Double
    let carbs: Double
    let fat: Double
    let size: CGFloat
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.gray.opacity(0.2), lineWidth: 20)
            
            // Protein arc
            Circle()
                .trim(from: 0, to: CGFloat(protein) / 100)
                .stroke(Color.orange, style: StrokeStyle(lineWidth: 20, lineCap: .round))
                .rotationEffect(.degrees(-90))
            
            // Carbs arc
            Circle()
                .trim(from: CGFloat(protein) / 100, to: (CGFloat(protein) + CGFloat(carbs)) / 100)
                .stroke(Color.green, style: StrokeStyle(lineWidth: 20, lineCap: .round))
                .rotationEffect(.degrees(-90))
            
            // Fat arc
            Circle()
                .trim(from: (CGFloat(protein) + CGFloat(carbs)) / 100, to: min(1.0, (CGFloat(protein) + CGFloat(carbs) + CGFloat(fat)) / 100))
                .stroke(Color.yellow, style: StrokeStyle(lineWidth: 20, lineCap: .round))
                .rotationEffect(.degrees(-90))
            
            VStack(spacing: 4) {
                Text("Macros")
                    .font(.caption)
                Text("\(Int(protein + carbs + fat))%")
                    .font(.headline)
            }
        }
        .frame(width: size, height: size)
    }
}

struct CustomButtonStyle: ButtonStyle {
    let backgroundColor: Color
    let textColor: Color
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(maxWidth: .infinity)
            .padding()
            .foregroundColor(textColor)
            .background(backgroundColor)
            .cornerRadius(12)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.2), value: configuration.isPressed)
    }
}

// MARK: - Reusable View Components
struct SectionHeaderView: View {
    let title: String
    let subtitle: String?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.headline)
                .fontWeight(.semibold)
            
            if let subtitle = subtitle {
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.horizontal)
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

struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            ProgressCircleView(value: 1200, maxValue: 2000, lineWidth: 10, color: .blue, size: 100)
                .previewLayout(.sizeThatFits)
            
            NutritionCard(
                title: "Calories",
                value: "1250",
                goal: "2000",
                progress: 0.625,
                color: .blue
            )
            .previewLayout(.sizeThatFits)
            
            MacroRingView(protein: 30, carbs: 50, fat: 20, size: 120)
                .previewLayout(.sizeThatFits)
        }
    }
}