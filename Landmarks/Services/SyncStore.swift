//
//  SyncStore.swift
//  Landmarks
//
//  Observable sync state. The app shows its conflicts to the user one at a time.
//

import Foundation
import SwiftData

@MainActor
@Observable
final class SyncStore {
    var currentConflict: SyncEngine.Conflict?

    private var isSyncing = false
    private let engine: SyncEngine
    private let modelContext: ModelContext

    init(engine: SyncEngine, modelContext: ModelContext) {
        self.engine = engine
        self.modelContext = modelContext
    }

    func sync() async throws {
        guard !isSyncing else { return }
        isSyncing = true
        defer { isSyncing = false }
        currentConflict = try await engine.sync(modelContext: modelContext).first
    }

    /// Applies the user's choice, and then syncs again to send it and to find the next conflict.
    func resolve(_ conflict: SyncEngine.Conflict, keepLocal: Bool) async {
        currentConflict = nil
        try? engine.resolve(conflict, keepLocal: keepLocal, modelContext: modelContext)
        try? await sync()
    }
}
