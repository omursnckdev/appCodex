import Foundation
import Combine

@MainActor
class AuthenticationViewModel: ObservableObject {
    @Published var isAuthenticated = false
    @Published var currentUserId: String?
    @Published var errorMessage: String?
    @Published var isLoading = false

    private let authService = FirebaseAuthService()
    private let firestoreService = FirestoreService()
    private var cancellables = Set<AnyCancellable>()

    init() {
        authService.$isAuthenticated
            .assign(to: &$isAuthenticated)

        authService.$currentUser
            .map { $0?.uid }
            .assign(to: &$currentUserId)
    }

    func signUp(email: String, password: String, name: String) async {
        isLoading = true
        errorMessage = nil

        do {
            let firebaseUser = try await authService.signUp(email: email, password: password)

            let user = User(
                id: firebaseUser.uid,
                email: email,
                name: name
            )

            try await firestoreService.saveUser(user)
            isLoading = false
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
        }
    }

    func signIn(email: String, password: String) async {
        isLoading = true
        errorMessage = nil

        do {
            _ = try await authService.signIn(email: email, password: password)
            isLoading = false
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
        }
    }

    func signOut() {
        do {
            try authService.signOut()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func resetPassword(email: String) async {
        isLoading = true
        errorMessage = nil

        do {
            try await authService.resetPassword(email: email)
            isLoading = false
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
        }
    }
}
