//
//  ConflictResolutionView.swift
//  Landmarks
//
//  Presents sync conflicts to the user for manual resolution.
//

import SwiftUI

struct ConflictResolutionView: View {
    let conflict: SyncEngine.Conflict
    let onResolve: (Resolution) -> Void

    enum Resolution {
        case keepLocal
        case keepRemote
    }

    var body: some View {
        VStack(spacing: 20) {
            Text("Sync Conflict")
                .font(.headline)

            Text("This reservation was modified both locally and on the server.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            HStack(spacing: 16) {
                // Local version
                VStack(alignment: .leading, spacing: 8) {
                    Label("Your Version", systemImage: "iphone")
                        .font(.caption.bold())
                    Text(conflict.localNotes)
                        .font(.body)
                    Text(conflict.localDate, style: .date)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(.blue.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 12))

                // Remote version
                VStack(alignment: .leading, spacing: 8) {
                    Label("Server Version", systemImage: "cloud")
                        .font(.caption.bold())
                    Text(conflict.remoteNotes)
                        .font(.body)
                    Text(conflict.remoteDate, style: .date)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(.green.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }

            HStack(spacing: 16) {
                Button("Keep Mine") {
                    onResolve(.keepLocal)
                }
                .buttonStyle(.borderedProminent)

                Button("Keep Server") {
                    onResolve(.keepRemote)
                }
                .buttonStyle(.bordered)
            }
        }
        .padding()
    }
}
