import SwiftUI
import UIKit

struct ContentView: View {
    @StateObject private var model = SignInModel()
    @State private var copied = false
    private let brand = Color(red: 38/255, green: 78/255, blue: 216/255)

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header
                if let session = model.session {
                    account(session)
                } else {
                    setup
                }
                if let message = model.message {
                    Text(message)
                        .font(.footnote)
                        .foregroundStyle(.primary)
                        .accessibilityIdentifier("status")
                }
                Link("iOS integration guide", destination: URL(string: "https://docs.users.au/integrations/ios-client")!)
                    .font(.footnote.weight(.semibold))
            }
            .frame(maxWidth: 460, alignment: .leading)
            .padding(24)
            .frame(maxWidth: .infinity)
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .background(PresenterAnchor { model.presenter = $0 })
        .tint(brand)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: "person.crop.circle.badge.checkmark")
                .font(.system(size: 26, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 52, height: 52)
                .background(brand, in: RoundedRectangle(cornerRadius: 16))
                .accessibilityHidden(true)
            Text("Users.au").font(.title.bold())
                .accessibilityAddTraits(.isHeader)
            Text("Connect your iOS app to hosted sign-in.")
                .foregroundStyle(.secondary)
        }
    }

    private var setup: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Connect your project").font(.title2.bold())
                .accessibilityAddTraits(.isHeader)
            field("Project URL", placeholder: "https://your-project.users.au", value: $model.issuer)
                .keyboardType(.URL)
            field("Public client ID", placeholder: "Paste the OAuth client ID", value: $model.clientID)
            VStack(alignment: .leading, spacing: 8) {
                Text("Registered callback").font(.subheadline.weight(.semibold))
                Text(SignInModel.callback.absoluteString)
                    .font(.footnote.monospaced())
                    .textSelection(.enabled)
                Button(copied ? "Copied" : "Copy callback") {
                    UIPasteboard.general.string = SignInModel.callback.absoluteString
                    copied = true
                }
                .font(.footnote.weight(.semibold))
            }
            Button {
                Task { await model.signIn() }
            } label: {
                actionLabel("Sign in")
            }
            .buttonStyle(.borderedProminent)
            .disabled(model.busy)
            .accessibilityIdentifier("sign-in")
        }
        .padding(20)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 22))
    }

    private func account(_ session: SignInModel.Session) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Signed in").font(.title2.bold())
                .accessibilityAddTraits(.isHeader)
            Text(session.user.name ?? session.user.preferredUsername ?? "Users.au account")
                .font(.headline)
            if let email = session.user.email { Text(email) }
            Text("Account ID · \(session.user.sub)").font(.footnote.monospaced())
            Text(session.issuer.absoluteString).font(.footnote).foregroundStyle(.secondary)
            if session.tokens.refreshToken != nil {
                Button {
                    Task { await model.refresh() }
                } label: {
                    actionLabel("Refresh session")
                }
                .buttonStyle(.borderedProminent)
            }
            Button("Sign out", action: model.signOut)
                .buttonStyle(.bordered)
        }
        .disabled(model.busy)
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 22))
    }

    private func field(_ title: String, placeholder: String, value: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.subheadline.weight(.semibold))
            TextField(placeholder, text: value)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .textFieldStyle(.roundedBorder)
                .accessibilityLabel(title)
                .disabled(model.busy)
        }
    }

    private func actionLabel(_ label: String) -> some View {
        HStack {
            if model.busy { ProgressView().tint(.white) }
            Text(label).fontWeight(.semibold)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 7)
    }
}

private struct PresenterAnchor: UIViewControllerRepresentable {
    let onCreate: (UIViewController) -> Void

    func makeUIViewController(context: Context) -> UIViewController {
        let presenter = UIViewController()
        presenter.view.backgroundColor = .clear
        onCreate(presenter)
        return presenter
    }

    func updateUIViewController(_ controller: UIViewController, context: Context) {}
}
