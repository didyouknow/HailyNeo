import SwiftUI
import MessageUI
import Contacts
import MapKit
import UIKit
import PhotosUI // Required for ImagePicker support
import FirebaseFirestore
import FirebaseCore


struct ContentView: View {
    @AppStorage("isStaffMode") var isStaffMode: Bool = false
    @State private var showSplash = true
    
    var body: some View {
        ZStack {
            if showSplash {
                SplashScreenView()
                    .transition(.opacity) // Smooth fade-out transition
                    .zIndex(1) // Ensure it overlays the main content
            } else {
                MainTabView()
                    .transition(.opacity) // Smooth fade-in transition
            }
        }
        .onAppear {
            isStaffMode = false // ✅ Force public view on app launch
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) { // Reduced delay for splash screen
                withAnimation {
                    showSplash = false
                }
            }
        }
    }

}
struct RepairStatusView: View {
    @State private var vinSuffix: String = ""
    @State private var selectedStage: String = ""
    @State private var hasPartsRepair: Bool = false
    @State private var technicianNotes: String = ""
    @State private var vehicleFound = false
    @State private var showAlert = false
    @State private var alertMessage = ""

    var stages: [String] {
        var base = [
            "Waiting for Approval",
            "Repairs Started"
        ]
        if hasPartsRepair {
            base.append("Parts Repair")
        }
        base.append(contentsOf: ["Almost Finished", "Finished"])
        return base
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                if !vehicleFound {
                    Text("View Repair Status")
                        .font(.title2)
                        .fontWeight(.bold)
                        .padding(.top, 20)

                    TextField("Enter Last 6 of VIN", text: $vinSuffix)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .padding()

                    Button("Lookup") {
                        let cleanedVIN = vinSuffix.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
                        guard cleanedVIN.count == 6 else {
                            self.alertMessage = "Please enter exactly 6 valid characters (no spaces or symbols)."
                            self.showAlert = true
                            return
                        }
                        
                        let db = Firestore.firestore()
                        let docRef = db.collection("repairs").document(cleanedVIN)
                        
                        docRef.getDocument { document, error in
                            if let error = error {
                                print("❌ Firestore error: \(error.localizedDescription)")
                                self.alertMessage = "Error connecting to database. Please try again later."
                                self.showAlert = true
                                return
                            }
                            
                            if let document = document, document.exists {
                                let data = document.data()
                                self.selectedStage = data?["stage"] as? String ?? ""
                                self.hasPartsRepair = data?["hasPartsRepair"] as? Bool ?? false
                                self.technicianNotes = data?["notes"] as? String ?? ""
                                self.vehicleFound = true
                            } else {
                                self.alertMessage = "Vehicle not found in database. Please double-check your VIN or try again later."
                                self.showAlert = true
                            }
                        }
                    }
                    .padding()
                    .background(Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                } else {
                    Text("Repair Progress")
                        .font(.title2)
                        .fontWeight(.bold)
                        .padding(.top, 20)

                    StepperView(stages: stages, currentStage: stages.firstIndex(of: selectedStage) ?? 0)
                        .frame(minHeight: 50)

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Technician Notes:")
                            .font(.headline)
                        Text(technicianNotes)
                            .padding()
                            .background(Color.gray.opacity(0.2))
                            .cornerRadius(8)
                    }
                    .padding()

                    Button("Log Out") {
                        self.vehicleFound = false
                        self.vinSuffix = ""
                        self.selectedStage = ""
                        self.technicianNotes = ""
                        self.hasPartsRepair = false
                    }
                    .foregroundColor(.red)
                    .padding(.top)
                }
            }
            .padding()
        }
        .background(Color.gray.opacity(0.9))
        .alert(isPresented: $showAlert) {
            Alert(title: Text("Status"), message: Text(alertMessage), dismissButton: .default(Text("OK")))
        }
    }
}
struct StepperView: View {
    let stages: [String]
    let currentStage: Int

    var body: some View {
        VStack(alignment: .leading) {
            ForEach(stages.indices, id: \.self) { index in
                HStack {
                    Circle()
                        .fill(index <= currentStage ? Color.green : Color.gray)
                        .frame(width: 12, height: 12)

                    Text(stages[index])
                        .foregroundColor(index <= currentStage ? .green : .gray)
                }
                .padding(.vertical, 4)
            }
        }
        .padding(.horizontal)
    }
}

