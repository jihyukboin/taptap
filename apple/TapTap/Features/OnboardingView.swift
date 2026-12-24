import AuthenticationServices
import SwiftUI

struct OnboardingView: View {
    @Environment(\.webAuthenticationSession) private var webAuthenticationSession
    @State private var isOpeningLogin = false
    @State private var showLoginError = false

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
                Button {
                    Task { await openLogin() }
                } label: {
                    Text("로그인/회원가입")
                        .frame(maxWidth: .infinity, minHeight: 56)
                        .foregroundStyle(.white)
                }
                .background(.white.opacity(0.13), in: Capsule())

                Button(action: continueWithoutLogin) {
                    Text("로그인 없이 계속하기")
                        .frame(maxWidth: .infinity, minHeight: 56)
                        .foregroundStyle(.black)
                        .background(Color(red: 0.84, green: 1, blue: 0), in: Capsule())
                }
            }
            .disabled(isOpeningLogin)
            .buttonStyle(.plain)
            .font(.headline)
            .frame(maxWidth: 440)
            .padding(.horizontal, 24)
            .padding(.bottom, 20)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black.ignoresSafeArea())
        .preferredColorScheme(.dark)
        .alert("로그인 화면을 열 수 없습니다", isPresented: $showLoginError) {
            Button("확인", role: .cancel) {}
        }
    }

    private func openLogin() async {
        guard !isOpeningLogin else { return }
        isOpeningLogin = true
        defer { isOpeningLogin = false }

        do {
            guard let file = Bundle.main.url(forResource: "SiteURL", withExtension: "txt"),
                  let site = URL(string: try String(contentsOf: file, encoding: .utf8)),
                  let scheme = Bundle.main.bundleIdentifier else {
                showLoginError = true
                return
            }

            _ = try await webAuthenticationSession.authenticate(
                using: site.appending(path: "login"),
                callback: .customScheme(scheme),
                additionalHeaderFields: [:]
            )
        } catch ASWebAuthenticationSessionError.canceledLogin {
            return
        } catch {
            showLoginError = true
        }
    }
}
