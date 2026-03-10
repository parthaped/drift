import Foundation
import FamilyControls
import os

/// Manages authorization for Screen Time access via Apple's FamilyControls framework.
///
/// Requires the "Family Controls" capability and entitlement.
/// Request the entitlement at developer.apple.com before deploying to a real device.
@MainActor
final class ScreenTimeAuthorizationService: ObservableObject {

    enum AuthorizationStatus: Equatable {
        case notDetermined
        case requesting
        case authorized
        case denied
        case unavailable
    }

    @Published var status: AuthorizationStatus = .notDetermined

    private let logger = Logger(subsystem: "com.drift.app", category: "ScreenTimeAuth")

    func requestAuthorization() async {
        status = .requesting

        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
            status = .authorized
            logger.info("Screen Time authorization granted")
        } catch {
            logger.error("Screen Time authorization failed: \(error.localizedDescription)")
            if (error as NSError).domain == "FamilyControls" {
                status = .denied
            } else {
                status = .unavailable
            }
        }
    }

    func checkExistingAuthorization() {
        switch AuthorizationCenter.shared.authorizationStatus {
        case .approved:
            status = .authorized
        case .denied:
            status = .denied
        case .notDetermined:
            status = .notDetermined
        @unknown default:
            status = .notDetermined
        }
    }
}