// New: SplashScreenView for welcome screen
struct SplashScreenView: View {
    var body: some View {
        ZStack {
            Color.black.edgesIgnoringSafeArea(.all) // Full-screen background
            Text("Welcome")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .opacity(0.9)
        }
    }
}

func isFirebaseInitialized() -> Bool {
    return FirebaseApp.app() != nil
}

// New: MainTabView wraps the main TabView content
struct MainTabView: View {
    @AppStorage("isStaffMode") var isStaffMode: Bool = false
    var body: some View {
        if isStaffMode && isFirebaseInitialized() {
            StaffView(isStaffMode: $isStaffMode)
        } else {
            TabView {
                FlyerView()
                    .tabItem {
                        Label("Flyer", systemImage: "doc.text.fill")
                    }

                BookingView()
                    .tabItem {
                        Label("Booking", systemImage: "calendar")
                    }

                RepairStatusView()
                    .tabItem {
                        Label("Repair Status", systemImage: "wrench.and.screwdriver")
                    }
            }
            .background(Color.gray.opacity(0.9))
            .accentColor(.white)
        }
    }
}
struct FlyerView: View {
    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                Image("logo")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 100)
                    .padding(.top, 20)
                VStack(spacing: 20) {
                    Text("EXP Hail Repair - Your Trusted Hail Damage Solution!")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .padding(.top, 10) // Increased padding to push below the Dynamic Island

                    Text("Key Benefits:")
                        .font(.headline)
                        .foregroundColor(.white)

                    VStack(alignment: .leading, spacing: 15) { // Increase spacing from 10 to 15
                        Text("🚗 Expert Hail Damage Repair – We specialize in restoring your vehicle's original condition.")
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .lineLimit(nil) // Allows wrapping
                            .fixedSize(horizontal: false, vertical: true)
                        Text("🚘 Free Pick-Up & Drop-Off – We handle the logistics, so you don’t have to.")
                            .foregroundColor(.white)
                            .lineLimit(nil)
                            .fixedSize(horizontal: false, vertical: true)
                        Text("💰 Deductible Assistance Up to $1,000 – Get your car fixed without breaking the bank.")
                            .foregroundColor(.white)
                            .lineLimit(nil)
                            .fixedSize(horizontal: false, vertical: true)
                        Text("REALMENTE!")
                            .font(.footnote)
                            .foregroundColor(.white.opacity(0.2))
                            .lineLimit(nil)
                            .fixedSize(horizontal: false, vertical: true)
                        Text("🛠 Lifetime Warranty on Repairs – Our work is backed for life, giving you peace of mind.")
                            .foregroundColor(.white)
                            .lineLimit(nil)
                            .fixedSize(horizontal: false, vertical: true)
                        Text("📜 All Insurance Companies Accepted – Hassle-free claim processing with all major insurers.")
                            .foregroundColor(.white)
                            .lineLimit(nil)
                            .fixedSize(horizontal: false, vertical: true)
                        Text("🚗 Rental Assistance Available – Keep moving while your car gets repaired.")
                            .foregroundColor(.white)
                            .lineLimit(nil)
                            .fixedSize(horizontal: false, vertical: true)
                        Text("🔧 Comprehensive Auto Care – We also offer headlight restoration, carpet shampoo, and exterior detailing.")
                            .foregroundColor(.white)
                            .lineLimit(nil)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .font(.headline)
                    .padding()
                    .background(Color.gray.opacity(0.7)) // Dark grey background
                    .cornerRadius(10)
                    .shadow(radius: 5)
                    .frame(maxWidth: .infinity, alignment: .leading)

                    Text("📍 Local to Denver and Colorado Springs!")
                        .font(.headline)
                        .foregroundColor(.white)

                    Link("📞 Call Igor: +1 (983) 777-0881", destination: URL(string: "tel://19837770881")!)
                        .font(.headline)
                        .foregroundColor(.white) // Change from blue to white for better readability
                        .padding(.horizontal, 20) // Fix text cutting off on the right side
                    
                    Text("📍 6045 E 76th Ave Unit 8, Denver, CO 80022")
                        .font(.headline)
                        .foregroundColor(.white)

                    MapView()

                    Text("🔥 Act Now – Don't Risk Further Damage! Even minor damage, such as a small fender bender, could contribute to a total loss. Don't wait—secure your free evaluation today!")
                        .font(.headline)
                        .foregroundColor(.red) // Urgent call to action
                        .lineLimit(nil)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.bottom, 140) // Increased bottom padding

                    Text("🌍 Website: EXPhailRepair.com")
                        .foregroundColor(.white)
                        .font(.headline)
                        .padding(.bottom, 40)
            
            VStack {
                DirectionsView()
                    .padding(.top, 20)
            }

                    Spacer()
                }
                .frame(maxHeight: .infinity, alignment: .top)
                .padding(.top, 40) // Prevent overlap with Dynamic Island
                .padding()
            }
            //.scrollIndicators(.hidden)
        }
        .background(Color.gray.opacity(0.9)) // Ensures full-screen dark gray
    }
}

