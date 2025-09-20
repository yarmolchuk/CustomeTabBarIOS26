//
//  ContentView.swift
//  CustomeTabBarIOS26
//

import SwiftUI

struct ContentView: View {
    @State private var activeTab: TabItem = .browse
    @State private var isSearchMode = false
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                if isSearchMode {
                    SearchView()
                        .transition(.opacity)
                } else {
                    switch activeTab {
                    case .recents:
                        RecentsView()
                            .transition(.opacity)
                    case .shared:
                        SharedView()
                            .transition(.opacity)
                    case .browse:
                        BrowseView()
                            .transition(.opacity)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .animation(.easeInOut, value: isSearchMode)
            .animation(.easeInOut, value: activeTab)
            
            CustomTabBar(activeTab: $activeTab, showsSearchBar: true) { expanded in
                isSearchMode = expanded
            } onSearchTextChanged: { searchText in }
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }
}

struct SearchView: View {
    var body: some View {
        VStack {
            Text("Search Screen")
                .font(.largeTitle)
                .padding()
        }
    }
}

struct RecentsView: View {
    var body: some View {
        VStack {
            Text("Recents Screen")
                .font(.largeTitle)
                .padding()
        }
    }
}

struct SharedView: View {
    var body: some View {
        VStack {
            Text("Shared Screen")
                .font(.largeTitle)
                .padding()
        }
    }
}

struct BrowseView: View {
    var body: some View {
        VStack {
            Text("Browse Screen")
                .font(.largeTitle)
                .padding()
        }
    }
}

#Preview {
    ContentView()
}
