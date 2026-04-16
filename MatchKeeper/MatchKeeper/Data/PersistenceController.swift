import CoreData

struct PersistenceController {
    static let shared = PersistenceController()
    
    static var preview: PersistenceController = {
        let controller = PersistenceController(inMemory: true)
        let context = controller.container.viewContext
        
        for i in 0..<5 {
            let match = Match(context: context)
            match.id = UUID()
            match.matchName = "Match \(i + 1)"
            match.platform = DatingPlatform.allCases[i % 3].rawValue
            match.matchTime = Date().addingTimeInterval(-Double(i) * 3600)
            match.expiryTime = Date().addingTimeInterval(Double(24 - i) * 3600)
            match.status = MatchStatus.active.rawValue
            match.createdAt = Date()
            match.updatedAt = Date()
            match.reminderEnabled = true
        }
        
        do {
            try context.save()
        } catch {
            fatalError("Preview data failed to save: \(error)")
        }
        
        return controller
    }()
    
    let container: NSPersistentContainer
    
    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "MatchKeeperModel")
        
        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        } else {
            if let appGroupURL = FileManager.default.containerURL(
                forSecurityApplicationGroupIdentifier: "group.com.matchkeeper"
            ) {
                let storeURL = appGroupURL.appendingPathComponent("MatchKeeperModel.sqlite")
                container.persistentStoreDescriptions.first?.url = storeURL
            }
        }
        
        container.loadPersistentStores { description, error in
            if let error = error {
                fatalError("Core Data store failed to load: \(error.localizedDescription)")
            }
        }
        
        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }
}
