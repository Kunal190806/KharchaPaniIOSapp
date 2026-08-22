import Foundation
import SwiftData
import SwiftUI

class CSVExportManager {
    static func generateCSV(from transactions: [Transaction]) -> URL? {
        var csvString = "Date,Merchant,Amount,Category,Payment Method,Notes\n"
        
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        
        for transaction in transactions {
            let dateString = formatter.string(from: transaction.date)
            // Escape fields that might contain commas
            let merchant = "\"\(transaction.merchant.replacingOccurrences(of: "\"", with: "\"\""))\""
            let amount = "\(transaction.amount)"
            let categoryName = "\"\(transaction.category?.name ?? "Uncategorized")\""
            let paymentMethod = "\"\(transaction.paymentMethod)\""
            let notes = "\"\(transaction.notes.replacingOccurrences(of: "\"", with: "\"\""))\""
            
            let row = "\(dateString),\(merchant),\(amount),\(categoryName),\(paymentMethod),\(notes)\n"
            csvString.append(row)
        }
        
        let fileName = "KharchaPani_Export_\(Date().timeIntervalSince1970).csv"
        let tempDirectory = FileManager.default.temporaryDirectory
        let fileURL = tempDirectory.appendingPathComponent(fileName)
        
        do {
            try csvString.write(to: fileURL, atomically: true, encoding: .utf8)
            return fileURL
        } catch {
            print("Error creating CSV file: \(error)")
            return nil
        }
    }
}