struct MapView: View {
    @State private var cameraPosition = MapCameraPosition.region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 39.8298, longitude: -104.8928),
            span: MKCoordinateSpan(latitudeDelta: 0.1, longitudeDelta: 0.1)
        )
    )

    var body: some View {
        Map(position: $cameraPosition)
            .allowsHitTesting(false)
            .frame(height: 200)
            .cornerRadius(10)
            .padding()
    }
}


// New DirectionsView for navigation options
struct DirectionsView: View {
    var body: some View {
        VStack {
            Spacer()
            
            Button(action: {
                let appleMapsURL = URL(string: "http://maps.apple.com/?daddr=6045+E+76th+Ave+Unit+8,+Denver,+CO+80022")!
                let googleMapsURL = URL(string: "https://www.google.com/maps/dir/?api=1&destination=6045+E+76th+Ave+Unit+8,+Denver,+CO+80022")!
                
                let actionSheet = UIAlertController(title: "Open Directions", message: "Choose an app", preferredStyle: .actionSheet)
                actionSheet.addAction(UIAlertAction(title: "Apple Maps", style: .default, handler: { _ in
                    UIApplication.shared.open(appleMapsURL)
                }))
                actionSheet.addAction(UIAlertAction(title: "Google Maps", style: .default, handler: { _ in
                    UIApplication.shared.open(googleMapsURL)
                }))
                actionSheet.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: nil))
                
                if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                   let rootViewController = scene.windows.first?.rootViewController {
                    if let popoverController = actionSheet.popoverPresentationController {
                        popoverController.sourceView = rootViewController.view
                        popoverController.sourceRect = CGRect(x: rootViewController.view.bounds.midX,
                                                              y: rootViewController.view.bounds.maxY,
                                                              width: 0, height: 0)
                        popoverController.permittedArrowDirections = []
                    }
                    rootViewController.present(actionSheet, animated: true, completion: nil)
                }
            }) {
                Text("📍 Get Directions")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.blue)
                    .cornerRadius(10)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 40) // Ensure button is visible properly
            
            Spacer()
        }
    }
}

// New: ImagePicker for selecting images

struct ImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?

    class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        var parent: ImagePicker

        init(parent: ImagePicker) {
            self.parent = parent
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let uiImage = info[.originalImage] as? UIImage {
                parent.image = uiImage
            }
            picker.dismiss(animated: true)
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .photoLibrary
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
}

// New: MailView for sending emails

struct MailView: UIViewControllerRepresentable {
    @Binding var result: Bool
    var name: String
    var phone: String
    var email: String
    var claimNumber: String
    var deductibleAmount: String
    var comments: String
    var location: String
    var selectedImages: [UIImage]
    var insuranceCard: UIImage?
    var vCardData: Data?

    class Coordinator: NSObject, MFMailComposeViewControllerDelegate {
        var parent: MailView

        init(_ parent: MailView) {
            self.parent = parent
        }

        func mailComposeController(_ controller: MFMailComposeViewController, didFinishWith result: MFMailComposeResult, error: Error?) {
            if let error = error {
                print("❌ Error sending mail: \(error.localizedDescription)")
            } else {
                print("✅ Mail sent successfully")
                if result == .sent {
                    DispatchQueue.main.async {
                        self.parent.askToSaveContact() // ✅ Ensure it's called on the parent
                    }
                }
            }
            controller.dismiss(animated: true)
            parent.result = false
        }
    }

