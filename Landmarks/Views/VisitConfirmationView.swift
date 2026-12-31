//
//  VisitConfirmationView.swift
//  Landmarks
//

import SwiftUI

/// Demonstrates the pop-to-root pattern.
/// This view receives a path binding and can clear it to return to root.
struct VisitConfirmationView: View {
    let landmark: Landmark
    @Binding var path: [Screen]
    @Environment(\.reservationService) private var reservationService
    @State private var visitDate: Date?

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            // Success Icon
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 80))
                .foregroundStyle(.green)

            VStack(spacing: 8) {
                Text("Visit Scheduled!")
                    .font(.title)
                    .fontWeight(.bold)

                Text("You're all set to visit \(landmark.name)\(visitDate.map { " on \($0.formatted(date: .long, time: .omitted))" } ?? "").")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            Spacer()

            // Done button - pops to root
            Button {
                path = []  // Pop to root
            } label: {
                Text("Done")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.blue)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .padding(.horizontal)
            .padding(.bottom, 32)
        }
        .navigationTitle("Confirmation")
        .navigationBarBackButtonHidden()
        .onAppear {
            guard visitDate == nil else { return }
            let tomorrow = Date.now.addingTimeInterval(24 * 60 * 60)
            visitDate = try? reservationService.create(landmark.id, tomorrow, 1, "").date
        }
        .toolbar(.hidden, for: .tabBar)
    }
}

#Preview {
    @Previewable @State var path: [Screen] = []

    NavigationStack {
        VisitConfirmationView(
            landmark: Landmark.sampleData[0],
            path: $path
        )
    }
    .services(.preview)
}
