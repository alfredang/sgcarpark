import CoreLocation
import SwiftUI

struct SearchBar: View {
    @Binding var text: String
    let isLoading: Bool
    let onSubmit: () -> Void
    let onRefresh: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)

            TextField("Postal code, mall, or place", text: $text)
                .textInputAutocapitalization(.words)
                .submitLabel(.search)
                .onSubmit(onSubmit)

            Button(action: onRefresh) {
                if isLoading {
                    ProgressView()
                        .controlSize(.small)
                } else {
                    Image(systemName: "arrow.clockwise")
                }
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Refresh availability")
        }
        .padding(.horizontal, 14)
        .frame(minHeight: 48)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .shadow(color: .black.opacity(0.12), radius: 14, y: 8)
    }
}

struct OverviewStrip: View {
    let availableLots: Int
    let carparkCount: Int
    let lastUpdated: String
    let nearest: Carpark?
    let onNearest: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            MetricPill(value: availableLots.formatted(), label: "lots")
            MetricPill(value: "\(carparkCount)", label: "sites")

            Text("Updated \(lastUpdated)")
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
                .lineLimit(1)

            Spacer(minLength: 0)

            Button(action: onNearest) {
                Label(nearest == nil ? "Nearest" : "Nearest", systemImage: "location.fill")
                    .labelStyle(.iconOnly)
                    .frame(width: 36, height: 36)
                    .background(Color.accentColor, in: Circle())
                    .foregroundStyle(.white)
            }
            .disabled(nearest == nil)
            .accessibilityLabel("Show nearest carpark")
        }
        .padding(10)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

struct MetricPill: View {
    let value: String
    let label: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(value)
                .font(.headline.monospacedDigit())
                .foregroundStyle(.primary)
            Text(label.uppercased())
                .font(.caption2.weight(.bold))
                .foregroundStyle(.secondary)
        }
        .frame(minWidth: 58, alignment: .leading)
    }
}

struct CarparkPin: View {
    let carpark: Carpark
    let isSelected: Bool

    var body: some View {
        VStack(spacing: 0) {
            Text(carpark.availableLots > 999 ? "999+" : "\(carpark.availableLots)")
                .font(.caption2.monospacedDigit().weight(.bold))
                .foregroundStyle(.white)
                .minimumScaleFactor(0.7)
                .frame(width: isSelected ? 50 : 42, height: isSelected ? 32 : 28)
                .background(pinColor, in: Capsule())
                .overlay {
                    Capsule()
                        .stroke(.white.opacity(0.9), lineWidth: 2)
                }

            Image(systemName: "triangle.fill")
                .font(.caption2)
                .foregroundStyle(pinColor)
                .rotationEffect(.degrees(180))
                .offset(y: -3)
        }
        .shadow(color: .black.opacity(0.25), radius: 5, y: 3)
        .scaleEffect(isSelected ? 1.12 : 1)
        .accessibilityLabel("\(carpark.title), \(carpark.availableLots) lots")
    }

    private var pinColor: Color {
        switch carpark.availabilityLevel {
        case .high: .green
        case .medium: .teal
        case .low: .orange
        case .full: .red
        }
    }
}

struct BottomCarparkPanel: View {
    let selected: Carpark?
    let nearest: Carpark?
    let userLocation: CLLocation?
    let onDirections: (Carpark) -> Void

    private var displayed: Carpark? {
        selected ?? nearest
    }

    var body: some View {
        Group {
            if let displayed {
                CarparkDetailCard(
                    carpark: displayed,
                    distance: displayed.distance(from: userLocation),
                    isNearest: displayed == nearest,
                    onDirections: { onDirections(displayed) }
                )
            } else {
                EmptyStateCard()
            }
        }
    }
}

struct CarparkDetailCard: View {
    let carpark: Carpark
    let distance: CLLocationDistance?
    let isNearest: Bool
    let onDirections: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 8) {
                        if isNearest {
                            Label("Nearest", systemImage: "location.fill")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.blue)
                        }

                        Text(carpark.availabilityLevel.label)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(statusColor)
                    }

                    Text(carpark.title)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(2)

                    Text(carpark.subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 0) {
                    Text(carpark.availableLots.formatted())
                        .font(.system(.title2, design: .rounded, weight: .bold))
                        .monospacedDigit()
                    Text(carpark.lotType.label)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            HStack(spacing: 12) {
                Label(distanceText, systemImage: "point.topleft.down.curvedto.point.bottomright.up")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Spacer()

                Button(action: onDirections) {
                    Label("Directions", systemImage: "arrow.triangle.turn.up.right.diamond.fill")
                        .font(.headline)
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(16)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: .black.opacity(0.16), radius: 18, y: 10)
    }

    private var distanceText: String {
        guard let distance else { return "Distance unavailable" }
        if distance < 1000 {
            return "\(Int(distance.rounded())) m away"
        }
        return String(format: "%.1f km away", distance / 1000)
    }

    private var statusColor: Color {
        switch carpark.availabilityLevel {
        case .high: .green
        case .medium: .teal
        case .low: .orange
        case .full: .red
        }
    }
}

struct EmptyStateCard: View {
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "parkingsign.circle.fill")
                .font(.title2)
                .foregroundStyle(.blue)

            VStack(alignment: .leading, spacing: 2) {
                Text("Find available parking")
                    .font(.headline)
                Text("Search a place or allow location access for the nearest carpark.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
        }
        .padding(16)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: .black.opacity(0.16), radius: 18, y: 10)
    }
}
