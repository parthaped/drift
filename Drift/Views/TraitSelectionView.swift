import SwiftUI

struct TraitSelectionView: View {
    @StateObject private var vm = TraitSelectionViewModel()
    let onBack: () -> Void
    let onContinue: ([FutureTrait]) -> Void

    @State private var appeared = false
    @State private var expandedTrait: FutureTrait?

    var body: some View {
        ZStack {
            DriftTheme.Background.primary
                .ignoresSafeArea()

            VStack(spacing: 0) {
                DriftHeaderView(onBack: onBack)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 36) {
                        ProgressIndicatorView(currentStep: 0, totalSteps: 5)

                        VStack(spacing: 16) {
                            Text("Who are you becoming?")
                                .font(DriftTheme.Typography.screenTitle)
                                .tracking(-0.3)
                                .foregroundStyle(DriftTheme.Text.primary)

                            Text("Choose the traits that define your future self.\nDrift will measure your digital day against these.")
                                .font(.system(size: 14, weight: .regular))
                                .foregroundStyle(DriftTheme.Text.secondary)
                                .multilineTextAlignment(.center)
                                .lineSpacing(4)

                            selectionCounter
                        }
                        .padding(.top, 24)
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 12)

                        VStack(spacing: 10) {
                            ForEach(FutureTrait.allCases) { trait in
                                traitCard(trait)
                            }
                        }
                        .opacity(appeared ? 1 : 0)

                        Spacer(minLength: 100)
                    }
                    .padding(.horizontal, 24)
                }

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
        .onAppear {
            withAnimation(.easeOut(duration: 0.8).delay(0.1)) {
                appeared = true
            }
        }
    }

    // MARK: - Selection Counter

    private var selectionCounter: some View {
        HStack(spacing: 6) {
            ForEach(0..<5, id: \.self) { i in
                Circle()
                    .fill(i < vm.selectionCount
                        ? DriftTheme.Accent.blue
                        : DriftTheme.Background.surface
                    )
                    .frame(width: 6, height: 6)
                    .animation(.easeInOut(duration: 0.2), value: vm.selectionCount)
            }

            Text("\(vm.selectionCount)/5")
                .font(.system(size: 11, weight: .medium))
                .monospacedDigit()
                .foregroundStyle(
                    vm.isAtMax
                        ? DriftTheme.Accent.cyan
                        : DriftTheme.Text.tertiary
                )
                .padding(.leading, 4)
        }
    }

    // MARK: - Trait Card

    private func traitCard(_ trait: FutureTrait) -> some View {
        let selected = vm.isSelected(trait)
        let disabled = vm.isAtMax && !selected
        let expanded = expandedTrait == trait

        return Button {
            if !disabled {
                vm.toggle(trait)
                withAnimation(.easeInOut(duration: 0.2)) {
                    if selected {
                        expandedTrait = nil
                    } else if vm.isSelected(trait) {
                        expandedTrait = trait
                    }
                }
            }
        } label: {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 14) {
                    ZStack {
                        Circle()
                            .fill(selected
                                ? DriftTheme.Accent.blue.opacity(0.12)
                                : DriftTheme.Background.surface
                            )
                            .frame(width: 40, height: 40)

                        Image(systemName: trait.icon)
                            .font(.system(size: 16, weight: .light))
                            .foregroundStyle(selected
                                ? DriftTheme.Accent.cyan
                                : DriftTheme.Text.tertiary
                            )
                    }

                    VStack(alignment: .leading, spacing: 3) {
                        Text(trait.rawValue)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(selected
                                ? DriftTheme.Text.primary
                                : DriftTheme.Text.secondary
                            )

                        Text(trait.description)
                            .font(.system(size: 12, weight: .regular))
                            .foregroundStyle(DriftTheme.Text.tertiary)
                            .lineLimit(2)
                    }

                    Spacer()

                    if selected {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 18))
                            .foregroundStyle(DriftTheme.Accent.blue)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)

                if selected && expanded {
                    VStack(alignment: .leading, spacing: 8) {
                        Divider()
                            .background(DriftTheme.Neutral.border)
                            .padding(.horizontal, 16)

                        VStack(alignment: .leading, spacing: 6) {
                            HStack(alignment: .top, spacing: 8) {
                                Image(systemName: "arrow.up.right")
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundStyle(DriftTheme.Aligned.solid)
                                    .frame(width: 14)
                                Text("Rewards: \(trait.rewardExplanation)")
                                    .font(.system(size: 11, weight: .regular))
                                    .foregroundStyle(DriftTheme.Text.tertiary)
                                    .lineSpacing(2)
                            }

                            HStack(alignment: .top, spacing: 8) {
                                Image(systemName: "arrow.down.right")
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundStyle(DriftTheme.Drifting.solid)
                                    .frame(width: 14)
                                Text("Penalizes: \(trait.penaltyExplanation)")
                                    .font(.system(size: 11, weight: .regular))
                                    .foregroundStyle(DriftTheme.Text.tertiary)
                                    .lineSpacing(2)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 12)
                    }
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }
            }
            .background(
                selected
                    ? DriftTheme.Accent.blue.opacity(0.04)
                    : Color.clear
            )
            .glassCard(glow: selected ? .aligned : .none)
            .opacity(disabled ? 0.35 : 1)
        }
        .buttonStyle(.plain)
        .animation(.easeInOut(duration: 0.25), value: selected)
        .animation(.easeInOut(duration: 0.3), value: expanded)
    }
}
