//
//  BackgroundSync.swift
//  Landmarks
//
//  Registers and handles the background task that syncs reservations.
//  The task identifier must also be in Landmarks-Info.plist.
//

import BackgroundTasks

enum BackgroundSync {
    static let taskIdentifier = "com.landmarks.sync"

    /// Call this one time, before the app finishes its launch.
    static func register(syncStore: SyncStore) {
        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: taskIdentifier,
            using: .main
        ) { task in
            MainActor.assumeIsolated {
                handleSync(task: task, syncStore: syncStore)
            }
        }
    }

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

    private static func handleSync(task: BGTask, syncStore: SyncStore) {
        scheduleNextSync()

        let syncTask = Task {
            do {
                try await syncStore.sync()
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
