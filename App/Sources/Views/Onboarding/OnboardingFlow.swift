import SwiftUI

private enum OnboardingStep: Int {
    case welcome
    case focus
    case howItWorks
    case appSelection
    case permissions
}

struct OnboardingFlow: View {
    @Binding var hasCompletedOnboarding: Bool
    @State private var step: OnboardingStep = .welcome

    var body: some View {
        VStack {
            switch step {
            case .welcome:
                OnboardingWelcomeView {
                    withAnimation { step = .focus }
                }
            case .focus:
                OnboardingFocusView(onNext: {
                    withAnimation { step = .howItWorks }
                }, onBack: {
                    withAnimation { step = .welcome }
                })
            case .howItWorks:
                OnboardingHowItWorksView(onNext: {
                    withAnimation { step = .appSelection }
                }, onBack: {
                    withAnimation { step = .focus }
                })
            case .appSelection:
                OnboardingAppSelectionView(onContinue: {
                    withAnimation { step = .permissions }
                }, onBack: {
                    withAnimation { step = .howItWorks }
                })
            case .permissions:
                PermissionInstructionsView(onFinish: {
                    hasCompletedOnboarding = true
                }, onBack: {
                    withAnimation { step = .appSelection }
                })
            }
        }
        .transition(.opacity)
    }
}
