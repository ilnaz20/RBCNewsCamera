import Foundation
import AVFoundation

@MainActor
class APIService: ObservableObject {
    @Published var articles: [RBCArticle] = []
    @Published var heroArticle: RBCArticle?
    @Published var stocks: [StockAsset] = []
    @Published var isLoading: Bool = false
    @Published var selectedCategory: String = "Все"
    @Published var isSpeaking: Bool = false
    @Published var speakingArticleId: String?
    @Published var lastUpdated: String = ""
    
    private let speechSynthesizer = AVSpeechSynthesizer()
    private var speechDelegate: SpeechDelegateHandler?
    
    init() {
        speechDelegate = SpeechDelegateHandler { [weak self] in
            Task { @MainActor in
                self?.isSpeaking = false
                self?.speakingArticleId = nil
            }
        }
        speechSynthesizer.delegate = speechDelegate
        
        loadBundledData()
        
        Task {
            await fetchData()
        }
    }
    
    private func applyResponse(_ response: RBCNewsResponse) {
        if let hero = response.hero_story {
            self.heroArticle = hero
        }
        if let arts = response.articles, !arts.isEmpty {
            self.articles = arts
        }
        
        var allStocks: [StockAsset] = []
        if let moex = response.markets?.moex_stocks { allStocks.append(contentsOf: moex) }
        if let us = response.markets?.us_stocks { allStocks.append(contentsOf: us) }
        if let crypto = response.markets?.crypto { allStocks.append(contentsOf: crypto) }
        if !allStocks.isEmpty {
            self.stocks = allStocks
        }
        
        if let gen = response.generated_at {
            self.lastUpdated = gen
        }
    }
    
    private func loadBundledData() {
        if let bundleUrl = Bundle.main.url(forResource: "rbc_data", withExtension: "json") {
            do {
                let data = try Data(contentsOf: bundleUrl)
                let response = try JSONDecoder().decode(RBCNewsResponse.self, from: data)
                applyResponse(response)
                print("Loaded bundled RBC data successfully: \(self.articles.count) articles, \(self.stocks.count) stocks")
            } catch {
                print("Failed to decode bundled rbc_data.json: \(error)")
            }
        } else {
            print("rbc_data.json not found in main bundle")
        }
    }
    
    func fetchData() async {
        isLoading = true
        guard let url = URL(string: "https://ai.iloveputinnnn.ru/rbc/rbc_data.json") else {
            isLoading = false
            return
        }
        
        do {
            var request = URLRequest(url: url)
            request.cachePolicy = .reloadIgnoringLocalCacheData
            request.timeoutInterval = 10
            
            let (data, _) = try await URLSession.shared.data(for: request)
            let response = try JSONDecoder().decode(RBCNewsResponse.self, from: data)
            applyResponse(response)
            self.isLoading = false
            print("Fetched remote RBC data successfully: \(self.articles.count) articles, \(self.stocks.count) stocks")
        } catch {
            print("Fetch error: \(error)")
            self.isLoading = false
        }
    }
    
    var filteredArticles: [RBCArticle] {
        if selectedCategory == "Все" {
            return articles
        }
        return articles.filter { $0.category.localizedCaseInsensitiveContains(selectedCategory) }
    }
    
    func speak(article: RBCArticle) {
        if isSpeaking && speakingArticleId == article.id {
            speechSynthesizer.stopSpeaking(at: .immediate)
            isSpeaking = false
            speakingArticleId = nil
            return
        }
        
        speechSynthesizer.stopSpeaking(at: .immediate)
        let textToRead = "\(article.title). \(article.displaySummary). \(article.full_text ?? "")"
        let utterance = AVSpeechUtterance(string: textToRead)
        utterance.voice = AVSpeechSynthesisVoice(language: "ru-RU")
        utterance.rate = 0.52
        utterance.pitchMultiplier = 1.0
        
        isSpeaking = true
        speakingArticleId = article.id
        speechSynthesizer.speak(utterance)
    }
    
    func stopSpeaking() {
        speechSynthesizer.stopSpeaking(at: .immediate)
        isSpeaking = false
        speakingArticleId = nil
    }
}

class SpeechDelegateHandler: NSObject, AVSpeechSynthesizerDelegate {
    let onFinish: () -> Void
    init(onFinish: @escaping () -> Void) {
        self.onFinish = onFinish
    }
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        onFinish()
    }
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        onFinish()
    }
}
