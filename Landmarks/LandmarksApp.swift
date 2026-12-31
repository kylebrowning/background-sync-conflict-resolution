//
//  LandmarksApp.swift
//  Landmarks
//

import SwiftData
import SwiftUI

@main
struct LandmarksApp: App {
    @UIApplicationDelegateAdaptor private var appDelegate: AppDelegate
    @Environment(\.scenePhase) private var scenePhase
    @State private var syncStore: SyncStore

    let container: ModelContainer
    let services: Services
    @State private var authStore: AuthStore
    @State private var navigator = Navigator()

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
        _authStore = State(initialValue: AuthStore(authService: services.auth))

        let syncStore = SyncStore(
            engine: SyncEngine(
                networkClient: .live(loadToken: services.auth.loadToken),
                baseURL: baseURL
            ),
            modelContext: context
        )
        _syncStore = State(initialValue: syncStore)
        BackgroundSync.register(syncStore: syncStore)
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .services(services)
                .environment(authStore)
                .environment(navigator)
                .modelContainer(container)
                .onAppear {
                    appDelegate.navigator = navigator
                    appDelegate.landmarkService = services.landmarks
                    appDelegate.notificationService = services.notifications
                }
                .sheet(item: $syncStore.currentConflict) { conflict in
                    ConflictResolutionView(conflict: conflict) { resolution in
                        Task {
                            await syncStore.resolve(conflict, keepLocal: resolution == .keepLocal)
                        }
                    }
                }
                .onChange(of: scenePhase, initial: true) { _, phase in
                    switch phase {
                    case .active: Task { try? await syncStore.sync() }
                    case .background: BackgroundSync.scheduleNextSync()
                    default: break
                    }
                }
        }
    }
}
