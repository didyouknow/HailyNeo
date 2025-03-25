import SwiftUI

struct ATRToolbarStaff: ToolbarContent {
    @Binding var selectedVehicle: Vehicle?
    @Binding var isStaffMode: Bool
    
    var body: some ToolbarContent {
        Group {
            ToolbarItem(placement: .navigationBarLeading) {
                NavigationLink(destination: VehicleListView(selectedVehicle: $selectedVehicle)) {
                    Label("Vehicles", systemImage: "list.bullet")
                }
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Log Out") {
                    isStaffMode = false
                }
                .foregroundColor(.red)
            }
        }
    }
}

struct StaffView: View {
    @Binding var isStaffMode: Bool
    @State private var selectedVehicle: Vehicle?

    var body: some View {
        TabView {
            NavigationStack {
                ATRFormView()
                    .navigationBarTitle("ATR Form", displayMode: .inline)
                    .toolbar{
                        ATRToolbar(selectedVehicle: $selectedVehicle, isStaffMode: $isStaffMode)
                    }
            }
            .tabItem {
                Label("ATR", systemImage: "doc.text.magnifyingglass")
            }

            NavigationStack {
                if let selectedVehicle = selectedVehicle {
                    RepairStatusUpdateView(isStaffMode: $isStaffMode, vinSuffix: selectedVehicle.id)
                        .navigationTitle("Update Repairs")
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbar {
                            ATRToolbar(selectedVehicle: $selectedVehicle, isStaffMode: $isStaffMode)
                        }
                } else {
                    Text("Please select a vehicle to update repairs")
                        .foregroundColor(.red)
                        .padding()
                }
            }
            .tabItem {
                Label("Repair Update", systemImage: "square.and.pencil")
            }
        }
        .background(Color.gray.opacity(0.9)) // Apply background color
        .accentColor(.white) // Ensure accent color is white
    }
}
