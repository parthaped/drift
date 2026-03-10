import SwiftUI

struct TraitSelectionView: View {
    @StateObject private var vm = TraitSelectionViewModel()
    let onBack: () -> Void
    let onContinue: ([FutureTrait]) -> Void

    private let columns = [
        GridItem(.adaptive(minimum: 100), spacing: 12)
    ]

    var body: some View {
        ZStack {
            DriftTheme.Background.primary
                .ignoresSafeArea()

            VStack(spacing: 0) {
                DriftHeaderView(onBack: onBack)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 48) {
                        ProgressIndicatorView(currentStep: 0, totalSteps: 5)

                        VStack(spacing: 16) {
                            Text("Who are you becoming?")
                                .font(DriftTheme.Typography.screenTitle)
                                .tracking(-0.3)
                                .foregroundStyle(DriftTheme.Text.primary)

                            Text("Select 3–5 traits that represent your future self")
                                .font(.system(size: 14))
                                .foregroundStyle(DriftTheme.Text.secondary)

                            Text("\(vm.selectionCount)/5 selected")
                                .font(.system(size: 12))
                                .monospacedDigit()
                                .foregroundStyle(
                                    vm.isAtMax
                                        ? Color.pink.opacity(0.8)
                                        : DriftTheme.Text.tertiary
                                )
                        }
                        .multilineTextAlignment(.center)
                        .padding(.top, 32)

                        // Trait chips
                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(FutureTrait.allCases) { trait in
                                TraitChipView(
                                    trait: trait,
                                    isSelected: vm.isSelected(trait),
                                    isDisabled: vm.isAtMax && !vm.isSelected(trait)
                                ) {
                                    vm.toggle(trait)
                                }
                            }
                        }
                        .padding(.horizontal, 4)

                        Spacer(minLength: 100)
                    }
                    .padding(.horizontal, 24)
                }

                // Bottom CTA
                VStack(spacing: 0) {
                    GlowButton(
                        title: "Continue",
                        disabled: !vm.canContinue
                    ) {
                        onContinue(vm.sortedSelection)
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 32)
                }
            }
        }
    }
}
