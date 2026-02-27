//
//  LandmarksApp.swift
//  Landmarks
//

import SwiftData
import SwiftUI

@main
struct LandmarksApp: App {
    @UIApplicationDelegateAdaptor private var appDelegate: AppDelegate

    let container: ModelContainer
    let services: Services

    init() {
        #if DEBUG
        let baseURL = URL(string: "http://localhost:8080")!
        #else
        let baseURL = URL(string: "https://api.yourapp.com")!
        #endif

        do {
            let schema = Schema([StoredFavorite.self, StoredReservation.self])
            let config = ModelConfiguration(isStoredInMemoryOnly: false)
            container = try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }

        let context = container.mainContext
        services = .live(baseURL: baseURL, modelContext: context)

        // Register background sync task
        BackgroundSync.register()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .services(services)
                .modelContainer(container)
                .onAppear {
                    appDelegate.navigator = Navigator()
                    appDelegate.notificationService = services.notifications
                    BackgroundSync.scheduleNextSync()
                }
        }
    }
}
