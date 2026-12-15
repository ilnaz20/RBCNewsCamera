import SwiftUI

struct ContentView: View {
    @StateObject private var apiService = APIService()
    @State private var selectedArticle: RBCArticle?
    @State private var selectedStock: StockAsset?
    
    let categories = ["Все", "Экономика", "Финансы", "Технологии & ИИ", "Рынки", "Политика", "Общество"]
    
    var body: some View {
        ZStack {
            Color(red: 0.04, green: 0.05, blue: 0.07).ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Camera HUD
                CameraHUDView()
                    .frame(height: 48)
                
                // Categories
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(categories, id: \.self) { cat in
                            Button(action: {
                                apiService.selectedCategory = cat
                            }) {
                                Text(cat)
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(apiService.selectedCategory == cat ? .white : .gray)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 7)
                                    .background(apiService.selectedCategory == cat ? Color.red : Color.white.opacity(0.06))
                                    .cornerRadius(20)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 20)
                                            .stroke(apiService.selectedCategory == cat ? Color.red : Color.white.opacity(0.1), lineWidth: 1)
                                    )
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                }
                
                // Main News Stream
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        // Stocks horizontal carousel
                        if !apiService.stocks.isEmpty {
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    Text("📊 Котировки & Акции")
                                        .font(.system(size: 15, weight: .bold))
                                        .foregroundColor(.white)
                                    Spacer()
                                    Text("РБК Инвестиции")
                                        .font(.system(size: 11, design: .monospaced))
                                        .foregroundColor(.gray)
                                }
                                .padding(.horizontal, 16)
                                
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 12) {
                                        ForEach(apiService.stocks) { stock in
                                            StockCardView(stock: stock) {
                                                selectedStock = stock
                                            }
                                            .frame(width: 170)
                                        }
                                    }
                                    .padding(.horizontal, 16)
                                }
                            }
                        }
                        
                        // Hero Story
                        if let hero = apiService.heroArticle {
                            VStack(alignment: .leading, spacing: 12) {
                                if let img = hero.image, let url = URL(string: img) {
                                    AsyncImage(url: url) { phase in
                                        switch phase {
                                        case .success(let image):
                                            image.resizable()
                                                .scaledToFill()
                                                .frame(maxWidth: .infinity, maxHeight: 190)
                                                .cornerRadius(14)
                                                .clipped()
                                        default:
                                            Rectangle()
                                                .fill(Color.white.opacity(0.05))
                                                .frame(height: 160)
                                                .cornerRadius(14)
                                        }
                                    }
                                }
                                
                                HStack {
                                    Text(hero.category.uppercased())
                                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 3)
                                        .background(Color.red)
                                        .cornerRadius(4)
                                    Text(hero.displayDate)
                                        .font(.system(size: 11, design: .monospaced))
                                        .foregroundColor(.gray)
                                }
                                
                                Text(hero.title)
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.white)
                                    .lineLimit(3)
                                
                                Text(hero.displaySummary)
                                    .font(.system(size: 13))
                                    .foregroundColor(.gray)
                                    .lineLimit(2)
                            }
                            .padding(14)
                            .background(Color.white.opacity(0.05))
                            .cornerRadius(16)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color.white.opacity(0.12), lineWidth: 1)
                            )
                            .padding(.horizontal, 16)
                            .onTapGesture {
                                selectedArticle = hero
                            }
                        }
                        
                        // Feed Articles
                        VStack(spacing: 12) {
                            ForEach(apiService.filteredArticles) { art in
                                HStack(spacing: 14) {
                                    VStack(alignment: .leading, spacing: 6) {
                                        HStack {
                                            Text(art.category)
                                                .font(.system(size: 10, weight: .bold))
                                                .foregroundColor(.red)
                                            Text(art.displayDate)
                                                .font(.system(size: 10, design: .monospaced))
                                                .foregroundColor(.gray)
                                        }
                                        Text(art.title)
                                            .font(.system(size: 14, weight: .semibold))
                                            .foregroundColor(.white)
                                            .lineLimit(2)
                                    }
                                    Spacer()
                                    if let img = art.image, let url = URL(string: img) {
                                        AsyncImage(url: url) { phase in
                                            if let image = phase.image {
                                                image.resizable()
                                                    .scaledToFill()
                                                    .frame(width: 70, height: 55)
                                                    .cornerRadius(8)
                                                    .clipped()
                                            }
                                        }
                                        .frame(width: 70, height: 55)
                                    }
                                }
                                .padding(12)
                                .background(Color.white.opacity(0.03))
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.white.opacity(0.07), lineWidth: 1)
                                )
                                .onTapGesture {
                                    selectedArticle = art
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                    .padding(.top, 8)
                    .padding(.bottom, 30)
                }
            }
            
            // Camera Corner Reticles
            CornerReticles()
        }
        .sheet(item: $selectedArticle) { art in
            ArticleDetailView(article: art, apiService: apiService)
        }
        .sheet(item: $selectedStock) { stock in
            StockDetailModalView(stock: stock)
        }
    }
}
