<div align="center">

# Users.au iOS Starter Kit

**A SwiftUI app for Users.au hosted sign-in.**

[Run the app](#run-the-app) · [Preview](#preview) · [iOS guide](https://docs.users.au/integrations/ios-client) · [简体中文](https://docs.users.au/zh/integrations/ios-client) · [iOS SDK](https://github.com/Users-au/ios-client)

[![CI](https://img.shields.io/github/actions/workflow/status/Users-au/ios-starter-kit/ci.yml?branch=main&style=flat-square)](https://github.com/Users-au/ios-starter-kit/actions/workflows/ci.yml) [![MIT](https://img.shields.io/badge/license-MIT-blue?style=flat-square)](LICENSE)

<img src="https://docs.users.au/images/integrations/ios.svg" width="650" alt="iPhone displaying the Users.au system sign-in sheet">

</div>

The app opens your Users.au sign-in page in the iOS system authentication sheet. After login it displays the UserInfo profile and lets you refresh or end the session. The Xcode project pins a revision of the official Swift package.

## Run the app

1. Clone the repository and open `UsersAuStarter.xcodeproj` in Xcode 16 or later.
2. Select the **UsersAuStarter** scheme and an iPhone simulator. Press **Run**.
3. In your Users.au project, open **Connected applications (OAuth)** and create an **iOS** application. Use `au.users.starter.ios` as the Bundle ID and register the callback shown below.
4. In the app, enter your project's primary HTTPS URL and the public client ID. Choose **Sign in**.

```text
au.users.starter.ios:/oauth/callback
```

The app remembers the project URL and public client ID. Session tokens are kept in memory. For a real device, select your signing team in Xcode. If you change the target Bundle ID, update the registration in Users.au. If you change the callback scheme, update `SignInModel.swift`, `Info.plist`, and the callback registered in Users.au.

## Preview

The screenshot shows project setup. After you enter your issuer and client ID and tap **Sign in**, [ASWebAuthenticationSession](https://developer.apple.com/documentation/authenticationservices/aswebauthenticationsession) presents your hosted login in an iOS system sheet over the app. The sheet closes when sign-in returns to the app.

<img src="docs/images/starter-app.png" alt="Users.au starter app on an iPhone simulator with project URL, public client ID and sign-in controls" width="320">

## Build and preview

```sh
xcodebuild -project UsersAuStarter.xcodeproj -scheme UsersAuStarter \
  -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
```

The [GitHub Actions workflow](https://github.com/Users-au/ios-starter-kit/actions/workflows/ci.yml) builds the app. On `main` it launches the app and captures the initial configuration screen as a workflow artifact.

[MIT license](LICENSE)
