import MapKit
import SwiftUI

struct CarparkMapView: View {
    @StateObject private var viewModel = CarparkMapViewModel()
    @StateObject private var locationService = LocationService()
    @Environment(\.openURL) private var openURL

    var body: some View {
        ZStack(alignment: .top) {
            Map(position: $viewModel.cameraPosition, selection: $viewModel.selectedCarpark) {
                UserAnnotation()

                ForEach(viewModel.visibleCarparks) { carpark in
                    Annotation(carpark.title, coordinate: carpark.coordinate) {
                        CarparkPin(carpark: carpark, isSelected: carpark == viewModel.selectedCarpark)
                    }
                    .tag(carpark)
                }
            }
            .mapStyle(.standard(elevation: .realistic))
            .mapControls {
                MapCompass()
                MapPitchToggle()
                MapScaleView()
                MapUserLocationButton()
            }
            .ignoresSafeArea()

            VStack(spacing: 12) {
                SearchBar(
                    text: $viewModel.searchText,
                    isLoading: viewModel.isLoading,
                    onSubmit: { Task { await viewModel.search() } },
                    onRefresh: { Task { await viewModel.load() } }
                )

                OverviewStrip(
                    availableLots: viewModel.totalAvailableLots,
                    carparkCount: viewModel.visibleCarparks.count,
                    lastUpdated: viewModel.lastUpdatedText,
                    nearest: viewModel.nearestCarpark(to: locationService.userLocation),
                    onNearest: { viewModel.selectNearest(to: locationService.userLocation) }
                )
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
        }
        .safeAreaInset(edge: .bottom) {
            BottomCarparkPanel(
                selected: viewModel.selectedCarpark,
                nearest: viewModel.nearestCarpark(to: locationService.userLocation),
                userLocation: locationService.userLocation,
                onDirections: openDirections
            )
            .padding(.horizontal, 16)
            .padding(.bottom, 8)
        }
        .task {
            locationService.requestLocation()
            await viewModel.load()
        }
        .alert("Unable to update carparks", isPresented: .constant(viewModel.errorMessage != nil)) {
            Button("OK") { viewModel.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }

    private func openDirections(to carpark: Carpark) {
        let urlString = "http://maps.apple.com/?daddr=\(carpark.latitude),\(carpark.longitude)&dirflg=d"
        guard let url = URL(string: urlString) else { return }
        openURL(url)
    }
}

#Preview {
    CarparkMapView()
}
