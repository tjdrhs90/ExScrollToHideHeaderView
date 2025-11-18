//
//  ContentView.swift
//  ExScrollToHideHeaderView
//
//  Created by ssg on 11/17/25.
//

import SwiftUI

// https://www.youtube.com/watch?v=C6fO9jsaOBg
// 자동 숨김 헤더
// Auto-hiding Header
struct ContentView: View {
    @State private var naturalScrolloffset: CGFloat = 0
    @State private var lastNaturalOffset: CGFloat = 0
    @State private var headerOffset: CGFloat = 0
    @State private var isScrollingUp: Bool = false
    @State private var headerHeight: CGFloat = 0
    
    var body: some View {
        GeometryReader {
            let safeArea = $0.safeAreaInsets
            
            ScrollView(.vertical) {
                LazyVStack(spacing: 15) {
                    ForEach(1...50, id: \.self) { _ in
                        DummyView()
                    }
                }
                .padding()
            }
            .safeAreaInset(edge: .top, spacing: 0) {
                HeaderView()
                    .background(.background)
                    .offset(y: -headerOffset)
                    .onGeometryChange(
                        for: CGFloat.self,
                        of: { $0.size.height },
                        action: { headerHeight = $0 + safeArea.top }
                    )
            }
            .onScrollGeometryChange(for: CGFloat.self) { proxy in
                let maxHeight = proxy.contentSize.height - proxy.containerSize.height
                return max(min(proxy.contentOffset.y + headerHeight, maxHeight), 0)
            } action: { oldValue, newValue in
                let isScrollingUp = oldValue < newValue
                headerOffset = min(max(newValue - lastNaturalOffset, 0), headerHeight)
                self.isScrollingUp = isScrollingUp
                
                naturalScrolloffset = newValue
            }
            .onScrollPhaseChange({ oldPhase, newPhase in
                if !newPhase.isScrolling && (headerOffset != 0 || headerOffset != headerHeight) {
                    withAnimation(.snappy(duration: 0.25, extraBounce: 0)) {
                        if headerOffset > (headerHeight * 0.5) {
                            headerOffset = headerHeight
                        } else {
                            headerOffset = 0
                        }
                        
                        lastNaturalOffset = naturalScrolloffset - headerOffset
                    }
                }
            })
            .onChange(of: isScrollingUp, { oldValue, newValue in
                lastNaturalOffset = naturalScrolloffset - headerOffset
            })
//            .ignoresSafeArea(.container, edges: .top)
        }
    }
    @ViewBuilder
    func HeaderView() -> some View {
        RoundedRectangle(cornerRadius: 20)
            .fill(.yellow)
            .frame(height: 50)
            .padding(.horizontal)
    }
    
    func DummyView() -> some View {
        RoundedRectangle(cornerRadius: 20)
            .fill(.green)
            .frame(height: 200)
    }
}

#Preview {
    ContentView()
}