    func makeCoordinator() -> Coordinator {
        return Coordinator(self)
    }

    func makeUIViewController(context: Context) -> MFMailComposeViewController {
        guard MFMailComposeViewController.canSendMail() else {
            print("❌ Cannot send email. Ensure Mail is configured on this device.")
            return MFMailComposeViewController() // Prevent crashes
        }

        let vc = MFMailComposeViewController()
        vc.mailComposeDelegate = context.coordinator
        vc.setToRecipients(["exphailrepair@gmail.com","info@exphailrepair.com"])
        vc.setSubject("Hail Repair Appointment Booking")

        let body = """
        Full Name: \(name)
        Phone: \(phone)
        Email: \(email)
        Claim Number: \(claimNumber)
        Deductible Amount: \(deductibleAmount)
        Location: \(location)
        Comments: \(comments)
        """
        vc.setMessageBody(body, isHTML: false)

        if let vCardData = vCardData {
            vc.addAttachmentData(vCardData, mimeType: "text/vcard", fileName: "contact.vcf")
            print("📎 vCard attached to email")
        }

        if !selectedImages.isEmpty {
            for (index, image) in selectedImages.enumerated() {
                if let imageData = image.jpegData(compressionQuality: 0.6) {
                    vc.addAttachmentData(imageData, mimeType: "image/jpeg", fileName: "hail_damage_\(index + 1).jpg")
                }
            }
        }

        if let insuranceCard = insuranceCard, let cardData = insuranceCard.jpegData(compressionQuality: 0.6) {
            vc.addAttachmentData(cardData, mimeType: "image/jpeg", fileName: "insurance_card.jpg")
        }
 
        // Attach customer CSV
        if let csvData = generateCustomerCSV() {
            vc.addAttachmentData(csvData, mimeType: "text/csv", fileName: "customer_info.csv")
            print("📎 CSV attached")
        }
 
        return vc
    }

    func updateUIViewController(_ uiViewController: MFMailComposeViewController, context: Context) {
        // No updates needed
    }
    func askToSaveContact() {
        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootViewController = scene.windows.first?.rootViewController else {
            return
        }
        let alert = UIAlertController(title: "Save Contact?", message: "Would you like to save EXP Hail Repair's contact info?", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Yes", style: .default, handler: { _ in
            self.saveEXPContact()
        }))
        alert.addAction(UIAlertAction(title: "No", style: .cancel, handler: nil))
        DispatchQueue.main.async {
            rootViewController.present(alert, animated: true)
        }
    }
    func saveEXPContact() {
        let contact = CNMutableContact()
        contact.organizationName = "EXP Hail Repair"
        contact.phoneNumbers = [CNLabeledValue(label: CNLabelPhoneNumberMain, value: CNPhoneNumber(stringValue: "+1 (983) 777-0881"))]
        contact.emailAddresses = [
            CNLabeledValue(label: CNLabelWork, value: NSString(string: "info@exphailrepair.com")),
            CNLabeledValue(label: CNLabelWork, value: NSString(string: "exphailrepair@gmail.com"))
        ]
        let store = CNContactStore()
        store.requestAccess(for: .contacts) { granted, error in
            DispatchQueue.main.async {
                if granted {
                    let saveRequest = CNSaveRequest()
                    saveRequest.add(contact, toContainerWithIdentifier: nil)
                    do {
                        try store.execute(saveRequest)
                        print("✅ Contact saved successfully")
                    } catch {
                        print("❌ Error saving contact: \(error.localizedDescription)")
                    }
                } else {
                    print("❌ Access denied for saving contacts")
                }
            }
        }
    }
    
    // 📌 Function to generate a CSV file for customer contact details
    private func generateCustomerCSV() -> Data? {
        let csvHeader = "Full Name,Phone,Email,Claim Number,Deductible Amount,Location,Comments\n"
        let csvRow = "\"\(name)\",\"\(phone)\",\"\(email)\",\"\(claimNumber)\",\"\(deductibleAmount)\",\"\(location)\",\"\(comments)\"\n"
        let csvString = csvHeader + csvRow
        return csvString.data(using: .utf8)
    }
}
// ✅ BookingView (Standalone)
struct BookingView: View {
    @AppStorage("isStaffMode") var isStaffMode: Bool = false
    @State private var name: String = ""
    @State private var phone: String = ""
    @State private var email: String = ""
    @State private var claimNumber: String = ""
    @State private var deductibleAmount: String = ""
    @State private var comments: String = ""
    @State private var selectedLocation: String = "Colorado Springs"
    @State private var customLocation: String = ""
    @FocusState private var isInputActive: Bool
    @State private var isImagePickerPresented = false
    @State private var isInsuranceCardPickerPresented = false
    @State private var selectedImages: [UIImage] = []
    @State private var selectedInsuranceCard: UIImage?
    @State private var showConfirmation = false
    @State private var showMailComposer = false
    @State private var vCardData: Data?
    @State private var showErrorAlert = false
    @State private var showStaffLogin = false
    @State private var staffPin = ""
    @State private var navigateToATR = false
    
