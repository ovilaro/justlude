import MosaicCore
import SwiftUI

/// The category badge on a cover: category colour background, 4 pt padding,
/// bottom-left radius 12 and the white category glyph (docs/ios-plan.md §9.2).
struct CategoryRibbon: View {
    let category: ItemCategory

    var body: some View {
        Image(category.glyphName)
            .renderingMode(.template)
            .resizable()
            .scaledToFit()
            .frame(width: 22, height: 22)
            .foregroundStyle(.white)
            .padding(4)
            .background(Color(category.ribbonBackgroundName))
            .clipShape(UnevenRoundedRectangle(bottomLeadingRadius: 12))
            .accessibilityLabel(Strings.categoryName(category))
    }
}

extension ItemCategory {
    /// The glyph shared by the ribbon, the filter rows and search rows
    /// (docs/ios-plan.md §7.1) — vector template images from `Assets.xcassets`.
    var glyphName: String {
        switch self {
        case .game: "CategoryVideoGame"
        case .book: "CategoryBook"
        }
    }

    /// The ribbon fill from `assets/icon/ribbons/colors.json`.
    var ribbonBackgroundName: String {
        switch self {
        case .game: "RibbonVideoGameBackground"
        case .book: "RibbonBookBackground"
        }
    }
}

#Preview {
    HStack(spacing: 24) {
        CategoryRibbon(category: .game)
        CategoryRibbon(category: .book)
    }
    .padding()
}
