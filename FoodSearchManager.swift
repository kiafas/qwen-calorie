import Foundation

class FoodSearchManager: ObservableObject {
    @Published var searchResults: [Food] = []
    private var allFoods: [Food] = MockFoodDatabase.foods
    
    func search(query: String) {
        if query.isEmpty {
            searchResults = allFoods
        } else {
            searchResults = allFoods.filter { food in
                food.name.localizedCaseInsensitiveContains(query) ||
                (food.brand?.localizedCaseInsensitiveContains(query) ?? false)
            }
        }
    }
    
    // Function to add a new custom food
    func addCustomFood(name: String, calories: Int, protein: Double, carbs: Double, fat: Double, servingSize: String) -> Food {
        let newFood = Food(
            name: name,
            calories: calories,
            protein: protein,
            carbs: carbs,
            fat: fat,
            servingSize: servingSize,
            brand: nil
        )
        allFoods.append(newFood)
        return newFood
    }
}