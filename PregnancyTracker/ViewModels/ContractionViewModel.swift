import Foundation
import FirebaseAuth
import FirebaseFirestore
import Combine

@MainActor
class ContractionViewModel: ObservableObject {
    @Published var currentSession: ContractionSession?
    @Published var contractions: [Contraction] = []
    @Published var isTimingContraction = false
    @Published var currentContraction: Contraction?
    @Published var allSessions: [ContractionSession] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let db = Firestore.firestore()
    private var timer: Timer?
    private var elapsedTime: TimeInterval = 0

    // MARK: - Session Management

    func startSession() {
        guard let userId = Auth.auth().currentUser?.uid else { return }

        currentSession = ContractionSession(userId: userId)
        contractions = []
    }

    func endSession() async {
        guard var session = currentSession else { return }

        session.endTime = Date()

        // Save session to Firestore
        do {
            let _ = try db.collection("contractionSessions")
                .addDocument(from: session)

            currentSession = nil
            contractions = []
        } catch {
            errorMessage = "Failed to save session: \(error.localizedDescription)"
        }
    }

    // MARK: - Contraction Timing

    func startContraction() {
        guard let userId = Auth.auth().currentUser?.uid else { return }

        currentContraction = Contraction(userId: userId)
        isTimingContraction = true
        elapsedTime = 0

        // Start timer for UI updates
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.elapsedTime += 1
        }
    }

    func stopContraction() {
        guard var contraction = currentContraction else { return }

        contraction.endTime = Date()
        contraction.duration = contraction.endTime!.timeIntervalSince(contraction.startTime)

        contractions.append(contraction)

        if currentSession != nil {
            currentSession?.contractions.append(contraction)
        }

        // Stop timer
        timer?.invalidate()
        timer = nil

        isTimingContraction = false
        currentContraction = nil
        elapsedTime = 0

        // Save to Firestore
        Task {
            await saveContraction(contraction)
        }
    }

    func deleteContraction(_ contraction: Contraction) {
        contractions.removeAll { $0.id == contraction.id }

        if let index = currentSession?.contractions.firstIndex(where: { $0.id == contraction.id }) {
            currentSession?.contractions.remove(at: index)
        }

        // Delete from Firestore
        Task {
            await deleteContractionFromFirestore(contraction)
        }
    }

    // MARK: - Firestore Operations

    private func saveContraction(_ contraction: Contraction) async {
        do {
            let _ = try db.collection("contractions")
                .addDocument(from: contraction)
        } catch {
            errorMessage = "Failed to save contraction: \(error.localizedDescription)"
        }
    }

    private func deleteContractionFromFirestore(_ contraction: Contraction) async {
        guard let id = contraction.id else { return }

        do {
            try await db.collection("contractions").document(id).delete()
        } catch {
            errorMessage = "Failed to delete contraction: \(error.localizedDescription)"
        }
    }

    func loadSessions() async {
        guard let userId = Auth.auth().currentUser?.uid else { return }

        isLoading = true

        do {
            let snapshot = try await db.collection("contractionSessions")
                .whereField("userId", isEqualTo: userId)
                .order(by: "startTime", descending: true)
                .getDocuments()

            allSessions = snapshot.documents.compactMap { try? $0.data(as: ContractionSession.self) }
        } catch {
            errorMessage = "Failed to load sessions: \(error.localizedDescription)"
        }

        isLoading = false
    }

    // MARK: - Computed Properties

    var currentDurationString: String {
        let minutes = Int(elapsedTime) / 60
        let seconds = Int(elapsedTime) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    var averageFrequencyString: String {
        guard let frequency = currentSession?.averageFrequency else {
            return "N/A"
        }

        let minutes = Int(frequency) / 60
        let seconds = Int(frequency) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    var averageDurationString: String {
        guard let duration = currentSession?.averageDuration else {
            return "N/A"
        }

        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    var shouldShowHospitalAlert: Bool {
        return currentSession?.shouldGoToHospital ?? false
    }
}
