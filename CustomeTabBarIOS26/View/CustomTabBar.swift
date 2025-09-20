//
//  CustomTabBar.swift
//  CustomeTabBarIOS26
//

import SwiftUI

enum TabItem: String, CaseIterable, Equatable {
    case recents = "Recents"
    case shared  = "Shared"
    case browse  = "Browse"
    
    var symbol: String {
        switch self {
        case .recents: return "clock.fill"
        case .shared:  return "folder.fill.badge.person.crop"
        case .browse:  return "folder.fill"
        }
    }
}

struct CustomTabBar: View {
    @Binding var activeTab: TabItem
    var showsSearchBar: Bool = false
    var onSearchBarExpanded: (Bool) -> ()
    var onSearchTextChanged: (String) -> ()
    
    // View state
    @GestureState private var isActive: Bool = false
    @State private var isInitalsOffsetSet = false
    @State private var dragOffset: CGFloat = 0
    @State private var lastDragOffset: CGFloat?
    
    // Search state
    @State private var isSearchExpanded = false
    @State private var searchText = ""
    @FocusState private var isKeyboardActive: Bool
    
    private var tabs: [TabItem] { Array(TabItem.allCases) }
    
    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let tabItemWidth  = max(min(size.width / CGFloat(tabs.count + (showsSearchBar ? 1 : 0)), 90), 60)
            let tabItemHeight: CGFloat = 56
            
