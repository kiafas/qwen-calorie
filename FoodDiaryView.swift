import SwiftUI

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

struct FoodDiaryView_Previews: PreviewProvider {
    static var previews: some View {
        FoodDiaryView()
            .environmentObject(DataManager())
    }
}