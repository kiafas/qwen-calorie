import SwiftUI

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
                            presentationMode.wrappedValue.dismiss()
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

struct AddFoodView_Previews: PreviewProvider {
    static var previews: some View {
        AddFoodView()
            .environmentObject(DataManager())
    }
}