import Foundation

struct Debt: Identifiable {
    var id = UUID()
    var debtor: Person
    var creditor: Person
    var amount: Double
}

class SettlementEngine {
    
    /// Calculates the optimal settlements (who owes whom) for a given trip.
    static func calculateSettlements(for trip: Trip) -> [Debt] {
        guard let expenses = trip.expenses, let participants = trip.participants else { return [] }
        
        // 1. Calculate net balances for each person
        // Positive balance means they are owed money (Creditor)
        // Negative balance means they owe money (Debtor)
        var balances: [UUID: Double] = [:]
        
        // Initialize balances
        for person in participants {
            balances[person.id] = 0.0
        }
        
        for expense in expenses {
            guard let paidBy = expense.paidBy, let splitAmong = expense.splitAmong, !splitAmong.isEmpty else { continue }
            
            // The person who paid gets a positive credit for the full amount
            balances[paidBy.id, default: 0.0] += expense.amount
            
            // Everyone involved in the split gets a negative debit for their share
            if let exactShares = expense.exactShares, !exactShares.isEmpty {
                // Custom split
                for (personId, amount) in exactShares {
                    balances[personId, default: 0.0] -= amount
                }
            } else {
                // Equal split
                let share = expense.amount / Double(splitAmong.count)
                for person in splitAmong {
                    balances[person.id, default: 0.0] -= share
                }
            }
        }
        
        //  2. Separate into debtors and creditors
        var debtors: [(Person, Double)] = []
        var creditors: [(Person, Double)] = []
        
        for person in participants {
            let balance = balances[person.id, default: 0.0]
            if balance < -0.01 { // Using 0.01 to avoid floating point precision issues
                debtors.append((person, -balance)) // Store absolute amount they owe
            } else if balance > 0.01 {
                creditors.append((person, balance))
            }
        }
        
        // Sort by amount descending to optimize transactions
        debtors.sort { $0.1 > $1.1 }
        creditors.sort { $0.1 > $1.1 }
        
        var settlements: [Debt] = []
        
        var i = 0 // debtor index
        var j = 0 // creditor index
        
        // 3. Match debtors to creditors
        while i < debtors.count && j < creditors.count {
            let debtor = debtors[i].0
            let debtorAmount = debtors[i].1
            
            let creditor = creditors[j].0
            let creditorAmount = creditors[j].1
            
            let settlementAmount = min(debtorAmount, creditorAmount)
            
            if settlementAmount > 0.01 {
                settlements.append(Debt(debtor: debtor, creditor: creditor, amount: settlementAmount))
            }
            
            // Update remaining amounts
            debtors[i].1 -= settlementAmount
            creditors[j].1 -= settlementAmount
            
            // Move pointers if balance is settled
            if debtors[i].1 < 0.01 {
                i += 1
            }
            if creditors[j].1 < 0.01 {
                j += 1
            }
        }
        
        return settlements
    }
}
