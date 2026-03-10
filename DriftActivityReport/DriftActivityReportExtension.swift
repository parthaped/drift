import DeviceActivity
import SwiftUI

@main
struct DriftActivityReportExtension: DeviceActivityReportExtension {
    var body: some DeviceActivityReportScene {
        DriftTotalActivityReport()
    }
}
