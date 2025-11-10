import Foundation
import FirebaseAuth
import FirebaseFirestore

@MainActor
class PartnerService: ObservableObject {
    @Published var partnerAccess: PartnerAccess?
    @Published var partnerUpdates: [PartnerUpdate] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let db = Firestore.firestore()
    static let shared = PartnerService()

    private init() {}

    // MARK: - Create Partner Access

    func createPartnerAccess(pregnancyId: String, partnerEmail: String? = nil) async -> PartnerAccess? {
        guard let userId = Auth.auth().currentUser?.uid else { return nil }

        let access = PartnerAccess(
            pregnancyId: pregnancyId,
            primaryUserId: userId,
            partnerEmail: partnerEmail
        )

        do {
            let ref = try db.collection("partnerAccess").addDocument(from: access)
            var newAccess = access
            newAccess.id = ref.documentID
            partnerAccess = newAccess
            return newAccess
        } catch {
            errorMessage = "Failed to create partner access: \(error.localizedDescription)"
            return nil
        }
    }

    // MARK: - Accept Partner Access

    func acceptPartnerAccess(accessCode: String) async -> Bool {
        guard let userId = Auth.auth().currentUser?.uid else { return false }

        isLoading = true

        do {
            let snapshot = try await db.collection("partnerAccess")
                .whereField("accessCode", isEqualTo: accessCode)
                .whereField("status", isEqualTo: PartnerAccess.AccessStatus.pending.rawValue)
                .getDocuments()

            guard let document = snapshot.documents.first else {
                errorMessage = "Invalid access code or already accepted"
                isLoading = false
                return false
            }

            var access = try document.data(as: PartnerAccess.self)
            access.partnerUserId = userId
            access.status = .active
            access.acceptedAt = Date()

            try db.collection("partnerAccess").document(document.documentID).setData(from: access)

            partnerAccess = access
            isLoading = false
            return true
        } catch {
            errorMessage = "Failed to accept partner access: \(error.localizedDescription)"
            isLoading = false
            return false
        }
    }

    // MARK: - Load Partner Access

    func loadPartnerAccess(pregnancyId: String) async {
        guard let userId = Auth.auth().currentUser?.uid else { return }

        isLoading = true

        do {
            // Check if user is primary user
            var snapshot = try await db.collection("partnerAccess")
                .whereField("pregnancyId", isEqualTo: pregnancyId)
                .whereField("primaryUserId", isEqualTo: userId)
                .getDocuments()

            if let document = snapshot.documents.first {
                partnerAccess = try document.data(as: PartnerAccess.self)
            } else {
                // Check if user is partner
                snapshot = try await db.collection("partnerAccess")
                    .whereField("pregnancyId", isEqualTo: pregnancyId)
                    .whereField("partnerUserId", isEqualTo: userId)
                    .whereField("status", isEqualTo: PartnerAccess.AccessStatus.active.rawValue)
                    .getDocuments()

                if let document = snapshot.documents.first {
                    partnerAccess = try document.data(as: PartnerAccess.self)
                }
            }
        } catch {
            errorMessage = "Failed to load partner access: \(error.localizedDescription)"
        }

        isLoading = false
    }

    // MARK: - Revoke Partner Access

    func revokePartnerAccess() async {
        guard let accessId = partnerAccess?.id else { return }

        do {
            var updatedAccess = partnerAccess
            updatedAccess?.status = .revoked

            try db.collection("partnerAccess").document(accessId).setData(from: updatedAccess!)
            partnerAccess = nil
        } catch {
            errorMessage = "Failed to revoke partner access: \(error.localizedDescription)"
        }
    }

    // MARK: - Update Permissions

    func updatePermissions(_ permissions: PartnerAccess.PartnerPermissions) async {
        guard let accessId = partnerAccess?.id else { return }

        do {
            var updatedAccess = partnerAccess
            updatedAccess?.permissions = permissions

            try db.collection("partnerAccess").document(accessId).setData(from: updatedAccess!)
            partnerAccess = updatedAccess
        } catch {
            errorMessage = "Failed to update permissions: \(error.localizedDescription)"
        }
    }

    // MARK: - Partner Updates

    func addPartnerUpdate(_ update: PartnerUpdate) async {
        do {
            let _ = try db.collection("partnerUpdates").addDocument(from: update)

            // Send notification to partner
            await NotificationService.shared.sendPartnerNotification(
                message: "\(update.userName) added a \(update.updateType.rawValue.lowercased())"
            )
        } catch {
            errorMessage = "Failed to add partner update: \(error.localizedDescription)"
        }
    }

    func loadPartnerUpdates(pregnancyId: String, limit: Int = 50) async {
        isLoading = true

        do {
            let snapshot = try await db.collection("partnerUpdates")
                .whereField("pregnancyId", isEqualTo: pregnancyId)
                .order(by: "createdAt", descending: true)
                .limit(to: limit)
                .getDocuments()

            partnerUpdates = snapshot.documents.compactMap { try? $0.data(as: PartnerUpdate.self) }
        } catch {
            errorMessage = "Failed to load partner updates: \(error.localizedDescription)"
        }

        isLoading = false
    }

    // MARK: - Check Permissions

    func hasPermission(_ permission: KeyPath<PartnerAccess.PartnerPermissions, Bool>) -> Bool {
        guard let access = partnerAccess else { return false }
        return access.permissions[keyPath: permission]
    }

    func isPrimaryUser() -> Bool {
        guard let userId = Auth.auth().currentUser?.uid,
              let access = partnerAccess else {
            return false
        }
        return access.primaryUserId == userId
    }
}
