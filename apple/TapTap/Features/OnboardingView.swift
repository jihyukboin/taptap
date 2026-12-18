import SwiftUI

struct OnboardingView: View {
    let continueWithoutLogin: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            Image(.logo)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: 172, maxHeight: 172)
                .accessibilityHidden(true)
            Text("TabTab")
                .font(.system(size: 48, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .accessibilityAddTraits(.isHeader)
            Spacer()

            VStack(spacing: 12) {
                Button {} label: {
                    Text("로그인/회원가입")
                        .frame(maxWidth: .infinity, minHeight: 56)
                        .foregroundStyle(.white)
                }
                .disabled(true)
                .background(.white.opacity(0.13), in: Capsule())

                Button(action: continueWithoutLogin) {
                    Text("로그인 없이 계속하기")
                        .frame(maxWidth: .infinity, minHeight: 56)
                        .foregroundStyle(.black)
                        .background(Color(red: 0.84, green: 1, blue: 0), in: Capsule())
                }
            }
            .buttonStyle(.plain)
            .font(.headline)
            .frame(maxWidth: 440)
            .padding(.horizontal, 24)
            .padding(.bottom, 20)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black.ignoresSafeArea())
        .preferredColorScheme(.dark)
    }
}
