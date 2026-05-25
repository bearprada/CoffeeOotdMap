import SwiftUI
import SwiftData

struct OOTDGalleryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \DailyLog.date, order: .reverse)
    private var allLogs: [DailyLog]
    
    @State private var selectedTag: String = "全部"
    @State private var selectedLog: DailyLog?
    
    // Extract all unique tags across all outfits
    var availableTags: [String] {
        var tagsSet = Set<String>()
        for log in allLogs {
            for tag in log.ootdTags {
                let trimmed = tag.trimmingCharacters(in: .whitespacesAndNewlines)
                if !trimmed.isEmpty {
                    tagsSet.insert(trimmed)
                }
            }
        }
        return ["全部"] + tagsSet.sorted()
    }
    
    // Filter logs that have OOTD photo
    var filteredLogs: [DailyLog] {
        let logsWithPhotos = allLogs.filter { $0.ootdImageData != nil }
        if selectedTag == "全部" {
            return logsWithPhotos
        } else {
            return logsWithPhotos.filter { $0.ootdTags.contains(selectedTag) }
        }
    }
    
    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Top Tag Selector
                if availableTags.count > 1 {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(availableTags, id: \.self) { tag in
                                Button {
                                    withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
                                        selectedTag = tag
                                    }
                                } label: {
                                    Text(tag)
                                        .font(.system(size: 13, weight: .medium))
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 8)
                                        .background(selectedTag == tag ? AppTheme.primary : Color.white)
                                        .foregroundColor(selectedTag == tag ? .white : AppTheme.textDark)
                                        .cornerRadius(20)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 20)
                                                .stroke(selectedTag == tag ? Color.clear : AppTheme.background, lineWidth: 1)
                                        )
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                    }
                    .background(Color.white)
                    .shadow(color: Color.black.opacity(0.02), radius: 4, x: 0, y: 2)
                }
                
                // Content Scroll Grid
                ScrollView {
                    if filteredLogs.isEmpty {
                        emptyStateView
                    } else {
                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(filteredLogs) { log in
                                ootdCard(log)
                            }
                        }
                        .padding(12)
                    }
                }
                .background(AppTheme.background)
            }
            .navigationTitle("每日穿搭")
            .inlineNavigationBar()
            .sheet(item: $selectedLog) { log in
                OOTDDetailSheet(log: log)
            }
        }
    }
    
    @ViewBuilder
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Spacer(minLength: 120)
            Image(systemName: "hanger")
                .font(.system(size: 64, weight: .ultraLight))
                .foregroundColor(AppTheme.textLight.opacity(0.6))
            
            Text("還沒有穿搭記錄呢！")
                .font(.headline)
                .foregroundColor(AppTheme.textDark)
            
            Text("在新增日記時，上傳你今天的穿搭照片，\n即可在此處建立你的風格穿搭牆。")
                .font(.caption)
                .foregroundColor(AppTheme.textLight)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .padding(.horizontal, 40)
            
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }
    
    @ViewBuilder
    private func ootdCard(_ log: DailyLog) -> some View {
        Button {
            selectedLog = log
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                // Photo container
                if let data = log.ootdImageData, let image = Image(platformImageData: data) {
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(height: 200)
                        .clipped()
                        .cornerRadius(12)
                        .overlay(
                            // Date Overlay
                            VStack {
                                HStack {
                                    Spacer()
                                    Text(log.date.formatted(.dateTime.month().day()))
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 3)
                                        .background(Color.black.opacity(0.35))
                                        .cornerRadius(6)
                                        .padding(6)
                                }
                                Spacer()
                            }
                        )
                }
                
                // Tags
                if !log.ootdTags.isEmpty {
                    HStack(spacing: 4) {
                        ForEach(log.ootdTags.prefix(2), id: \.self) { tag in
                            Text("#\(tag)")
                                .font(.system(size: 9, weight: .medium))
                                .foregroundColor(AppTheme.primary)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(AppTheme.primary.opacity(0.08))
                                .cornerRadius(4)
                        }
                        if log.ootdTags.count > 2 {
                            Text("+\(log.ootdTags.count - 2)")
                                .font(.system(size: 8))
                                .foregroundColor(AppTheme.textLight)
                        }
                    }
                }
                
                // Cafe visited details
                if let cafe = log.cafeName, !cafe.isEmpty {
                    HStack(spacing: 4) {
                        Image(systemName: "cup.and.saucer.fill")
                            .font(.system(size: 9))
                            .foregroundColor(AppTheme.secondary)
                        Text(cafe)
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(AppTheme.textDark)
                            .lineLimit(1)
                    }
                }
                
                // Mood Note and Emoji
                HStack(spacing: 4) {
                    Text(log.moodEmoji)
                        .font(.caption)
                    if !log.moodNote.isEmpty {
                        Text(log.moodNote)
                            .font(.system(size: 10))
                            .foregroundColor(AppTheme.textLight)
                            .lineLimit(1)
                    }
                }
            }
            .padding(8)
            .background(Color.white)
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.03), radius: 6, x: 0, y: 3)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct OOTDDetailSheet: View {
    @Environment(\.dismiss) private var dismiss
    let log: DailyLog
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Outfit Image
                    if let data = log.ootdImageData, let image = Image(platformImageData: data) {
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(maxHeight: 460)
                            .cornerRadius(16)
                            .shadow(color: .black.opacity(0.08), radius: 10, x: 0, y: 5)
                            .padding(.horizontal, 16)
                    }
                    
                    VStack(alignment: .leading, spacing: 16) {
                        // Header
                        HStack(alignment: .center) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(log.date.formatted(date: .long, time: .omitted))
                                    .font(.title3)
                                    .fontWeight(.bold)
                                    .foregroundColor(AppTheme.textDark)
                                
                                Text(log.date.formatted(date: .omitted, time: .shortened))
                                    .font(.caption)
                                    .foregroundColor(AppTheme.textLight)
                            }
                            Spacer()
                            Text(log.moodEmoji)
                                .font(.system(size: 44))
                        }
                        .padding(.horizontal, 4)
                        
                        // Tag flow
                        if !log.ootdTags.isEmpty {
                            FlowLayout(spacing: 8) {
                                ForEach(log.ootdTags, id: \.self) { tag in
                                    Text("#\(tag)")
                                        .font(.caption)
                                        .fontWeight(.semibold)
                                        .foregroundColor(AppTheme.primary)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(AppTheme.primary.opacity(0.08))
                                        .cornerRadius(10)
                                }
                            }
                        }
                        
                        Divider()
                        
                        // Associated Cafe Visit Info
                        if let cafe = log.cafeName, !cafe.isEmpty {
                            VStack(alignment: .leading, spacing: 10) {
                                Label("拜訪的咖啡廳", systemImage: "cup.and.saucer.fill")
                                    .font(.subheadline)
                                    .fontWeight(.bold)
                                    .foregroundColor(AppTheme.primary)
                                
                                VStack(alignment: .leading, spacing: 6) {
                                    HStack {
                                        Text(cafe)
                                            .font(.body)
                                            .fontWeight(.bold)
                                            .foregroundColor(AppTheme.textDark)
                                        Spacer()
                                        if log.rating > 0 {
                                            StarRatingView(rating: log.rating)
                                        }
                                    }
                                    
                                    if let drink = log.coffeeDrink, !drink.isEmpty {
                                        Text("品嚐點單: \(drink)")
                                            .font(.footnote)
                                            .foregroundColor(AppTheme.textLight)
                                    }
                                    
                                    if let address = log.cafeAddress, !address.isEmpty {
                                        Text("地址: \(address)")
                                            .font(.system(size: 11))
                                            .foregroundColor(AppTheme.textLight)
                                            .lineLimit(1)
                                    }
                                }
                                .padding(12)
                                .background(AppTheme.background)
                                .cornerRadius(12)
                            }
                        }
                        
                        // Diary notes
                        if !log.moodNote.isEmpty {
                            VStack(alignment: .leading, spacing: 10) {
                                Label("今日心情隨筆", systemImage: "square.and.pencil")
                                    .font(.subheadline)
                                    .fontWeight(.bold)
                                    .foregroundColor(AppTheme.primary)
                                
                                Text(log.moodNote)
                                    .font(.body)
                                    .foregroundColor(AppTheme.textDark)
                                    .lineSpacing(5)
                                    .padding(14)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(AppTheme.background)
                                    .cornerRadius(12)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                }
                .padding(.vertical, 16)
            }
            .navigationTitle("穿搭日記詳情")
            .inlineNavigationBar()
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("關閉") {
                        dismiss()
                    }
                    .foregroundColor(AppTheme.primary)
                }
            }
        }
    }
}
