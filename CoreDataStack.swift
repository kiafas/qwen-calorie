import CoreData
import Foundation

struct CoreDataManager {
    static let shared = CoreDataManager()
    
    let persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "CalorieTrackerModel")
        container.loadPersistentStores { _, error in
            if let error = error {
                fatalError("Failed to load Core Data stack: \(error)")
            }
        }
        return container
    }()
    
    var context: NSManagedObjectContext {
        persistentContainer.viewContext
    }
    
    func saveContext() {
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                print("Error saving context: \(error)")
            }
        }
    }
}

// MARK: - Core Data Models (if needed for Core Data)
/*
// If you prefer Core Data models, you can create NSManagedObject subclasses like:
import CoreData

class CDMealItem: NSManagedObject {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<CDMealItem> {
        return NSFetchRequest<CDMealItem>(entityName: "MealItem")
    }
    
    @NSManaged public var id: UUID?
    @NSManaged public var quantity: Double
    @NSManaged public var timestamp: Date?
    @NSManaged public var foodName: String?
    @NSManaged public var calories: Int16
    @NSManaged public var protein: Double
    @NSManaged public var carbs: Double
    @NSManaged public var fat: Double
    @NSManaged public var servingSize: String?
    @NSManaged public var mealType: String?
    @NSManaged public var date: Date?
}

class CDDailyLog: NSManagedObject {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<CDDailyLog> {
        return NSFetchRequest<CDDailyLog>(entityName: "DailyLog")
    }
    
    @NSManaged public var id: UUID?
    @NSManaged public var date: Date?
    @NSManaged public var goalCalories: Int16
    @NSManaged public var mealItems: NSSet?
}
*/