            ZStack {
                if isInitalsOffsetSet {
                    let mainLayout = isKeyboardActive ? AnyLayout(ZStackLayout(alignment: .leading)) : AnyLayout(HStackLayout(spacing: 12))
                    
                    mainLayout {
                        let tabLayout = isSearchExpanded ? AnyLayout(ZStackLayout()) : AnyLayout(HStackLayout(spacing: 0))
        
                        Group {
                            if #available(iOS 17, *) {
                                tabLayout {
                                    tabButtons(tabItemWidth: tabItemWidth, tabItemHeight: tabItemHeight)
                                }
                                .background(alignment: .leading) {
                                    indicatorCapsule(width: tabItemWidth, height: tabItemHeight)
                                }
                            } else {
                                tabLayout {
                                    tabButtons(tabItemWidth: tabItemWidth, tabItemHeight: tabItemHeight)
                                }
                                .overlay(alignment: .leading) {
                                    indicatorCapsule(width: tabItemWidth, height: tabItemHeight)
                                        .allowsHitTesting(false)
                                }
                            }
                        }
                        .padding(3)
                        .background(TabBarBackground())
                        .overlay {
                            if isSearchExpanded {
                                Capsule()
                                    .foregroundStyle(.clear)
                                    .containerShape(.capsule)
                                    .onTapGesture {
                                        withAnimation {
                                            isSearchExpanded = false
                                            isKeyboardActive = false
                                            searchText = ""
                                        }
                                    }
                            }
                        }
                        .opacity(isKeyboardActive ? 0 : 1)
                        
                        if showsSearchBar {
                            ExpanableSearchBar(height: isSearchExpanded ? 45 : tabItemHeight)
                        }
                    }
                    .optionalGeometryGroup()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            .onAppear {
                guard !isInitalsOffsetSet else { return }
                
                let currentIndex = tabs.firstIndex(of: activeTab) ?? 0
                dragOffset = CGFloat(currentIndex) * tabItemWidth
                isInitalsOffsetSet = true
            }
        }
        .frame(height: 56)
        .padding(.horizontal, 25)
        .padding(.bottom, isKeyboardActive ? 10 : 0)
        .animation(.bouncy, value: dragOffset)
        .animation(.bouncy, value: isActive)
        .animation(.smooth, value: activeTab)
        .animation(.easeInOut(duration: 0.25), value: isKeyboardActive)
        .customOnChange(value: isKeyboardActive) { onSearchBarExpanded($0) }
        .customOnChange(value: searchText) { onSearchTextChanged($0) }
    }
    
    @ViewBuilder
    private func tabButtons(tabItemWidth: CGFloat, tabItemHeight: CGFloat) -> some View {
        let tabCount = max(tabs.count - 1, 0)
        
        ForEach(tabs, id: \.rawValue) { tab in
            VStack(spacing: 6) {
                Image(systemName: tab.symbol)
                    .font(.title2)
                    .symbolVariant(.fill)
                
                if !isSearchExpanded {
                    Text(tab.rawValue)
                        .font(.caption2)
                        .lineLimit(1)
                }
            }
            .foregroundStyle(activeTab == tab ? accentColor : Color.primary)
            .frame(width: isSearchExpanded ? 45 : tabItemWidth, height: isSearchExpanded ? 45 : tabItemHeight)
            .containerShape(.capsule)
            .opacity(isSearchExpanded ? (activeTab == tab ? 1 : 0) : 1)
            .simultaneousGesture(
                DragGesture(minimumDistance: 0)
                    .updating($isActive) { _, out, _ in
                        out = true
                    }
                    .onChanged { value in
                        if let last = lastDragOffset {
                            let next = last + value.translation.width
                            dragOffset = max(min(next, CGFloat(tabCount) * tabItemWidth), 0)
                        } else {
                            lastDragOffset = dragOffset
                        }
                    }
                    .onEnded { _ in
                        lastDragOffset = nil
                        let landing = Int((dragOffset / tabItemWidth).rounded())
                        if tabs.indices.contains(landing) {
                            dragOffset = CGFloat(landing) * tabItemWidth
                            activeTab = tabs[landing]
                        }
                    }
            )
            .simultaneousGesture(
                TapGesture()
                    .onEnded {
                        let idx = tabs.firstIndex(of: tab) ?? 0
                        activeTab = tab
                        dragOffset = CGFloat(idx) * tabItemWidth
                    }
            )
        }
    }
    
    @ViewBuilder
    private func indicatorCapsule(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            Capsule(style: .continuous)
                .stroke(.gray.opacity(0.25), lineWidth: 3)
                .opacity(isActive ? 1 : 0)
            
            Capsule(style: .continuous)
                .fill(.background)
        }
        .compositingGroup()
        .frame(width: width, height: height)
        .scaleEffect(isActive ? 1.3 : 1.0)
        .offset(x: isSearchExpanded ? 0 : dragOffset)
        .opacity(isSearchExpanded ? 0 : 1)
    }
    
    @ViewBuilder
    private func TabBarBackground() -> some View {
        ZStack {
            Capsule(style: .continuous)
                .stroke(.gray.opacity(0.25), lineWidth: 1.5)
            
            Capsule(style: .continuous)
                .fill(.background.opacity(0.8))
            
            Capsule(style: .continuous)
                .fill(.ultraThinMaterial)
        }
        .compositingGroup()
    }
    
    @ViewBuilder
    private func ExpanableSearchBar(height: CGFloat) -> some View {
        let searchLayout = isKeyboardActive ? AnyLayout(HStackLayout(spacing: 12)) : AnyLayout(ZStackLayout(alignment: .trailing))
        
        searchLayout {
            HStack(spacing: 12) {
                Image(systemName: "magnifyingglass")
                    .font(isSearchExpanded ? .body : .title2)
                    .foregroundStyle(isSearchExpanded ? .gray : Color.primary)
                    .frame(width: isSearchExpanded ? nil : height, height: height)
                    .onTapGesture {
                        withAnimation(.bouncy) { isSearchExpanded = true }
                    }
                    .allowsHitTesting(!isSearchExpanded)
                
                if isSearchExpanded {
                    TextField("Search ....", text: $searchText)
                        .focused($isKeyboardActive)
                }
            }
            .padding(.horizontal, isSearchExpanded ? 15 : 0)
            .background(TabBarBackground())
            .optionalGeometryGroup()
            .zIndex(1)
            
            Button {
                isKeyboardActive = false
                searchText = ""
                withAnimation { isSearchExpanded = false }
            } label: {
                Image(systemName: "xmark")
                    .font(.title2)
                    .foregroundStyle(Color.primary)
                    .frame(width: height, height: height)
                    .background(TabBarBackground())
            }
            .opacity(isKeyboardActive ? 1 : 0)
        }
    }
    
    var accentColor: Color { .blue }
}

extension View {
    @ViewBuilder
    func optionalGeometryGroup() -> some View {
        if #available(iOS 17, *) { self.geometryGroup() } else { self }
    }
    
    @ViewBuilder
    func customOnChange<T: Equatable>(value: T, result: @escaping (T) -> ()) -> some View {
        if #available(iOS 17, *) {
            self.onChange(of: value) { _, newValue in result(newValue) }
        } else {
            self.onChange(of: value) { newValue in result(newValue) }
        }
    }
}

#Preview { ContentView() }
