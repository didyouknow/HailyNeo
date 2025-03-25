//
//  VehicleListView.swift
//  Haily by EXP Hail Repair
//
//  Created by Garry Moyer on 3/24/25.
//

import SwiftUI
import FirebaseFirestore

struct Vehicle: Identifiable {
    var id: String // VIN suffix
    var stage: String
    var notes: String
}

struct VehicleRow: View {
    let vehicle: Vehicle
    var body: some View {
        NavigationLink(destination: RepairStatusUpdateView(isStaffMode: .constant(true))) {
            VStack(alignment: .leading) {
                Text("VIN: \(vehicle.id)")
                    .font(.headline)
                Text("Stage: \(vehicle.stage)")
                    .font(.subheadline)
                Text("Notes: \(vehicle.notes)")
                    .font(.footnote)
                    .lineLimit(2)
            }
        }
    }
}

struct VehicleListView: View {
    @Binding var selectedVehicle: Vehicle?
    @State private var vehicles: [Vehicle] = []
    @State private var isLoading = true
    let db = Firestore.firestore()

    var body: some View {
        NavigationView {
            List {
                if isLoading {
                    ProgressView("Loading...")
                } else {
                    ForEach(vehicles) { vehicle in
                        VehicleRow(vehicle: vehicle)
                    }
                    .onDelete(perform: deleteVehicle)
                }
            }
            .navigationTitle("Vehicles")
            .toolbar {
                EditButton()
            }
            .onAppear(perform: fetchVehicles)
            .refreshable {
                fetchVehicles()
            }
        }
    }

    func fetchVehicles() {
        isLoading = true
        db.collection("repairs").getDocuments { snapshot, error in
            if let error = error {
                print("❌ Error fetching vehicles: \(error.localizedDescription)")
                isLoading = false
                return
            }

            vehicles = snapshot?.documents.compactMap { doc in
                let data = doc.data()
                let id = doc.documentID
                let stage = data["stage"] as? String ?? "Unknown"
                let notes = data["notes"] as? String ?? "No notes available"
                return Vehicle(id: id, stage: stage, notes: notes)
            } ?? []

            isLoading = false
        }
    }

    func deleteVehicle(at offsets: IndexSet) {
        offsets.forEach { index in
            let vehicle = vehicles[index]
            db.collection("repairs").document(vehicle.id).delete { error in
                if let error = error {
                    print("❌ Error deleting vehicle: \(error.localizedDescription)")
                } else {
                    print("✅ Vehicle deleted: \(vehicle.id)")
                    vehicles.remove(at: index)
                }
            }
        }
    }
}

struct RepairStatusUpdateView: View {
    @Binding var isStaffMode: Bool

    var body: some View {
        Text("Repair Status Update View")
    }
}
