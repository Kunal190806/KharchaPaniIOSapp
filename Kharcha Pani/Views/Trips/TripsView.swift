import SwiftUI
import SwiftData

struct TripsView: View {
    @Query(sort: \Trip.date, order: .reverse) private var trips: [Trip]
    @Environment(\.modelContext) private var context
    
    @State private var showingAddTrip = false
    @State private var newTripName = ""
    
    @State private var showingJoinTrip = false
    @State private var joinCode = ""
    @State private var isJoining = false
    @State private var joinError: String?
    @State private var showingError = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color.blue.opacity(0.1), Color.purple.opacity(0.1)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                if trips.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "figure.2")
                            .font(.system(size: 60))
                            .foregroundColor(.secondary)
                        Text("No Squad Splits yet")
                            .font(.title2)
                            .bold()
                        Text("Create a group to start splitting expenses with friends.")
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        
                        Button("Create Squad") {
                            showingAddTrip = true
                        }
                        .buttonStyle(.borderedProminent)
                        .padding(.top)
                    }
                } else {
                    List {
                        ForEach(trips) { trip in
                            NavigationLink(destination: TripDetailView(trip: trip)) {
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(trip.name)
                                        .font(.headline)
                                    Text("\(trip.participants?.count ?? 0) friends • \(trip.expenses?.count ?? 0) expenses")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }
                                .padding(.vertical, 4)
                            }
                        }
                        .onDelete(perform: deleteTrips)
                        .listRowBackground(Color.clear)
                    }
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("Squad Splits")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Menu {
                        Button(action: { showingAddTrip = true }) {
                            Label("Create Squad", systemImage: "plus")
                        }
                        Button(action: { showingJoinTrip = true }) {
                            Label("Join via Code", systemImage: "person.2.badge.key")
                        }
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .alert("New Squad", isPresented: $showingAddTrip) {
                TextField("Squad Name", text: $newTripName)
                Button("Cancel", role: .cancel) { newTripName = "" }
                Button("Create") {
                    let newTrip = Trip(name: newTripName)
                    context.insert(newTrip)
                    try? context.save()
                    
                    // Upload to Firebase
                    FirebaseSyncManager.shared.upload(trip: newTrip)
                    
                    newTripName = ""
                }
                .disabled(newTripName.isEmpty)
            }
            .alert("Join Squad", isPresented: $showingJoinTrip) {
                TextField("6-Digit Join Code", text: $joinCode)
                    .textInputAutocapitalization(.characters)
                Button("Cancel", role: .cancel) { joinCode = "" }
                Button("Join") {
                    Task {
                        isJoining = true
                        do {
                            try await FirebaseSyncManager.shared.joinTrip(code: joinCode, context: context)
                            joinError = nil
                        } catch {
                            joinError = error.localizedDescription
                            showingError = true
                        }
                        isJoining = false
                        joinCode = ""
                    }
                }
                .disabled(joinCode.isEmpty || isJoining)
            }
            .alert("Error", isPresented: $showingError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(joinError ?? "An unknown error occurred.")
            }
        }
    }
    
    private func deleteTrips(offsets: IndexSet) {
        for index in offsets {
            context.delete(trips[index])
        }
        try? context.save()
    }
}

#Preview {
    TripsView()
}
