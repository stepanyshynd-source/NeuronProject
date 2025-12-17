import SwiftUI

struct FavoritesView: View {
    @EnvironmentObject var favoritesManager: FavoritesManager
    @State private var isQuotesExpanded: Bool = false
    @State private var isReflectExpanded: Bool = false
    @State private var isKnowledgeExpanded: Bool = false
    
    var quoteFavorites: [FavoriteItem] {
        favoritesManager.favorites.filter { $0.type == .quote }
    }
    var reflectFavorites: [FavoriteItem] {
        favoritesManager.favorites.filter { $0.type == .reflect }
    }
    var knowledgeFavorites: [FavoriteItem] {
        favoritesManager.favorites.filter { $0.type == .knowledge }
    }
    
    var isFavoritesEmpty: Bool {
        favoritesManager.favorites.isEmpty
    }
    
    var body: some View {
        NavigationView {
            Group {
                if isFavoritesEmpty {
                    VStack(spacing: 15) {
                        Image(systemName: "heart.circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.teal)
                        
                        Text("Вибране")
                            .font(.title2)
                            .foregroundColor(.black)
                        
                        Text("Тут з'являться ваші збережені ідеї, цитати або факти.")
                            .font(.callout)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 50)
                    }
                } else {
                    List {
                        if !quoteFavorites.isEmpty {
                            DisclosureGroup(
                                "Цитати (\(quoteFavorites.count))",
                                isExpanded: $isQuotesExpanded
                            ) {
                                ForEach(quoteFavorites) { item in
                                    FavoriteItemRow(item: item)
                                }
                                .onDelete { indexSet in
                                    deleteItems(at: indexSet, in: quoteFavorites)
                                }
                            }
                        }
                        
                        if !reflectFavorites.isEmpty {
                            DisclosureGroup(
                                "Питання для Рефлексії (\(reflectFavorites.count))",
                                isExpanded: $isReflectExpanded
                            ) {
                                ForEach(reflectFavorites) { item in
                                    FavoriteItemRow(item: item)
                                }
                                .onDelete { indexSet in
                                    deleteItems(at: indexSet, in: reflectFavorites)
                                }
                            }
                        }
                        
                        if !knowledgeFavorites.isEmpty {
                            DisclosureGroup(
                                "Факти з Доміно Знань (\(knowledgeFavorites.count))",
                                isExpanded: $isKnowledgeExpanded
                            ) {
                                ForEach(knowledgeFavorites) { item in
                                    FavoriteItemRow(item: item)
                                }
                                .onDelete { indexSet in
                                    deleteItems(at: indexSet, in: knowledgeFavorites)
                                }
                            }
                        }
                    }
                    .listStyle(InsetGroupedListStyle())
                    .navigationTitle("Вибране")
                    .toolbar {
                       
                    }
                }
            }
        }
    }
    
    func deleteItems(at offsets: IndexSet, in list: [FavoriteItem]) {
        let itemsToRemove = offsets.map { list[$0] }
        
        for item in itemsToRemove {
            favoritesManager.remove(item: item)
        }
    }
}

struct FavoriteItemRow: View {
    let item: FavoriteItem
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            
            Text(item.content)
                .font(.body)
                .foregroundColor(.black)
                .lineLimit(nil)
                .fixedSize(horizontal: false, vertical: true) 
            
            if let author = item.originalAuthor, !author.isEmpty {
                Text("— \(author)")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
        .padding(.vertical, 5)
    }
}
