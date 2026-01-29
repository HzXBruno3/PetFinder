//
//  PetFinderApp.swift
//  PetFinder
//
//  Created by Bruno Gabriel Ferreira Santos on 09/01/2026.
//

import SwiftUI
import FirebaseCore
import UserNotifications


class AppDelegate: NSObject, UIApplicationDelegate {
  func application(_ application: UIApplication,
                   didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
    FirebaseApp.configure()
    // Configure notifications to show banners in foreground
    NotificationService.shared.configure()

    // Request notification permissions at launch (fire and forget async)
    Task { await NotificationService.shared.requestAuthorization() }

    return true
  }
}

@main
struct PetFinderApp: App {
  // register app delegate for Firebase setup
  @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
  @StateObject var authVM = AuthViewModel()

  var body: some Scene {
    WindowGroup {
      if authVM.isAuthenticated {
        ContentView()
          .environmentObject(authVM)
      } else {
        LoginView()
          .environmentObject(authVM)
      }
    }
  }
}
