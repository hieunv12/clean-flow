import SwiftUI

/// The leading sidebar — grouped navigation with system sidebar styling.
struct SidebarView: View {
    @Binding var selection: SidebarRoute?

    var body: some View {
        List(selection: $selection) {
            Section {
                ForEach(SidebarRoute.primary) { route in
                    SidebarRow(route: route)
                }
            }

            Section("Storage") {
                ForEach(SidebarRoute.secondary) { route in
                    SidebarRow(route: route)
                }
            }

            Section {
                ForEach(SidebarRoute.footer) { route in
                    SidebarRow(route: route)
                }
            }
        }
        .listStyle(.sidebar)
        .navigationSplitViewColumnWidth(min: 212, ideal: 236, max: 300)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            SidebarBrand()
        }
    }
}

private struct SidebarRow: View {
    let route: SidebarRoute

    var body: some View {
        Label {
            Text(route.title)
        } icon: {
            Image(systemName: route.symbol)
                .foregroundStyle(route.tint.color)
        }
        .tag(route)
        .accessibilityLabel(route.title)
    }
}

/// Lightweight brand lockup pinned at the foot of the sidebar — clear of the
/// window's traffic-light controls at the top.
private struct SidebarBrand: View {
    var body: some View {
        VStack(spacing: 0) {
            Divider()
            HStack(spacing: Spacing.sm) {
                Image(systemName: "wind")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.tint)
                Text("CleanFlow")
                    .font(.subheadline.weight(.medium))
                Spacer()
            }
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.sm)
        }
        .background(.bar)
    }
}
