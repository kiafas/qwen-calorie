import Foundation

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