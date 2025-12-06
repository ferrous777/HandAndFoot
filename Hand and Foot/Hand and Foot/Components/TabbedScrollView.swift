//
//  TabbedScrollView.swift
//  Hand and Foot
//
//  Created by ChatGPT on 12/2/25.
//

import SwiftUI

struct TabbedScrollView<Content: View, Selection: Hashable>: View {
    var items: [Selection]
    @Binding var selection: Selection
    var height: CGFloat
    @ViewBuilder var content: (Selection, Bool) -> Content
    
    @State private var currentIndex: Int = 0
    
    init(
        items: [Selection],
        selection: Binding<Selection>,
        height: CGFloat = 100,
        @ViewBuilder content: @escaping (Selection, Bool) -> Content
    ) {
        self.items = items
        self._selection = selection
        self.height = height
        self.content = content
        
        if let initialIndex = items.firstIndex(where: { $0 == selection.wrappedValue }) {
            _currentIndex = State(initialValue: initialIndex)
        }
    }
    
    var body: some View {
        Group {
            if !items.isEmpty {
                TabView(selection: $currentIndex) {
                    ForEach(0..<items.count, id: \.self) { index in
                        content(items[index], selection == items[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .frame(height: height)
            }
        }
        .id(items.count) // Force refresh when item count changes
        .onChange(of: items.count) { oldCount, newCount in
            if currentIndex >= newCount && newCount > 0 {
                currentIndex = newCount - 1
            } else if currentIndex < 0 && newCount > 0 {
                currentIndex = 0
            }
        }
        .onChange(of: currentIndex) { oldValue, newValue in
            if newValue < items.count && newValue >= 0 {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                    selection = items[newValue]
                }
            }
        }
        .onChange(of: selection) { oldValue, newValue in
            if let index = items.firstIndex(where: { $0 == newValue }), index != currentIndex {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                    currentIndex = index
                }
            }
        }
    }
}

