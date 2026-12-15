import SwiftUI

struct BezierCurveShape: Shape {
    let points: [Double]
    let fillArea: Bool
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        guard points.count > 1 else { return path }
        
        let minVal = points.min() ?? 0
        let maxVal = points.max() ?? 1
        let range = max(maxVal - minVal, 0.001)
        
        let stepX = rect.width / CGFloat(points.count - 1)
        
        func point(for index: Int) -> CGPoint {
            let norm = (points[index] - minVal) / range
            let y = rect.height - CGFloat(norm) * (rect.height - 6) - 3
            return CGPoint(x: CGFloat(index) * stepX, y: y)
        }
        
        let p0 = point(for: 0)
        path.move(to: p0)
        
        for i in 1..<points.count {
            let prev = point(for: i - 1)
            let curr = point(for: i)
            let midX = (prev.x + curr.x) / 2
            path.addCurve(to: curr, control1: CGPoint(x: midX, y: prev.y), control2: CGPoint(x: midX, y: curr.y))
        }
        
        if fillArea {
            path.addLine(to: CGPoint(x: rect.width, y: rect.height))
            path.addLine(to: CGPoint(x: 0, y: rect.height))
            path.closeSubpath()
        }
        
        return path
    }
}

struct StockCardView: View {
    let stock: StockAsset
    let onTap: () -> Void
    
    var isPositive: Bool { stock.safeChangePct >= 0 }
    var color: Color { isPositive ? Color(red: 0.06, green: 0.72, blue: 0.5) : Color(red: 0.94, green: 0.27, blue: 0.27) }
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(stock.displayTicker)
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                        Text(stock.name)
                            .font(.system(size: 11))
                            .foregroundColor(.gray)
                            .lineLimit(1)
                    }
                    Spacer()
                    Text(String(format: "%@%.2f%%", isPositive ? "+" : "", stock.safeChangePct))
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundColor(color)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(color.opacity(0.15))
                        .cornerRadius(6)
                }
                
                HStack(alignment: .bottom) {
                    Text(String(format: "%.2f %@", stock.currentPrice, stock.currency ?? "₽"))
                        .font(.system(size: 15, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    let hist = stock.chartPoints
                    if hist.count > 1 {
                        ZStack {
                            BezierCurveShape(points: hist, fillArea: true)
                                .fill(LinearGradient(gradient: Gradient(colors: [color.opacity(0.3), color.opacity(0.0)]), startPoint: .top, endPoint: .bottom))
                            BezierCurveShape(points: hist, fillArea: false)
                                .stroke(color, lineWidth: 2)
                        }
                        .frame(width: 65, height: 26)
                    }
                }
            }
            .padding(12)
            .background(Color.white.opacity(0.05))
            .cornerRadius(14)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

struct StockDetailModalView: View {
    let stock: StockAsset
    @Environment(\.dismiss) var dismiss
    @State private var timeframe = "1Д"
    @State private var mode = "line"
    
    var isPositive: Bool { stock.safeChangePct >= 0 }
    var color: Color { isPositive ? Color(red: 0.06, green: 0.72, blue: 0.5) : Color(red: 0.94, green: 0.27, blue: 0.27) }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Header info
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(stock.name)
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.white)
                            Text("\(stock.displayTicker) • \(stock.market ?? "Market")")
                                .font(.system(size: 13, design: .monospaced))
                                .foregroundColor(.gray)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 4) {
                            Text(String(format: "%.2f %@", stock.currentPrice, stock.currency ?? "₽"))
                                .font(.system(size: 22, weight: .bold, design: .monospaced))
                                .foregroundColor(.white)
                            Text(String(format: "%@%.2f%%", isPositive ? "+" : "", stock.safeChangePct))
                                .font(.system(size: 13, weight: .bold, design: .monospaced))
                                .foregroundColor(color)
                        }
                    }
                    
                    // Mode selector & Timeframes
                    HStack {
                        Picker("Режим", selection: $mode) {
                            Text("📈 Линия").tag("line")
                            Text("🕯 Свечи").tag("candle")
                        }
                        .pickerStyle(.segmented)
                        .frame(width: 150)
                        
                        Spacer()
                        
                        HStack(spacing: 6) {
                            ForEach(["1Д", "1Н", "1М", "1Г"], id: \.self) { tf in
                                Button(tf) {
                                    timeframe = tf
                                }
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(timeframe == tf ? .white : .gray)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 5)
                                .background(timeframe == tf ? Color.red : Color.white.opacity(0.06))
                                .cornerRadius(8)
                            }
                        }
                    }
                    
                    // Chart Area
                    ZStack {
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.white.opacity(0.04))
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
                            )
                        
                        let pts = stock.chartPoints
                        if pts.count > 1 {
                            ZStack {
                                BezierCurveShape(points: pts, fillArea: true)
                                    .fill(LinearGradient(gradient: Gradient(colors: [color.opacity(0.35), color.opacity(0.0)]), startPoint: .top, endPoint: .bottom))
                                BezierCurveShape(points: pts, fillArea: false)
                                    .stroke(color, lineWidth: 2.5)
                            }
                            .padding(.vertical, 20)
                            .padding(.horizontal, 10)
                        }
                    }
                    .frame(height: 220)
                    
                    // Stats Grid
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Ключевые показатели")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                        
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                            statCell(label: "Текущая цена", val: String(format: "%.2f %@", stock.currentPrice, stock.currency ?? "₽"))
                            statCell(label: "Изменение", val: String(format: "%@%.2f%%", isPositive ? "+" : "", stock.safeChangePct))
                            statCell(label: "Макс. день", val: String(format: "%.2f", stock.high ?? stock.currentPrice * 1.02))
                            statCell(label: "Мин. день", val: String(format: "%.2f", stock.low ?? stock.currentPrice * 0.98))
                            statCell(label: "Объем (24ч)", val: String(format: "%.0f", stock.volume ?? 500000))
                            statCell(label: "Сектор", val: stock.sector ?? "Финансы")
                        }
                    }
                }
                .padding(20)
            }
            .background(Color(red: 0.05, green: 0.06, blue: 0.09).ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Готово") { dismiss() }
                        .foregroundColor(.white)
                }
            }
        }
    }
    
    private func statCell(label: String, val: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.system(size: 11))
                .foregroundColor(.gray)
            Text(val)
                .font(.system(size: 14, weight: .semibold, design: .monospaced))
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(Color.white.opacity(0.04))
        .cornerRadius(8)
    }
}
