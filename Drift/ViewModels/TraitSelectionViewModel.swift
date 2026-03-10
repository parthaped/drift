import Foundation
import Combine

/// Manages trait selection state and validation.
@MainActor
final class TraitSelectionViewModel: ObservableObject {

    @Published var selectedTraits: Set<FutureTrait> = []
    @Published var customTraitText: String = ""

    static let minTraits = 3
    static let maxTraits = 5

    var canContinue: Bool {
        selectedTraits.count >= Self.minTraits
    }

    var selectionCount: Int {
        selectedTraits.count
    }

    var selectionLabel: String {
        "\(selectionCount) of \(Self.minTraits)–\(Self.maxTraits) selected"
    }

    var isAtMax: Bool {
        selectedTraits.count >= Self.maxTraits
    }

    func toggle(_ trait: FutureTrait) {
        if selectedTraits.contains(trait) {
            selectedTraits.remove(trait)
        } else if !isAtMax {
            selectedTraits.insert(trait)
        }
    }

    func isSelected(_ trait: FutureTrait) -> Bool {
        selectedTraits.contains(trait)
    }

    var sortedSelection: [FutureTrait] {
        FutureTrait.allCases.filter { selectedTraits.contains($0) }
    }
}
