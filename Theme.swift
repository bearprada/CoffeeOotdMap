import SwiftUI

struct AppTheme {
    static let primary = Color(red: 0.45, green: 0.28, blue: 0.16)      // Warm Espresso
    static let secondary = Color(red: 0.68, green: 0.52, blue: 0.38)    // Latte Brown
    static let accent = Color(red: 0.88, green: 0.65, blue: 0.43)       // Caramel Gold
    static let background = Color(red: 0.98, green: 0.97, blue: 0.95)   // Warm Milk Cream
    static let cardBackground = Color.white
    static let textDark = Color(red: 0.20, green: 0.15, blue: 0.12)     // Dark Chocolate
    static let textLight = Color(red: 0.55, green: 0.50, blue: 0.46)    // Ash Brown
    
    #if canImport(UIKit)
    static var uiPrimary: UIColor {
        UIColor(red: 0.45, green: 0.28, blue: 0.16, alpha: 1.0)
    }
    #endif
}

#if canImport(UIKit)
import UIKit
typealias PlatformImage = UIImage
#elseif canImport(AppKit)
import AppKit
typealias PlatformImage = NSImage
#endif

extension Image {
    init?(platformImageData data: Data) {
        #if canImport(UIKit)
        if let uiImage = UIImage(data: data) {
            self.init(uiImage: uiImage)
        } else {
            return nil
        }
        #elseif canImport(AppKit)
        if let nsImage = NSImage(data: data) {
            self.init(nsImage: nsImage)
        } else {
            return nil
        }
        #endif
    }
}

extension View {
    func premiumCardStyle() -> some View {
        self.padding()
            .background(AppTheme.cardBackground)
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 4)
    }
    
    func inlineNavigationBar() -> some View {
        #if os(iOS)
        return self.navigationBarTitleDisplayMode(.inline)
        #else
        return self
        #endif
    }
}

struct StarRatingView: View {
    let rating: Int
    var maxRating = 5
    var activeColor = AppTheme.accent
    var inactiveColor = Color.gray.opacity(0.3)
    
    var body: some View {
        HStack(spacing: 4) {
            ForEach(1...maxRating, id: \.self) { index in
                Image(systemName: "star.fill")
                    .foregroundColor(index <= rating ? activeColor : inactiveColor)
                    .font(.caption)
            }
        }
    }
}

struct FlowLayout: Layout {
    var spacing: CGFloat
    
    init(spacing: CGFloat = 8) {
        self.spacing = spacing
    }
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: LayoutSubviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 320
        var height: CGFloat = 0
        var currentX: CGFloat = 0
        var currentY: CGFloat = 0
        var maxRowHeight: CGFloat = 0
        
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentX + size.width > width {
                // New row
                currentX = 0
                currentY += maxRowHeight + spacing
                maxRowHeight = 0
            }
            maxRowHeight = max(maxRowHeight, size.height)
            currentX += size.width + spacing
        }
        
        height = currentY + maxRowHeight
        return CGSize(width: width, height: height)
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: LayoutSubviews, cache: inout ()) {
        let width = bounds.width
        var currentX = bounds.minX
        var currentY = bounds.minY
        var maxRowHeight: CGFloat = 0
        
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentX + size.width > width + bounds.minX {
                // Move to next row
                currentX = bounds.minX
                currentY += maxRowHeight + spacing
                maxRowHeight = 0
            }
            subview.place(at: CGPoint(x: currentX, y: currentY), proposal: ProposedViewSize(size))
            maxRowHeight = max(maxRowHeight, size.height)
            currentX += size.width + spacing
        }
    }
}
