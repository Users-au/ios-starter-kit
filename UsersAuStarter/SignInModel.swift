import Foundation
import SwiftUI
import UIKit
import UsersAu

@MainActor
final class SignInModel: ObservableObject {
    struct Session {
        var tokens: UsersAuTokens
        let user: UsersAuUser
        let issuer: URL
    }

    static let callback = URL(string: "au.users.starter.ios:/oauth/callback")!

    @Published var issuer = UserDefaults.standard.string(forKey: "issuer") ?? ""
    @Published var clientID = UserDefaults.standard.string(forKey: "clientID") ?? ""
    @Published private(set) var session: Session?
    @Published private(set) var busy = false
    @Published private(set) var message: String?
    weak var presenter: UIViewController?

    private var client: UsersAuClient?

    func signIn() async {
        guard !busy, session == nil else { return }
        message = nil
        let issuerText = issuer.trimmingCharacters(in: .whitespacesAndNewlines)
        let publicID = clientID.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let url = URL(string: issuerText),
              let configuration = try? UsersAuConfiguration(
                issuer: url, clientID: publicID, redirectURL: Self.callback
              ) else {
            message = "Enter your project’s HTTPS URL and a public client ID."
            return
        }
        guard let presenter else {
            message = "The sign-in window is unavailable. Try again."
            return
        }
        busy = true
        defer { busy = false }
        UserDefaults.standard.set(issuerText, forKey: "issuer")
        UserDefaults.standard.set(publicID, forKey: "clientID")

        let client = UsersAuClient(configuration: configuration)
        do {
            let tokens = try await client.signIn(from: presenter)
            let user = try await client.userInfo(using: tokens)
            self.client = client
            session = Session(tokens: tokens, user: user, issuer: configuration.issuer)
        } catch UsersAuError.cancelled {
            return
        } catch {
            message = "Sign-in could not finish. Check the project, client and callback, then try again."
        }
    }

    func refresh() async {
        guard !busy, let client, var session else { return }
        busy = true
        message = nil
        defer { busy = false }
        do {
            session.tokens = try await client.refresh(session.tokens)
            self.session = session
            message = "Session refreshed."
        } catch {
            message = "The session could not be refreshed. Sign out and try signing in again."
        }
    }

    func signOut() {
        guard !busy, let logoutURL = client?.configuration.browserLogoutURL else { return }
        session = nil
        client = nil
        message = nil
        UIApplication.shared.open(logoutURL) { didOpen in
            if !didOpen {
                Task { @MainActor in
                    self.message = "The app session ended. Open the project’s logout page to end the browser session."
                }
            }
        }
    }
}
