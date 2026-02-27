//
//  SyncStatusView.swift
//  Landmarks
//
//  Shows data freshness so users know when they're looking at stale data.
//

import SwiftUI

struct SyncStatusView: View {
    let lastSynced: Date?

    var body: some View {
        if let lastSynced {
            let minutes = Int(-lastSynced.timeIntervalSinceNow / 60)
            if minutes > 30 {
                Label(
                    "Updated \(minutes) min ago",
                    systemImage: "icloud.slash"
                )
                .font(.caption)
                .foregroundStyle(.secondary)
            }
        }
    }
}
