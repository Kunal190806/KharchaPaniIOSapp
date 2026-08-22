import Foundation
import SwiftData
import FirebaseFirestore

class FirebaseSyncManager {
    static let shared = FirebaseSyncManager()
    private let db = Firestore.firestore()
    
    // Uploads a trip and all its nested data to Firestore
    func upload(trip: Trip) {
        let tripId = trip.id.uuidString
        let tripData: [String: Any] = [
            "id": tripId,
            "name": trip.name,
            "date": trip.date,
            "joinCode": trip.joinCode
        ]
        
        // Save Trip document
        db.collection("trips").document(tripId).setData(tripData)
        
        // Save Participants
        if let participants = trip.participants {
            for person in participants {
                let personData: [String: Any] = [
                    "id": person.id.uuidString,
                    "name": person.name
                ]
                db.collection("trips").document(tripId).collection("participants").document(person.id.uuidString).setData(personData)
            }
        }
        
        // Save Expenses
        if let expenses = trip.expenses {
            for expense in expenses {
                var expenseData: [String: Any] = [
                    "id": expense.id.uuidString,
                    "title": expense.title,
                    "amount": expense.amount,
                    "date": expense.date,
                    "paidById": expense.paidBy?.id.uuidString ?? "",
                    "splitAmongIds": expense.splitAmong?.map { $0.id.uuidString } ?? []
                ]
                
                if let exactShares = expense.exactShares {
                    var sharesDict: [String: Double] = [:]
                    for (uuid, amount) in exactShares {
                        sharesDict[uuid.uuidString] = amount
                    }
                    expenseData["exactShares"] = sharesDict
                }
                
                db.collection("trips").document(tripId).collection("expenses").document(expense.id.uuidString).setData(expenseData)
            }
        }
    }
    
    // Downloads a trip by join code and inserts it into SwiftData
    func joinTrip(code: String, context: ModelContext) async throws {
        // Find trip document by join code
        let querySnapshot = try await db.collection("trips").whereField("joinCode", isEqualTo: code.uppercased()).getDocuments()
        
        guard let document = querySnapshot.documents.first else {
            throw NSError(domain: "FirebaseSyncManager", code: 404, userInfo: [NSLocalizedDescriptionKey: "Invalid join code."])
        }
        
        let data = document.data()
        let tripIdStr = data["id"] as? String ?? ""
        let tripId = UUID(uuidString: tripIdStr) ?? UUID()
        let name = data["name"] as? String ?? "Unknown Trip"
        
        // Check if we already have this trip locally
        let descriptor = FetchDescriptor<Trip>()
        let localTrips = try context.fetch(descriptor)
        if localTrips.contains(where: { $0.id == tripId }) {
            throw NSError(domain: "FirebaseSyncManager", code: 409, userInfo: [NSLocalizedDescriptionKey: "You are already in this squad."])
        }
        
        let newTrip = Trip(name: name, joinCode: code.uppercased())
        newTrip.id = tripId
        
        if let timestamp = data["date"] as? Timestamp {
            newTrip.date = timestamp.dateValue()
        }
        
        context.insert(newTrip)
        
        // Fetch participants
        let participantsSnapshot = try await db.collection("trips").document(tripIdStr).collection("participants").getDocuments()
        
        var personMap: [String: Person] = [:]
        
        for pDoc in participantsSnapshot.documents {
            let pData = pDoc.data()
            let pIdStr = pData["id"] as? String ?? ""
            let pName = pData["name"] as? String ?? "Unknown"
            
            let person = Person(name: pName)
            person.id = UUID(uuidString: pIdStr) ?? UUID()
            
            newTrip.participants?.append(person)
            personMap[pIdStr] = person
        }
        
        // Fetch expenses
        let expensesSnapshot = try await db.collection("trips").document(tripIdStr).collection("expenses").getDocuments()
        
        for eDoc in expensesSnapshot.documents {
            let eData = eDoc.data()
            let eIdStr = eData["id"] as? String ?? ""
            let eTitle = eData["title"] as? String ?? ""
            let eAmount = eData["amount"] as? Double ?? 0.0
            
            let expense = SharedExpense(title: eTitle, amount: eAmount)
            expense.id = UUID(uuidString: eIdStr) ?? UUID()
            
            if let timestamp = eData["date"] as? Timestamp {
                expense.date = timestamp.dateValue()
            }
            
            if let paidByIdStr = eData["paidById"] as? String {
                expense.paidBy = personMap[paidByIdStr]
            }
            
            if let splitAmongIdsStr = eData["splitAmongIds"] as? [String] {
                expense.splitAmong = splitAmongIdsStr.compactMap { personMap[$0] }
            }
            
            if let exactSharesData = eData["exactShares"] as? [String: Double] {
                var newExactShares: [UUID: Double] = [:]
                for (uuidStr, amt) in exactSharesData {
                    if let uuid = UUID(uuidString: uuidStr) {
                        newExactShares[uuid] = amt
                    }
                }
                expense.exactShares = newExactShares
            }
            
            newTrip.expenses?.append(expense)
        }
        
        try context.save()
    }
}
