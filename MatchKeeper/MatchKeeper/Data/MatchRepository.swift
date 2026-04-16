import Foundation
import CoreData

protocol MatchRepository {
    func fetchActiveMatches() -> [Match]
    func fetchAllMatches() -> [Match]
    func fetchMatchesByStatus(_ status: MatchStatus) -> [Match]
    func addMatch(platform: DatingPlatform, name: String, matchTime: Date, notes: String?) throws -> Match
    func updateMatchStatus(_ match: Match, status: MatchStatus) throws
    func deleteMatch(_ match: Match) throws
    func save() throws
}

class CoreDataMatchRepository: MatchRepository {
    private let viewContext: NSManagedObjectContext
    
    init(viewContext: NSManagedObjectContext = PersistenceController.shared.container.viewContext) {
        self.viewContext = viewContext
    }
    
    func fetchActiveMatches() -> [Match] {
        let request: NSFetchRequest<Match> = Match.fetchRequest() as! NSFetchRequest<Match>
        request.sortDescriptors = [
            NSSortDescriptor(key: "expiryTime", ascending: true)
        ]
        request.predicate = NSPredicate(format: "status == %@", MatchStatus.active.rawValue)
        
        do {
            return try viewContext.fetch(request)
        } catch {
            return []
        }
    }
    
    func fetchAllMatches() -> [Match] {
        let request: NSFetchRequest<Match> = Match.fetchRequest() as! NSFetchRequest<Match>
        request.sortDescriptors = [
            NSSortDescriptor(key: "updatedAt", ascending: false)
        ]
        
        do {
            return try viewContext.fetch(request)
        } catch {
            return []
        }
    }
    
    func fetchMatchesByStatus(_ status: MatchStatus) -> [Match] {
        let request: NSFetchRequest<Match> = Match.fetchRequest() as! NSFetchRequest<Match>
        request.sortDescriptors = [
            NSSortDescriptor(key: "expiryTime", ascending: true)
        ]
        request.predicate = NSPredicate(format: "status == %@", status.rawValue)
        
        do {
            return try viewContext.fetch(request)
        } catch {
            return []
        }
    }
    
    func addMatch(platform: DatingPlatform, name: String, matchTime: Date, notes: String?) throws -> Match {
        let match = Match(context: viewContext)
        match.id = UUID()
        match.platform = platform.rawValue
        match.matchName = name
        match.matchTime = matchTime
        match.expiryTime = matchTime.addingTimeInterval(platform.matchWindowHours * 3600)
        match.status = MatchStatus.active.rawValue
        match.notes = notes
        match.createdAt = Date()
        match.updatedAt = Date()
        match.reminderEnabled = true
        
        try viewContext.save()
        return match
    }
    
    func updateMatchStatus(_ match: Match, status: MatchStatus) throws {
        match.status = status.rawValue
        match.updatedAt = Date()
        try viewContext.save()
    }
    
    func deleteMatch(_ match: Match) throws {
        viewContext.delete(match)
        try viewContext.save()
    }
    
    func save() throws {
        try viewContext.save()
    }
}
