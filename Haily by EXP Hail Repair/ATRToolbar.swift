//
//  ATRToolbar.swift
//  Haily by EXP Hail Repair
//
//  Created by Garry Moyer on 3/24/25.
//


import SwiftUI

struct ATRToolbar: ToolbarContent {
    @Binding var selectedVehicle: Vehicle?
    @Binding var isStaffMode: Bool
    
    var body: some ToolbarContent {
        Group {
            // The leading toolbar item for the Vehicle list
            ToolbarItem(placement: .navigationBarLeading) {
                NavigationLink(destination: VehicleListView(selectedVehicle: $selectedVehicle)) {
                    Label("Vehicles", systemImage: "list.bullet")
                }
            }
            
            // The trailing toolbar item for logging out
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Log Out") {
                    // Set isStaffMode to false to log out
                    isStaffMode = false
                }
                .foregroundColor(.red)
            }
        }
    }
}