    private var bookingTextFields: some View {
        Group {
            TextField("Full Name", text: $name)
                        .textContentType(.name)
                        .focused($isInputActive)

                    TextField("Phone Number", text: $phone)
                        .keyboardType(.phonePad)
                        .textContentType(.telephoneNumber)
                        .focused($isInputActive)

                    TextField("Email (Optional)", text: $email)
                        .keyboardType(.emailAddress)
                        .textContentType(.emailAddress)
                        .focused($isInputActive)

                    TextField("Claim Number (Optional)", text: $claimNumber)
                        .textContentType(.none)
                        .focused($isInputActive)

                    TextField("Deductible Amount (Optional)", text: $deductibleAmount)
                        .keyboardType(.decimalPad)
                        .textContentType(.none)
                        .focused($isInputActive)

                    TextField("Comments/Message", text: $comments)
                        .textContentType(.none)
                        .focused($isInputActive)
        }
        .textFieldStyle(RoundedBorderTextFieldStyle())
        .padding()
        .background(Color.gray.opacity(0.5))
        .cornerRadius(10)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 15) {
                    Spacer().frame(height: 20)
 
                    Text("Book Your Hail Repair Appointment")
                        .font(.title2)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.center)
                        .foregroundColor(.white)
 
                    Picker("Select Location", selection: $selectedLocation) {
                        Text("Colorado Springs").tag("Colorado Springs")
                        Text("Denver").tag("Denver")
                        Text("Other").tag("Other")
                    }
                    .pickerStyle(MenuPickerStyle())
                    .padding()
                    .background(Color.gray.opacity(0.5))
                    .cornerRadius(10)
 
                    // Show text field if "Other" is selected
                    if selectedLocation == "Other" {
                        TextField("Enter Your Location", text: $customLocation)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .textContentType(.fullStreetAddress) // Enables autofill for addresses
                            .padding()
                            .background(Color.gray.opacity(0.5))
                            .cornerRadius(10)
                    }
 
                    bookingTextFields
 
