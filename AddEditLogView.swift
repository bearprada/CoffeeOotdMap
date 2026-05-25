import SwiftUI
import SwiftData
import PhotosUI
import MapKit

struct AddEditLogView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    var logToEdit: DailyLog?
    var coordinateToPin: CLLocationCoordinate2D?
    
    // Form fields
    @State private var date = Date()
    
    // Mood fields
    @State private var selectedMood = "😊"
    @State private var moodNote = ""
    
    // OOTD fields
    @State private var selectedPhotoItem: PhotosPickerItem? = nil
    @State private var ootdImageData: Data? = nil
    @State private var newTagString = ""
    @State private var ootdTags: [String] = []
    
    // Coffee details
    @State private var cafeName = ""
    @State private var cafeAddress = ""
    @State private var latitude: Double? = nil
    @State private var longitude: Double? = nil
    @State private var coffeeDrink = ""
    @State private var rating = 0
    
    // Coffee shop search state
    @State private var searchQuery = ""
    @State private var searchResults: [MKMapItem] = []
    @State private var isSearchingLocation = false
    @State private var showSearchResults = false
    
    private let availableMoods = ["😊", "☕️", "🥳", "😴", "🌿", "✨", "🌧️", "🧸", "🍰", "💼"]
    private let suggestedTags = ["Casual", "Vintage", "Chic", "Minimalist", "Sporty", "Y2K", "Elegant"]
    
    var body: some View {
        NavigationStack {
            Form {
                // Section 1: Mood & Date
                Section {
                    DatePicker("紀錄日期", selection: $date, displayedComponents: [.date, .hourAndMinute])
                        .tint(AppTheme.primary)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("選擇今天的心情")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(AppTheme.textDark)
                        
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 10) {
                            ForEach(availableMoods, id: \.self) { emoji in
                                Text(emoji)
                                    .font(.title)
                                    .frame(width: 44, height: 44)
                                    .background(selectedMood == emoji ? AppTheme.primary.opacity(0.15) : Color.clear)
                                    .cornerRadius(22)
                                    .overlay(
                                        Circle().stroke(selectedMood == emoji ? AppTheme.primary : Color.clear, lineWidth: 1.5)
                                    )
                                    .onTapGesture {
                                        selectedMood = emoji
                                    }
                                    .animation(.spring(response: 0.25, dampingFraction: 0.8), value: selectedMood)
                            }
                        }
                    }
                    .padding(.vertical, 8)
                    
                    VStack(alignment: .leading, spacing: 6) {
                        Text("寫下一小段的心情筆記")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(AppTheme.textDark)
                        
                        TextField("今天的心情故事與感觸...", text: $moodNote, axis: .vertical)
                            .lineLimit(4...8)
                            .padding(8)
                            .background(AppTheme.background)
                            .cornerRadius(8)
                            .font(.system(size: 14))
                    }
                    .padding(.vertical, 4)
                } header: {
                    Text("心情與小記")
                }
                
                // Section 2: OOTD
                Section {
                    VStack(alignment: .leading, spacing: 10) {
                        PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                            if let data = ootdImageData, let image = Image(platformImageData: data) {
                                VStack {
                                    image
                                        .resizable()
                                        .aspectRatio(contentMode: .fit)
                                        .frame(maxHeight: 200)
                                        .cornerRadius(8)
                                    
                                    Label("更換穿搭照片", systemImage: "photo.on.rectangle.angled")
                                        .font(.caption)
                                        .foregroundColor(AppTheme.primary)
                                }
                                .frame(maxWidth: .infinity)
                            } else {
                                VStack(spacing: 12) {
                                    Image(systemName: "hanger")
                                        .font(.system(size: 40))
                                        .foregroundColor(AppTheme.textLight)
                                    Text("點選此處上傳今日 OOTD")
                                        .font(.subheadline)
                                        .foregroundColor(AppTheme.textLight)
                                }
                                .frame(maxWidth: .infinity)
                                .frame(height: 140)
                                .background(AppTheme.background)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(style: StrokeStyle(lineWidth: 1, dash: [4]))
                                        .foregroundColor(AppTheme.textLight.opacity(0.5))
                                )
                            }
                        }
                        .onChange(of: selectedPhotoItem) { newItem in
                            Task {
                                if let data = try? await newItem?.loadTransferable(type: Data.self) {
                                    await MainActor.run {
                                        ootdImageData = data
                                    }
                                }
                            }
                        }
                        
                        if ootdImageData != nil {
                            Button(role: .destructive) {
                                ootdImageData = nil
                                selectedPhotoItem = nil
                            } label: {
                                Label("移除穿搭照片", systemImage: "trash")
                                    .font(.caption)
                                    .frame(maxWidth: .infinity)
                            }
                        }
                        
                        Divider()
                        
                        // Tag pills and entry
                        VStack(alignment: .leading, spacing: 8) {
                            Text("穿搭風格標籤")
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundColor(AppTheme.textDark)
                            
                            if !ootdTags.isEmpty {
                                FlowLayout(spacing: 6) {
                                    ForEach(ootdTags, id: \.self) { tag in
                                        HStack(spacing: 4) {
                                            Text("#\(tag)")
                                                .font(.caption)
                                                .fontWeight(.medium)
                                            Button {
                                                ootdTags.removeAll(where: { $0 == tag })
                                            } label: {
                                                Image(systemName: "xmark.circle.fill")
                                                    .font(.system(size: 10))
                                                    .foregroundColor(AppTheme.primary.opacity(0.7))
                                            }
                                        }
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 5)
                                        .background(AppTheme.primary.opacity(0.1))
                                        .foregroundColor(AppTheme.primary)
                                        .cornerRadius(8)
                                    }
                                }
                            }
                            
                            // Preset Tag suggestions
                            FlowLayout(spacing: 6) {
                                ForEach(suggestedTags.filter { !ootdTags.contains($0) }, id: \.self) { tag in
                                    Button {
                                        withAnimation(.spring(response: 0.2, dampingFraction: 0.8)) {
                                            ootdTags.append(tag)
                                        }
                                    } label: {
                                        Text("+\(tag)")
                                            .font(.system(size: 11))
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 4)
                                            .background(Color.gray.opacity(0.08))
                                            .foregroundColor(.gray)
                                            .cornerRadius(6)
                                    }
                                }
                            }
                            
                            // Custom tag input
                            HStack {
                                TextField("自訂標籤 (如: 復古, 街頭)", text: $newTagString, onCommit: addNewTag)
                                    .font(.system(size: 13))
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                                
                                Button {
                                    addNewTag()
                                } label: {
                                    Image(systemName: "plus.circle.fill")
                                        .foregroundColor(AppTheme.primary)
                                        .font(.title3)
                                }
                            }
                        }
                    }
                    .padding(.vertical, 6)
                } header: {
                    Text("穿搭牆 OOTD")
                }
                
                // Section 3: Coffee Shop Details
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("咖啡店定位與點單記錄 (選填)")
                            .font(.caption)
                            .foregroundColor(AppTheme.textLight)
                        
                        // Local search for coffee
                        HStack {
                            TextField("搜尋咖啡店名稱...", text: $searchQuery)
                                .font(.system(size: 13))
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                            
                            Button {
                                searchCoffeeShop()
                            } label: {
                                if isSearchingLocation {
                                    ProgressView()
                                        .frame(width: 24, height: 24)
                                } else {
                                    Text("搜尋")
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundColor(AppTheme.primary)
                                }
                            }
                        }
                        
                        if showSearchResults && !searchResults.isEmpty {
                            VStack(alignment: .leading, spacing: 0) {
                                ForEach(searchResults.prefix(4), id: \.self) { item in
                                    Button {
                                        selectSearchItem(item)
                                    } label: {
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(item.name ?? "咖啡店")
                                                .font(.system(size: 12, weight: .semibold))
                                                .foregroundColor(AppTheme.textDark)
                                            Text(item.placemark.title ?? "")
                                                .font(.system(size: 9))
                                                .foregroundColor(AppTheme.textLight)
                                                .lineLimit(1)
                                        }
                                        .padding(.vertical, 8)
                                        .padding(.horizontal, 6)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                    }
                                    Divider()
                                }
                            }
                            .background(AppTheme.background)
                            .cornerRadius(8)
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.gray.opacity(0.2), lineWidth: 1))
                        }
                        
                        if !cafeName.isEmpty {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("已選定的咖啡廳：")
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundColor(AppTheme.textLight)
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(cafeName)
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundColor(AppTheme.textDark)
                                    if !cafeAddress.isEmpty {
                                        Text(cafeAddress)
                                            .font(.system(size: 10))
                                            .foregroundColor(AppTheme.textLight)
                                    }
                                }
                                .padding(8)
                                .background(AppTheme.primary.opacity(0.05))
                                .cornerRadius(8)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                
                                Button(role: .destructive) {
                                    clearCafeSelection()
                                } label: {
                                    Text("清除定位")
                                        .font(.caption)
                                }
                            }
                            .padding(.top, 4)
                        }
                        
                        Divider()
                            .padding(.vertical, 4)
                        
                        // Drink ordered
                        VStack(alignment: .leading, spacing: 6) {
                            Text("今天喝了什麼 / 點了什麼")
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundColor(AppTheme.textDark)
                            
                            TextField("如：冰美式、肉桂捲", text: $coffeeDrink)
                                .font(.system(size: 13))
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                        }
                        
                        // Rating star selector
                        VStack(alignment: .leading, spacing: 6) {
                            Text("咖啡評價")
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundColor(AppTheme.textDark)
                            
                            HStack(spacing: 8) {
                                ForEach(1...5, id: \.self) { index in
                                    Image(systemName: index <= rating ? "star.fill" : "star")
                                        .font(.title2)
                                        .foregroundColor(index <= rating ? AppTheme.accent : Color.gray.opacity(0.3))
                                        .onTapGesture {
                                            withAnimation(.easeInOut(duration: 0.15)) {
                                                rating = index
                                            }
                                        }
                                }
                                if rating > 0 {
                                    Button {
                                        rating = 0
                                    } label: {
                                        Image(systemName: "arrow.counterclockwise.circle.fill")
                                            .foregroundColor(.gray)
                                            .font(.subheadline)
                                    }
                                    .padding(.leading, 8)
                                }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .padding(.vertical, 4)
                } header: {
                    Text("咖啡地圖資訊")
                }
            }
            .background(AppTheme.background)
            .navigationTitle(logToEdit == nil ? "新增心情與穿搭日記" : "編輯日記")
            .inlineNavigationBar()
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                    .foregroundColor(AppTheme.textLight)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("儲存") {
                        saveLog()
                    }
                    .foregroundColor(AppTheme.primary)
                    .fontWeight(.bold)
                }
            }
            .onAppear(perform: initializeForm)
        }
    }
    
    private func initializeForm() {
        if let log = logToEdit {
            date = log.date
            selectedMood = log.moodEmoji
            moodNote = log.moodNote
            ootdImageData = log.ootdImageData
            ootdTags = log.ootdTags
            cafeName = log.cafeName ?? ""
            cafeAddress = log.cafeAddress ?? ""
            latitude = log.latitude
            longitude = log.longitude
            coffeeDrink = log.coffeeDrink ?? ""
            rating = log.rating
        } else if let coord = coordinateToPin {
            latitude = coord.latitude
            longitude = coord.longitude
            // Pre-fill coordinate lookup
            reverseGeocode(coord)
        }
    }
    
    private func addNewTag() {
        let trimmed = newTagString.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty && !ootdTags.contains(trimmed) {
            withAnimation {
                ootdTags.append(trimmed)
                newTagString = ""
            }
        }
    }
    
    private func searchCoffeeShop() {
        guard !searchQuery.isEmpty else { return }
        isSearchingLocation = true
        showSearchResults = true
        
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = searchQuery + " coffee"
        
        let search = MKLocalSearch(request: request)
        search.start { response, error in
            DispatchQueue.main.async {
                self.isSearchingLocation = false
                if let response = response {
                    self.searchResults = response.mapItems
                } else {
                    self.searchResults = []
                }
            }
        }
    }
    
    private func selectSearchItem(_ item: MKMapItem) {
        cafeName = item.name ?? "咖啡店"
        cafeAddress = item.placemark.title ?? ""
        latitude = item.placemark.coordinate.latitude
        longitude = item.placemark.coordinate.longitude
        
        showSearchResults = false
        searchQuery = ""
    }
    
    private func clearCafeSelection() {
        cafeName = ""
        cafeAddress = ""
        latitude = nil
        longitude = nil
    }
    
    private func reverseGeocode(_ coordinate: CLLocationCoordinate2D) {
        let location = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
        let geocoder = CLGeocoder()
        geocoder.reverseGeocodeLocation(location) { placemarks, error in
            if let placemark = placemarks?.first {
                DispatchQueue.main.async {
                    self.cafeName = placemark.name ?? "地圖選定位置"
                    self.cafeAddress = [
                        placemark.subThoroughfare,
                        placemark.thoroughfare,
                        placemark.locality
                    ].compactMap { $0 }.joined(separator: " ")
                }
            }
        }
    }
    
    private func saveLog() {
        let finalCafeName = cafeName.isEmpty ? nil : cafeName
        let finalCafeAddress = cafeAddress.isEmpty ? nil : cafeAddress
        let finalCoffeeDrink = coffeeDrink.isEmpty ? nil : coffeeDrink
        
        if let log = logToEdit {
            // Update existing
            log.date = date
            log.moodEmoji = selectedMood
            log.moodNote = moodNote
            log.ootdImageData = ootdImageData
            log.ootdTags = ootdTags
            log.cafeName = finalCafeName
            log.cafeAddress = finalCafeAddress
            log.latitude = latitude
            log.longitude = longitude
            log.coffeeDrink = finalCoffeeDrink
            log.rating = rating
        } else {
            // Create new
            let newLog = DailyLog(
                date: date,
                cafeName: finalCafeName,
                cafeAddress: finalCafeAddress,
                latitude: latitude,
                longitude: longitude,
                coffeeDrink: finalCoffeeDrink,
                rating: rating,
                ootdImageData: ootdImageData,
                ootdTags: ootdTags,
                moodEmoji: selectedMood,
                moodNote: moodNote
            )
            modelContext.insert(newLog)
        }
        
        try? modelContext.save()
        dismiss()
    }
}
