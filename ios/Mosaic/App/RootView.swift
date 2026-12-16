import MosaicCore
import SwiftUI

/// The IOS4 shell: four tabs, each status tab owning its `NavigationStack`.
/// IOS5 fills the three status tabs with `CollectionView`; IOS8 expands Settings.
/// The theme preference is applied here so every tab follows it.
///
/// The bar is **always visible**, including on a pushed detail, and a status
/// change pops the detail and selects the new status tab (QA round 3, option c;
/// round 4 #2): the bar never animates on push or pop, so a slow interactive pop
/// cannot desynchronise it, the detail never lingers while the item has left its
/// shelf, and the shelf follows the item.
///
/// Since QA round 5 #1 a status change does nothing automatic: the detail stays
/// open with the new status and, once the user goes back, the item is simply no
/// longer on the old shelf. Round 4's automatic tab switch (and the pop) were
/// reverted after trying them on the device.
struct RootView: View {
    @Environment(AppEnvironment.self) private var app
    @State private var selection: AppTab = .bucket(.notStarted)

    var body: some View {
        TabView(selection: $selection) {
            bucket(.notStarted, symbol: "tray.full")
            bucket(.inProgress, symbol: "eye")
            bucket(.finished, symbol: "archivebox")

            SettingsView(transfer: app.repository)
                .tag(AppTab.settings)
                .tabItem { Label(Strings.settings, systemImage: "gearshape") }
        }
        .tint(.mosaicAccent)
        .preferredColorScheme(app.settings.theme.colorScheme)
        .tabBarMinimizeBehavior(.onScrollDown)
    }

    private func bucket(_ status: ItemStatus, symbol: String) -> some View {
        NavigationStack {
            CollectionView(
                status: status,
                repository: app.repository,
                searchService: app.search,
                details: app.details,
                images: app.images
            )
        }
        .tag(AppTab.bucket(status))
        .tabItem {
            Label(Strings.statusTitle(status), systemImage: symbol)
        }
    }

}

private enum AppTab: Hashable {
    case bucket(ItemStatus)
    case settings
}
