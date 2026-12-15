import SwiftUI

struct ArticleDetailView: View {
    let article: RBCArticle
    @ObservedObject var apiService: APIService
    @Environment(\.dismiss) var dismiss
    
    var isCurrentSpeaking: Bool {
        apiService.isSpeaking && apiService.speakingArticleId == article.id
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    // Category & Date
                    HStack {
                        Text(article.category.uppercased())
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.red)
                            .cornerRadius(6)
                        
                        Spacer()
                        
                        Text(article.displayDate)
                            .font(.system(size: 12, design: .monospaced))
                            .foregroundColor(.gray)
                    }
                    
                    // Title
                    Text(article.title)
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)
                        .lineSpacing(4)
                    
                    // Audio Narration Button
                    Button(action: {
                        apiService.speak(article: article)
                    }) {
                        HStack(spacing: 10) {
                            Image(systemName: isCurrentSpeaking ? "pause.circle.fill" : "speaker.wave.3.fill")
                                .font(.system(size: 20))
                                .foregroundColor(.red)
                            Text(isCurrentSpeaking ? "Остановить озвучку" : "Слушать новость (ИИ голос)")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.white)
                            Spacer()
                        }
                        .padding(14)
                        .background(Color.white.opacity(0.08))
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(isCurrentSpeaking ? Color.red : Color.white.opacity(0.12), lineWidth: 1)
                        )
                    }
                    
                    // Image
                    if let img = article.image, let url = URL(string: img) {
                        AsyncImage(url: url) { phase in
                            switch phase {
                            case .success(let image):
                                image.resizable()
                                    .scaledToFill()
                                    .frame(maxWidth: .infinity, maxHeight: 220)
                                    .cornerRadius(14)
                                    .clipped()
                            default:
                                Rectangle()
                                    .fill(Color.white.opacity(0.05))
                                    .frame(height: 180)
                                    .cornerRadius(14)
                            }
                        }
                    }
                    
                    // Summary Block
                    Text(article.displaySummary)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color.white.opacity(0.9))
                        .lineSpacing(6)
                        .padding(14)
                        .background(Color.white.opacity(0.04))
                        .cornerRadius(10)
                    
                    // Full text
                    if let full = article.full_text, !full.isEmpty {
                        Text(full)
                            .font(.system(size: 15))
                            .foregroundColor(Color.white.opacity(0.85))
                            .lineSpacing(7)
                    }
                }
                .padding(20)
            }
            .background(Color(red: 0.05, green: 0.06, blue: 0.09).ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Закрыть") {
                        apiService.stopSpeaking()
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
            }
        }
    }
}
