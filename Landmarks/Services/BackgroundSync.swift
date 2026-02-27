//
//  BackgroundSync.swift
//  Landmarks
//
//  Registers and handles BGTaskScheduler tasks for periodic sync.
//  Pushes dirty data to the server even when the app isn't active.
//

import BackgroundTasks
import SwiftData
import UIKit

enum BackgroundSync {
    static let taskIdentifier = "com.landmarks.sync"

    /// Register the background task. Call once during app launch.
    static func register() {
        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: taskIdentifier,
            using: nil
        ) { task in
            guard let task = task as? BGProcessingTask else { return }
            handleSync(task: task)
        }
    }

    /// Schedule the next background sync.
    static func scheduleNextSync() {
        let request = BGProcessingTaskRequest(identifier: taskIdentifier)
        request.requiresNetworkConnectivity = true
        request.earliestBeginDate = Date(timeIntervalSinceNow: 15 * 60) // 15 minutes

        do {
            try BGTaskScheduler.shared.submit(request)
        } catch {
            print("Failed to schedule background sync: \(error)")
        }
    }

    private static func handleSync(task: BGProcessingTask) {
        // Schedule the next sync before doing work
        scheduleNextSync()

        let syncTask = Task {
            do {
                let container = try ModelContainer(
                    for: StoredFavorite.self, StoredReservation.self
                )
                let context = ModelContext(container)
                let engine = SyncEngine(
                    networkClient: .live,
                    baseURL: URL(string: "http://localhost:8080")!
                )
                _ = try await engine.sync(modelContext: context)
                task.setTaskCompleted(success: true)
            } catch {
                task.setTaskCompleted(success: false)
            }
        }

        task.expirationHandler = {
            syncTask.cancel()
        }
    }
}