                    Button(action: {
                        isImagePickerPresented = true
                    }) {
                        Text("Upload Hail Damage Photos (Up to 10)")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.gray.opacity(0.7))
                            .cornerRadius(10)
                    }
                    .sheet(isPresented: $isImagePickerPresented) {
                        MultiImagePicker(images: $selectedImages, maxSelection: 10)
                    }
 
                    Button(action: {
                        isInsuranceCardPickerPresented.toggle()
                    }) {
                        HStack {
                            Image(systemName: "camera.fill")
                            Text("Upload Insurance Card")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.gray.opacity(0.7))
                        .cornerRadius(10)
                    }
                    .sheet(isPresented: $isInsuranceCardPickerPresented) {
                        ImagePicker(image: $selectedInsuranceCard)
                    }
 
                    Button(action: {
                        vCardData = generateVCard(name: name, phone: phone, email: email)
 
                    if MFMailComposeViewController.canSendMail() {
                        showMailComposer = true
                    } else {
                        let alert = UIAlertController(title: "Mail Not Configured", message: "Please set up an email account in the Mail app to send appointment info.", preferredStyle: .alert)
                        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
                        
                        if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                           let rootViewController = scene.windows.first?.rootViewController {
                            rootViewController.present(alert, animated: true)
                        }
                    }
                    }) {
                        Text("Confirm Appointment")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.red)
                            .cornerRadius(10)
                    }
                    .alert(isPresented: $showErrorAlert) {
                        Alert(title: Text("Error"),
                              message: Text("Cannot send email. Please configure the Mail app on this device."),
                              dismissButton: .default(Text("OK")))
                    }
                    .sheet(isPresented: $showMailComposer, onDismiss: {
                        // Only show confirmation AFTER email is sent
                        showConfirmation = true
                    }) {
                        MailView(result: $showMailComposer, name: name, phone: phone, email: email,
                                 claimNumber: claimNumber, deductibleAmount: deductibleAmount,
                                 comments: comments, location: selectedLocation,
                                 selectedImages: selectedImages, insuranceCard: selectedInsuranceCard,
                                 vCardData: vCardData)
                    }
                    .alert(isPresented: $showConfirmation) {
                        Alert(title: Text("Appointment Confirmed"),
                              message: Text("Your appointment has been scheduled."),
                              dismissButton: .default(Text("OK")))
                    }
                    .padding(.top, 10)
 
                    Button("Staff Login") {
                        showStaffLogin = true
                    }
                    .font(.subheadline)
                    .foregroundColor(.white)
                    .padding(.top, 10)
                    .sheet(isPresented: $showStaffLogin) {
                        VStack(spacing: 20) {
                            Text("Enter Staff PIN")
                                .font(.headline)
                            SecureField("PIN", text: $staffPin)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .keyboardType(.numberPad)
                                .padding()
 
                            Button("Submit") {
                                if staffPin == "1994" {
                                    showStaffLogin = false
                                    staffPin = ""
                                    isStaffMode = true
                                } else {
                                    staffPin = ""
                                }
                            }
 
                            Button("Cancel") {
                                showStaffLogin = false
                            }
                        }
                        .padding()
                    }
 
                    Spacer().frame(height: 40) // Prevent overlap
                }
                .padding(.horizontal, 20) // Ensures padding on both sides
                .background(Color.gray.opacity(0.9)) // Fixes missing background color in BookingView
                .padding(.bottom, 40) // Prevents bottom UI elements from being cut off
            }
            .background(Color.gray.opacity(0.9).edgesIgnoringSafeArea(.all)) // Prevents white bars on BookingView
            .toolbar {
                ToolbarItem(placement: .keyboard) {
                    Button("Done") {
                        isInputActive = false
                    }
                }
            }
            .navigationDestination(isPresented: $navigateToATR) {
                ATRFormView()
            }
        }
    }
}

private func generateVCard(name: String, phone: String, email: String) -> Data? {
    let contact = CNMutableContact()
    
    // Set name
    contact.givenName = name
    
    // Create phone number entry
    let phoneNumberValue = CNPhoneNumber(stringValue: phone)
    let phoneNumber = CNLabeledValue(label: CNLabelPhoneNumberMobile, value: phoneNumberValue)
    contact.phoneNumbers = [phoneNumber]
    
    // Create email entry only if not empty
        if !email.isEmpty {
            let emailValue = NSString(string: email)
            let emailAddress = CNLabeledValue(label: CNLabelHome, value: emailValue)
            contact.emailAddresses = [emailAddress]
        }
    
    // Prepare contacts array
    let contacts = [contact]
    
    // Generate vCard data safely
        do {
            let vCardData = try CNContactVCardSerialization.data(with: contacts)
            print("✅ vCard successfully created with \(vCardData.count) bytes")
            return vCardData
        } catch {
            print("❌ Error generating vCard: \(error.localizedDescription)")
            return nil
        }

}


// MARK: - Save EXP Hail Repair Contact vCard Button
struct SaveContactButton: View {
    @State private var showConfirmationAlert = false
    
