import SwiftUI
import MapKit
import SwiftData

struct CoffeeMapView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<DailyLog> { $0.latitude != nil && $0.longitude != nil }, sort: \DailyLog.date, order: .reverse)
    private var logs: [DailyLog]
    
    @State private var position: MapCameraPosition = .automatic
    @State private var selectedLog: DailyLog?
    @State private var isShowingAddView = false
    @State private var newCoordinate: CLLocationCoordinate2D?
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                // Background Map
                Map(position: $position) {
                    ForEach(logs) { log in
                        if let lat = log.latitude, let lon = log.longitude {
                            Annotation(log.cafeName ?? "未知咖啡店", coordinate: CLLocationCoordinate2D(latitude: lat, longitude: lon)) {
                                Button {
                                    withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
                                        selectedLog = log
                                        // Center map slightly offset so the popup is visible
                                        position = .region(MKCoordinateRegion(
                                            center: CLLocationCoordinate2D(latitude: lat - 0.003, longitude: lon),
                                            span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
                                        ))
                                    }
                                } label: {
                                    Text(log.moodEmoji)
                                        .font(.title2)
                                        .padding(8)
                                        .background(AppTheme.primary.opacity(0.12))
                                        .background(Color.white)
                                        .clipShape(Circle())
                                        .overlay(
                                            Circle()
                                                .stroke(AppTheme.primary, lineWidth: 2)
                                        )
                                        .shadow(color: .black.opacity(0.15), radius: 6, x: 0, y: 3)
                                }
                            }
                        }
                    }
                }
                .mapStyle(.standard(elevation: .realistic))
                .ignoresSafeArea(edges: .top)
                
                // Blur layer or overlay card for selected cafe
                if let log = selectedLog {
                    selectedLogCard(log)
                        .transition(.asymmetric(
                            insertion: .move(edge: .bottom).combined(with: .opacity),
                            removal: .move(edge: .bottom).combined(with: .opacity)
                        ))
                        .zIndex(2)
                }
                
                // Add Entry FAB
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button {
                            newCoordinate = nil
                            isShowingAddView = true
                        } label: {
                            Image(systemName: "plus")
                                .font(.title.bold())
                                .foregroundColor(.white)
                                .frame(width: 60, height: 60)
                                .background(AppTheme.primary)
                                .clipShape(Circle())
                                .shadow(color: AppTheme.primary.opacity(0.3), radius: 8, x: 0, y: 4)
                        }
                        .padding(.trailing, 24)
                        .padding(.bottom, selectedLog == nil ? 24 : 290)
                    }
                }
            }
            .navigationTitle("咖啡足跡")
            .inlineNavigationBar()
            .sheet(isPresented: $isShowingAddView) {
                AddEditLogView()
            }
            .onAppear {
                centerOnAllPins()
            }
        }
    }
    
    private func centerOnAllPins() {
        guard !logs.isEmpty else { return }
        
        let coords = logs.compactMap { log -> CLLocationCoordinate2D? in
            guard let lat = log.latitude, let lon = log.longitude else { return nil }
            return CLLocationCoordinate2D(latitude: lat, longitude: lon)
        }
        
        guard !coords.isEmpty else { return }
        
        if coords.count == 1 {
            let lat = coords[0].latitude
            let lon = coords[0].longitude
            position = .region(MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: lat - 0.003, longitude: lon),
                span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
            ))
        } else {
            position = .automatic
        }
    }
    
    @ViewBuilder
    private func selectedLogCard(_ log: DailyLog) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(log.cafeName ?? "咖啡店")
                        .font(.headline)
                        .foregroundColor(AppTheme.textDark)
                    
                    if let address = log.cafeAddress, !address.isEmpty {
                        Label(address, systemImage: "mappin.and.ellipse")
                            .font(.caption)
                            .foregroundColor(AppTheme.textLight)
                            .lineLimit(1)
                    }
                }
                Spacer()
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                        selectedLog = nil
                    }
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray.opacity(0.4))
                        .font(.title3)
                }
            }
            
            Divider()
            
            HStack(spacing: 16) {
                // Outfit Image
                if let data = log.ootdImageData, let image = Image(platformImageData: data) {
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 80, height: 80)
                        .cornerRadius(12)
                        .clipped()
                } else {
                    VStack(spacing: 4) {
                        Image(systemName: "hanger")
                            .font(.system(size: 22))
                            .foregroundColor(AppTheme.textLight)
                        Text("無穿搭記錄")
                            .font(.system(size: 10))
                            .foregroundColor(AppTheme.textLight)
                    }
                    .frame(width: 80, height: 80)
                    .background(AppTheme.background)
                    .cornerRadius(12)
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    if let drink = log.coffeeDrink, !drink.isEmpty {
                        Text("☕️ \(drink)")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(AppTheme.textDark)
                    } else if log.rating > 0 {
                        Text("☕️ 咖啡點評")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(AppTheme.textDark)
                    }
                    
                    if log.rating > 0 {
                        StarRatingView(rating: log.rating)
                    }
                    
                    HStack {
                        Text(log.moodEmoji)
                            .font(.footnote)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(AppTheme.accent.opacity(0.15))
                            .cornerRadius(10)
                        
                        Text(log.date.formatted(date: .abbreviated, time: .omitted))
                            .font(.caption2)
                            .foregroundColor(AppTheme.textLight)
                    }
                }
                Spacer()
            }
            
            if !log.moodNote.isEmpty {
                Text(log.moodNote)
                    .font(.footnote)
                    .foregroundColor(AppTheme.textDark)
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(AppTheme.background)
                    .cornerRadius(10)
                    .lineLimit(2)
            }
            
            // Edit Button
            NavigationLink {
                AddEditLogView(logToEdit: log)
            } label: {
                Text("查看與編輯詳細日記")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(AppTheme.primary)
                    .cornerRadius(12)
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.12), radius: 12, x: 0, y: -4)
        .padding(.horizontal, 16)
        .padding(.bottom, 24)
    }
}
