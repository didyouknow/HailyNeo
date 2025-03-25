import SwiftUI
import PencilKit

extension Notification.Name {
    static let clearSignature = Notification.Name("clearSignature")
}

struct ATRFormView: View {
    var isStaffMode: Bool = false

    @State private var currentStep = 0

    @State private var fullName = ""
    @State private var vehicleInfo = ""
    @State private var insuranceCompany = ""
    @State private var policyNumber = ""
    @State private var claimNumber = ""
    @State private var vinNumber = ""
    @State private var dateOfLoss = Date()
    @State private var signatureImage: UIImage? = nil

    @State private var showSignaturePad = false
    @State private var showFinalConfirmation = false

    let termsText = """
    I hereby authorize EXP Hail Repair to repair my vehicle...
    [insert actual text from timbrado 1 & 2 T&Cs here]
    """

    var body: some View {
        VStack {
            if currentStep == 0 {
                QuestionStep(title: "Customer Full Name", input: $fullName) {
                    next()
                }
            } else if currentStep == 1 {
                QuestionStep(title: "Vehicle Year, Make, Model", input: $vehicleInfo) {
                    next()
                }
            } else if currentStep == 2 {
                QuestionStep(title: "Insurance Company", input: $insuranceCompany) {
                    next()
                }
            } else if currentStep == 3 {
                QuestionStep(title: "Policy Number", input: $policyNumber) {
                    next()
                }
            } else if currentStep == 4 {
                QuestionStep(title: "Claim Number", input: $claimNumber) {
                    next()
                }
            } else if currentStep == 5 {
                QuestionStep(title: "VIN Number", input: $vinNumber) {
                    next()
                }
            } else if currentStep == 6 {
                DateStep(title: "Date of Loss", date: $dateOfLoss) {
                    next()
                }
            } else if currentStep == 7 {
                TermsAndSignatureStep(signatureImage: $signatureImage, termsText: termsText) {
                    showFinalConfirmation = true
                }
            }
        }
        .sheet(isPresented: $showFinalConfirmation) {
            VStack {
                Text("Thank you! Your ATR form will be emailed shortly.")
                    .padding()
                Button("Close") {
                    showFinalConfirmation = false
                    currentStep = 0
                }
            }
        }
    }

    func next() {
        withAnimation {
            currentStep += 1
        }
    }
}

struct QuestionStep: View {
    let title: String
    @Binding var input: String
    var onNext: () -> Void

    var body: some View {
        VStack(spacing: 30) {
            Text(title)
                .font(.title2)
                .fontWeight(.semibold)
                .multilineTextAlignment(.center)
                .padding()

            TextField("Enter here", text: $input)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding(.horizontal)

            Button(action: onNext) {
                Image(systemName: "arrow.right")
                    .font(.title)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .clipShape(Circle())
            }
        }
        .transition(.move(edge: .trailing))
        .padding()
    }
}

struct DateStep: View {
    let title: String
    @Binding var date: Date
    var onNext: () -> Void

    var body: some View {
        VStack(spacing: 30) {
            Text(title)
                .font(.title2)
                .fontWeight(.semibold)

            DatePicker("", selection: $date, displayedComponents: .date)
                .datePickerStyle(GraphicalDatePickerStyle())
                .labelsHidden()

            Button(action: onNext) {
                Image(systemName: "arrow.right")
                    .font(.title)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .clipShape(Circle())
            }
        }
        .transition(.move(edge: .trailing))
        .padding()
    }
}

struct TermsAndSignatureStep: View {
    @Binding var signatureImage: UIImage?
    let termsText: String
    var onDone: () -> Void

    var body: some View {
        VStack {
            ScrollView {
                Text(termsText)
                    .padding()
            }

            SignaturePad(image: $signatureImage)
                .frame(height: 200)
                .background(Color.white)
                .cornerRadius(10)
                .padding()

            Button("Clear Signature") {
                NotificationCenter.default.post(name: .clearSignature, object: nil)
            }
            .font(.subheadline)
            .padding(.bottom, 10)

            Button("Submit Form") {
                onDone()
            }
            .font(.headline)
            .padding()
            .background(Color.green)
            .foregroundColor(.white)
            .cornerRadius(10)
        }
        .transition(.move(edge: .trailing))
    }
}

struct SignaturePad: UIViewRepresentable {
    @Binding var image: UIImage?

    class Coordinator: NSObject {
        var canvasView: PKCanvasView?

        @objc func clearCanvas() {
            canvasView?.drawing = PKDrawing()
        }
    }

    func makeUIView(context: Context) -> PKCanvasView {
        let canvas = PKCanvasView()
        canvas.backgroundColor = .white
        canvas.tool = PKInkingTool(.pen, color: .black, width: 5)
        canvas.drawingPolicy = .anyInput
        context.coordinator.canvasView = canvas
        NotificationCenter.default.addObserver(context.coordinator, selector: #selector(Coordinator.clearCanvas), name: .clearSignature, object: nil)
        return canvas
    }

    func updateUIView(_ canvasView: PKCanvasView, context: Context) {
        DispatchQueue.main.async {
            let imageRenderer = UIGraphicsImageRenderer(bounds: canvasView.bounds)
            image = imageRenderer.image { ctx in
                canvasView.drawHierarchy(in: canvasView.bounds, afterScreenUpdates: true)
            }
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }
}
