import Foundation
import FamilyControls
import os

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

        #if DEBUG && targetEnvironment(simulator)
        // Simulator: FamilyControls isn't available — simulate a successful grant
        try? await Task.sleep(for: .seconds(1.2))
        status = .authorized
        logger.info("[DEBUG] Simulated Screen Time authorization granted")
        #else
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
        #endif
    }

    func checkExistingAuthorization() {
        #if DEBUG && targetEnvironment(simulator)
        status = .notDetermined
        #else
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
        #endif
    }
}
