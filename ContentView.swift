import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0
    
#if canImport(UIKit)
    init() {
        // Modern custom tab bar appearance with warm tint
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor.white
        
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
        UITabBar.appearance().unselectedItemTintColor = UIColor.lightGray
    }
#endif
    
    var body: some View {
        TabView(selection: $selectedTab) {
            CoffeeMapView()
                .tabItem {
                    Label("咖啡地圖", systemImage: "map.fill")
                }
                .tag(0)
            
            OOTDGalleryView()
                .tabItem {
                    Label("每日穿搭", systemImage: "hanger")
                }
                .tag(1)
            
            JournalTimelineView()
                .tabItem {
                    Label("心情日記", systemImage: "heart.text.square.fill")
                }
                .tag(2)
        }
        .tint(AppTheme.primary)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: DailyLog.self, inMemory: true)
}