    var body: some View {
        Button(action: {
            showConfirmationAlert = true
        }) {
            HStack {
                Image(systemName: "person.crop.circle.badge.plus")
                Text("Save EXP Hail Repair Contact")
            }
            .font(.headline)
            .foregroundColor(.white)
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.blue)
            .cornerRadius(10)
        }
        .alert(isPresented: $showConfirmationAlert) {
            Alert(
                title: Text("Save Contact"),
                message: Text("Do you want to save the EXP Hail Repair contact to your phone?"),
                primaryButton: .default(Text("Save"), action: {
                    saveEXPContact()
                }),
                secondaryButton: .cancel()
            )
        }
    }

    func saveEXPContact() {
        let contact = CNMutableContact()
        contact.organizationName = "EXP Hail Repair"
        contact.phoneNumbers = [CNLabeledValue(label: CNLabelPhoneNumberMain, value: CNPhoneNumber(stringValue: "+1 (983) 777-0881"))]
        contact.emailAddresses = [
            CNLabeledValue(label: CNLabelWork, value: NSString(string: "info@exphailrepair.com")),
            CNLabeledValue(label: CNLabelWork, value: NSString(string: "exphailrepair@gmail.com"))
        ]
        let store = CNContactStore()
        store.requestAccess(for: .contacts) { granted, error in
            DispatchQueue.main.async {
                if granted {
                    let saveRequest = CNSaveRequest()
                    saveRequest.add(contact, toContainerWithIdentifier: nil)
                    do {
                        try store.execute(saveRequest)
                        let alert = UIAlertController(title: "Contact Saved",
                                                      message: "EXP Hail Repair has been added to your contacts.",
                                                      preferredStyle: .alert)
                        alert.addAction(UIAlertAction(title: "OK", style: .default))
                        if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                           let rootViewController = scene.windows.first?.rootViewController {
                            rootViewController.present(alert, animated: true)
                        }
                    } catch {
                        let alert = UIAlertController(title: "Error",
                                                      message: "Failed to save contact. Please check your permissions.",
                                                      preferredStyle: .alert)
                        alert.addAction(UIAlertAction(title: "OK", style: .default))
                        if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                           let rootViewController = scene.windows.first?.rootViewController {
                            rootViewController.present(alert, animated: true)
                        }
                    }
                } else {
                    let alert = UIAlertController(title: "Permission Denied",
                                                  message: "Please allow access to contacts in Settings.",
                                                  preferredStyle: .alert)
                    alert.addAction(UIAlertAction(title: "OK", style: .default))
                    if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                       let rootViewController = scene.windows.first?.rootViewController {
                        rootViewController.present(alert, animated: true)
                    }
                }
            }
        }
    }
}

// New: MultiImagePicker for selecting multiple images


struct MultiImagePicker: UIViewControllerRepresentable {
    @Binding var images: [UIImage]
    var maxSelection: Int

    class Coordinator: NSObject, PHPickerViewControllerDelegate {
        var parent: MultiImagePicker

        init(parent: MultiImagePicker) {
            self.parent = parent
        }

        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            picker.dismiss(animated: true)

            let dispatchGroup = DispatchGroup()
            var selectedImages: [UIImage] = []

            for result in results.prefix(parent.maxSelection) {
                dispatchGroup.enter()
                result.itemProvider.loadObject(ofClass: UIImage.self) { object, error in
                    if let image = object as? UIImage {
                        selectedImages.append(image)
                    }
                    dispatchGroup.leave()
                }
            }

            dispatchGroup.notify(queue: .main) {
                self.parent.images = selectedImages
            }
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeUIViewController(context: Context) -> PHPickerViewController {
        var config = PHPickerConfiguration()
        config.selectionLimit = maxSelection
        config.filter = .images

        let picker = PHPickerViewController(configuration: config)
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {}
}
// MARK: - Save EXP Hail Repair Contact Function
extension BookingView {
    private func saveEXPContact() {
        let contact = CNMutableContact()
        contact.organizationName = "EXP Hail Repair"
        contact.phoneNumbers = [CNLabeledValue(label: CNLabelPhoneNumberMain, value: CNPhoneNumber(stringValue: "+1 (983) 777-0881"))]
        contact.emailAddresses = [
            CNLabeledValue(label: CNLabelWork, value: NSString(string: "info@exphailrepair.com")),
            CNLabeledValue(label: CNLabelWork, value: NSString(string: "exphailrepair@gmail.com"))
        ]
        
        let store = CNContactStore()
        store.requestAccess(for: .contacts) { granted, error in
            DispatchQueue.main.async {
                if granted {
                    let saveRequest = CNSaveRequest()
                    saveRequest.add(contact, toContainerWithIdentifier: nil)
                    do {
                        try store.execute(saveRequest)
                        print("✅ Contact saved successfully")
                    } catch {
                        print("❌ Error saving contact: \(error.localizedDescription)")
                    }
                } else {
                    print("❌ Access denied for saving contacts")
                }
            }
        }
    }
}
