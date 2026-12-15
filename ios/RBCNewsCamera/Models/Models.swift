import Foundation

struct RBCNewsResponse: Codable {
    let generated_at: String?
    let hero_story: RBCArticle?
    let articles: [RBCArticle]?
    let markets: MarketsContainer?
}

struct RBCArticle: Identifiable, Codable, Hashable {
    var id: String { link ?? title }
    let title: String
    let link: String?
    let date: String?
    let time: String?
    let category: String
    let orig_category: String?
    let image: String?
    let anons: String?
    let summary: String?
    let full_text: String?
    let read_time: String?
    let views: Int?
    let ai_summary: String?
    
    var displaySummary: String {
        summary ?? anons ?? ""
    }
    
    var displayDate: String {
        date ?? time ?? ""
    }
}

struct MarketsContainer: Codable, Hashable {
    let moex_stocks: [StockAsset]?
    let us_stocks: [StockAsset]?
    let crypto: [StockAsset]?
}

struct StockAsset: Identifiable, Codable, Hashable {
    var id: String { ticker ?? symbol ?? name }
    let ticker: String?
    let symbol: String?
    let name: String
    let price: Double?
    let price_usd: Double?
    let price_rub: Double?
    let change_pct: Double?
    let currency: String?
    let market: String?
    let sector: String?
    let sparkline: [Double]?
    let history: [Double]?
    let high: Double?
    let low: Double?
    let volume: Double?
    
    var displayTicker: String {
        ticker ?? symbol ?? name
    }
    
    var currentPrice: Double {
        price ?? price_usd ?? price_rub ?? 0.0
    }
    
    var safeChangePct: Double {
        change_pct ?? 0.0
    }
    
    var displayCurrency: String {
        currency ?? (price_usd != nil ? "$" : "₽")
    }
    
    var chartPoints: [Double] {
        if let s = sparkline, s.count > 1 { return s }
        if let h = history, h.count > 1 { return h }
        let p = currentPrice > 0 ? currentPrice : 100.0
        return [p * 0.985, p * 0.992, p * 0.988, p * 1.005, p * 0.998, p]
    }
}
