import Foundation

/// Drives the authorization flow for Screen Time access.
@MainActor
final class AuthorizationViewModel: ObservableObject {

    @Published var isRequesting = false
    @Published var isAuthorized = false
    @Published var showDeniedAlert = false

    func requestAccess(using service: ScreenTimeAuthorizationService) async {
        isRequesting = true
        await service.requestAuthorization()
        isRequesting = false

        switch service.status {
        case .authorized:
            isAuthorized = true
        case .denied:
            showDeniedAlert = true
        default:
            break
        }
    }
}
