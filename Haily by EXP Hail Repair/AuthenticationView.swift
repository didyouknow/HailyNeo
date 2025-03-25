//
//  AuthenticationView.swift
//  Haily by EXP Hail Repair
//
//  Created by Garry Moyer on 3/24/25.
//

import SwiftUI
import AuthenticationServices
import FirebaseAuth
import CryptoKit

func randomNonceString(length: Int = 32) -> String {
    let charset: [Character] =
        Array("0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._")
    var result = ""
    var remainingLength = length

    while remainingLength > 0 {
        let randoms: [UInt8] = (0..<16).map { _ in
            var random: UInt8 = 0
            _ = SecRandomCopyBytes(kSecRandomDefault, 1, &random)
            return random
        }

        randoms.forEach { random in
            if remainingLength == 0 {
                return
            }

            if random < charset.count {
                result.append(charset[Int(random)])
                remainingLength -= 1
            }
        }
    }

    return result
}

func sha256(_ input: String) -> String {
    let inputData = Data(input.utf8)
    let hashed = SHA256.hash(data: inputData)
    return hashed.compactMap { String(format: "%02x", $0) }.joined()
}

struct AuthenticationView: View {
    @State private var errorMessage: String?
    @State private var isSignedIn = false

    var body: some View {
        VStack {
            if isSignedIn {
                Text("✅ Signed in successfully!")
                    .font(.headline)
                    .padding()
                
                Button("Log Out") {
                    do {
                        try Auth.auth().signOut()
                        isSignedIn = false
                    } catch {
                        errorMessage = "Failed to sign out: \(error.localizedDescription)"
                    }
                }
                .font(.subheadline)
                .padding()
                .background(Color.red)
                .foregroundColor(.white)
                .cornerRadius(8)
            } else {
                SignInWithAppleButton()
                    .frame(height: 50)
                    .padding()
                    .onTapGesture {
                        AuthenticationManager().startSignInWithAppleFlow { result in
                            switch result {
                            case .success:
                                isSignedIn = true
                            case .failure(let error):
                                errorMessage = error.localizedDescription
                            }
                        }
                    }
            }

            if let error = errorMessage {
                Text("❌ \(error)")
                    .foregroundColor(.red)
                    .padding()
            }
        }
        .navigationTitle("Staff Login")
    }
}

struct SignInWithAppleButton: UIViewRepresentable {
    func makeUIView(context: Context) -> ASAuthorizationAppleIDButton {
        return ASAuthorizationAppleIDButton(type: .signIn, style: .black)
    }

    func updateUIView(_ uiView: ASAuthorizationAppleIDButton, context: Context) {}
}

class AuthenticationManager: NSObject {
    private var completion: ((Result<Void, Error>) -> Void)?
    private var currentNonce: String?

    func startSignInWithAppleFlow(completion: @escaping (Result<Void, Error>) -> Void) {
        self.completion = completion
        let nonce = randomNonceString()
        currentNonce = nonce

        let request = ASAuthorizationAppleIDProvider().createRequest()
        request.requestedScopes = [.fullName, .email]
        request.nonce = sha256(nonce)

        let controller = ASAuthorizationController(authorizationRequests: [request])
        controller.delegate = self
        controller.presentationContextProvider = self
        controller.performRequests()
    }
}

extension AuthenticationManager: ASAuthorizationControllerDelegate {
    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        if let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential,
           let identityTokenData = appleIDCredential.identityToken,
           let identityTokenString = String(data: identityTokenData, encoding: .utf8) {
            
            let credential = OAuthProvider.credential(withProviderID: "apple.com", idToken: identityTokenString, rawNonce: currentNonce!)
            
            Auth.auth().signIn(with: credential) { authResult, error in
                if let error = error {
                    self.completion?(.failure(error))
                } else {
                    self.completion?(.success(()))
                }
            }
        } else {
            self.completion?(.failure(NSError(domain: "AppleSignIn", code: 1, userInfo: [NSLocalizedDescriptionKey: "Invalid credentials"])))
        }
    }

    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        self.completion?(.failure(error))
    }
}

extension AuthenticationManager: ASAuthorizationControllerPresentationContextProviding {
    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        return UIApplication.shared.windows.first { $0.isKeyWindow } ?? UIWindow()
    }
}
