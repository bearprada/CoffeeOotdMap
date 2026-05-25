import SwiftUI
import SwiftData

struct JournalTimelineView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \DailyLog.date, order: .reverse)
    private var allLogs: [DailyLog]
    
    @State private var searchText = ""
    @State private var logToEdit: DailyLog?
    @State private var selectedLogForDetail: DailyLog?
    @State private var isShowingAddSheet = false
    
    var filteredLogs: [DailyLog] {
        if searchText.isEmpty {
            return allLogs
        } else {
            return allLogs.filter { log in
                let notesMatch = log.moodNote.localizedCaseInsensitiveContains(searchText)
                let cafeMatch = log.cafeName?.localizedCaseInsensitiveContains(searchText) ?? false
                let drinkMatch = log.coffeeDrink?.localizedCaseInsensitiveContains(searchText) ?? false
                let tagMatch = log.ootdTags.contains(where: { $0.localizedCaseInsensitiveContains(searchText) })
                return notesMatch || cafeMatch || drinkMatch || tagMatch
            }
        }
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Search Bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(AppTheme.textLight)
                    TextField("搜尋心情隨筆、咖啡店或標籤...", text: $searchText)
                        .font(.system(size: 14))
                        .foregroundColor(AppTheme.textDark)
                    if !searchText.isEmpty {
                        Button {
                            searchText = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.gray.opacity(0.5))
                        }
                    }
                }
                .padding(10)
                .background(AppTheme.background)
                .cornerRadius(10)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color.white)
                .shadow(color: Color.black.opacity(0.02), radius: 3, x: 0, y: 1)
                
                // Timeline List
                ScrollView {
                    if filteredLogs.isEmpty {
                        emptyStateView
                    } else {
                        VStack(spacing: 0) {
                            ForEach(Array(filteredLogs.enumerated()), id: \.element.id) { index, log in
                                timelineRow(log: log, isLast: index == filteredLogs.count - 1)
                            }
                        }
                        .padding(.vertical, 16)
                    }
                }
                .background(AppTheme.background)
            }
            .navigationTitle("心情日記")
            .inlineNavigationBar()
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        isShowingAddSheet = true
                    } label: {
                        Image(systemName: "plus")
                            .foregroundColor(AppTheme.primary)
                            .fontWeight(.bold)
                    }
                }
            }
            .sheet(isPresented: $isShowingAddSheet) {
                AddEditLogView()
            }
            .sheet(item: $selectedLogForDetail) { log in
                OOTDDetailSheet(log: log)
            }
            .sheet(item: $logToEdit) { log in
                AddEditLogView(logToEdit: log)
            }
        }
    }
    
    @ViewBuilder
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Spacer(minLength: 120)
            Image(systemName: "doc.plaintext")
                .font(.system(size: 64, weight: .ultraLight))
                .foregroundColor(AppTheme.textLight.opacity(0.6))
            
            Text("還沒有日記記錄喔！")
                .font(.headline)
                .foregroundColor(AppTheme.textDark)
            
            Text("點擊右上角的「+」來記錄今日咖啡店、\n穿搭照片與心情小記吧。")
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
    private func timelineRow(log: DailyLog, isLast: Bool) -> some View {
        HStack(alignment: .top, spacing: 0) {
            // Left Node & Line
            VStack {
                Text(log.moodEmoji)
                    .font(.system(size: 26))
                    .frame(width: 42, height: 42)
                    .background(Color.white)
                    .clipShape(Circle())
                    .shadow(color: Color.black.opacity(0.06), radius: 4, x: 0, y: 2)
                    .overlay(
                        Circle().stroke(AppTheme.primary.opacity(0.2), lineWidth: 1.5)
                    )
                
                if !isLast {
                    Rectangle()
                        .fill(AppTheme.primary.opacity(0.15))
                        .frame(width: 1.5)
                        .frame(maxHeight: .infinity)
                } else {
                    Spacer(minLength: 24)
                }
            }
            .frame(width: 64)
            
            // Content Card
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(log.date.formatted(date: .abbreviated, time: .omitted))
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(AppTheme.textDark)
                        
                        Text(log.date.formatted(date: .omitted, time: .shortened))
                            .font(.system(size: 10))
                            .foregroundColor(AppTheme.textLight)
                    }
                    
                    Spacer()
                    
                    Menu {
                        Button {
                            selectedLogForDetail = log
                        } label: {
                            Label("查看詳細", systemImage: "eye")
                        }
                        
                        Button {
                            logToEdit = log
                        } label: {
                            Label("編輯內容", systemImage: "pencil")
                        }
                        
                        Button(role: .destructive) {
                            deleteLog(log)
                        } label: {
                            Label("刪除紀錄", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 12))
                            .foregroundColor(AppTheme.textLight)
                            .padding(6)
                            .background(Color.gray.opacity(0.05))
                            .clipShape(Circle())
                    }
                }
                
                if !log.moodNote.isEmpty {
                    Text(log.moodNote)
                        .font(.system(size: 13))
                        .foregroundColor(AppTheme.textDark)
                        .lineSpacing(3)
                        .lineLimit(3)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                
                // Mini attachment panel (Coffee / OOTD info)
                if log.hasCoffeeInfo || log.hasOOTDInfo {
                    HStack(spacing: 10) {
                        if let data = log.ootdImageData, let image = Image(platformImageData: data) {
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 44, height: 44)
                                .cornerRadius(6)
                                .clipped()
                        }
                        
                        if let cafeName = log.cafeName, !cafeName.isEmpty {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(cafeName)
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundColor(AppTheme.textDark)
                                    .lineLimit(1)
                                
                                HStack(spacing: 8) {
                                    if let drink = log.coffeeDrink, !drink.isEmpty {
                                        Text("☕️ \(drink)")
                                            .font(.system(size: 9))
                                            .foregroundColor(AppTheme.textLight)
                                            .lineLimit(1)
                                    }
                                    if log.rating > 0 {
                                        StarRatingView(rating: log.rating)
                                    }
                                }
                            }
                        } else if log.hasOOTDInfo {
                            VStack(alignment: .leading, spacing: 3) {
                                Text("今日穿搭風格")
                                    .font(.system(size: 10, weight: .semibold))
                                    .foregroundColor(AppTheme.textLight)
                                
                                Text(log.ootdTags.map { "#\($0)" }.joined(separator: " "))
                                    .font(.system(size: 9))
                                    .foregroundColor(AppTheme.primary)
                                    .lineLimit(1)
                            }
                        }
                        Spacer()
                    }
                    .padding(8)
                    .background(AppTheme.background.opacity(0.5))
                    .cornerRadius(8)
                }
            }
            .padding(12)
            .background(Color.white)
            .cornerRadius(14)
            .shadow(color: Color.black.opacity(0.015), radius: 5, x: 0, y: 2)
            .padding(.trailing, 16)
            .padding(.bottom, 16)
            .onTapGesture {
                selectedLogForDetail = log
            }
        }
    }
    
    private func deleteLog(_ log: DailyLog) {
        withAnimation {
            modelContext.delete(log)
            try? modelContext.save()
        }
    }
}

extension Optional where Wrapped == String {
    var isNilOrEmpty: Bool {
        return self == nil || self?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == true
    }
}
