import SwiftUI

struct MainView: View {
    
    @StateObject private var quoteVM: QuoteViewModel
    @StateObject private var settingsVM: SettingsViewModel
    @StateObject private var reflectVM: ReflectViewModel
    @StateObject private var knowledgeVM: KnowledgeViewModel
    
    @StateObject private var favoritesManager: FavoritesManager
    @StateObject private var sessionManager: SessionManager
    
    @State private var currentInspiration: InspirationType = .none
    
    init() {
        let sManager = SessionManager()
        _sessionManager = StateObject(wrappedValue: sManager)
        
        let fManager = FavoritesManager(sessionManager: sManager)
        _favoritesManager = StateObject(wrappedValue: fManager)
        
        _quoteVM = StateObject(wrappedValue: QuoteViewModel())
        _settingsVM = StateObject(wrappedValue: SettingsViewModel())
        _reflectVM = StateObject(wrappedValue: ReflectViewModel())
        _knowledgeVM = StateObject(wrappedValue: KnowledgeViewModel())
        
    }
    
    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            
            VStack(spacing: 0) {
                
                ZStack {
                    Group {
                        switch currentInspiration {
                        case .none:
                            AnyView(
                                WelcomePlaceholderView()
                                    .transition(.opacity)
                            )
                        case .settings:
                            AnyView(
                                SettingsView()
                                    .transition(.opacity)
                            )
                        case .quote:
                            AnyView(
                                QuoteContentView(viewModel: quoteVM)
                                    .transition(.opacity)
                            )
                        case .reflect:
                            AnyView(
                                ReflectView()
                                    .transition(.opacity)
                            )
                        case .knowledge:
                            AnyView(
                                KnowledgeView()
                                    .transition(.opacity)
                            )
                        case .favorites:
                            AnyView(
                                FavoritesView()
                                    .transition(.opacity)
                            )
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    
                    VStack {
                        Button(action: {
                            withAnimation(.easeInOut) {
                                currentInspiration = .settings
                            }
                        }) {
                            Image(systemName: InspirationType.settings.iconName)
                                .font(.system(size: 28))
                                .foregroundColor(.gray)
                                .padding(.top, 5)
                                .padding(.leading, 20)
                        }
                        .padding(.top, 10)
                        Spacer()
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    
                    if currentInspiration != .none {
                        VStack {
                            Button(action: {
                                withAnimation(.easeInOut) {
                                    currentInspiration = .none
                                }
                            }) {
                                Image(systemName: "house.fill")
                                    .font(.system(size: 28))
                                    .foregroundColor(.teal)
                                    .padding(.top, 5)
                                    .padding(.trailing, 20)
                            }
                            .padding(.top, 10)
                            Spacer()
                        }
                        .frame(maxWidth: .infinity, alignment: .trailing)
                    }
                }
                
                
                HStack {
                    ForEach(InspirationType.allCases.filter { $0 != .none && $0 != .settings }, id: \.self) { type in
                        TabBarButton(type: type, currentSelection: $currentInspiration)
                    }
                }
                .padding(.horizontal, 10)
                .frame(height: 70)
                .background(
                    Color.white
                        .shadow(color: Color.gray.opacity(0.15), radius: 5, x: 0, y: -2)
                )
                .padding(.bottom, 5)
            }
        }
        .environmentObject(sessionManager)
        .environmentObject(quoteVM)
        .environmentObject(settingsVM)
        .environmentObject(reflectVM)
        .environmentObject(knowledgeVM)
        .environmentObject(favoritesManager)
    }
}
