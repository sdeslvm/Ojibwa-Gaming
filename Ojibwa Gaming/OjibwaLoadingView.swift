import SwiftUI

// MARK: - Протоколы (оставлены как есть)
protocol ProgressDisplayable {
    var progressPercentage: Int { get }
}

protocol BackgroundProviding {
    associatedtype BackgroundContent: View
    func makeBackground() -> BackgroundContent
}

// MARK: - Лоадинг с векторами вместо картинок
struct OjibwaLoadingOverlay<Background: View>: View, ProgressDisplayable {
    let progress: Double
    let backgroundView: Background
    
    var progressPercentage: Int { Int(progress * 100) }
    
    init(progress: Double, @ViewBuilder background: () -> Background) {
        self.progress = progress
        self.backgroundView = background()
    }
    
    var body: some View {
        GeometryReader { geo in
            ZStack {
                backgroundView
                content(in: geo)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
    }
    
    private func content(in geometry: GeometryProxy) -> some View {
        let isLandscape = geometry.size.width > geometry.size.height
        
        return Group {
            if isLandscape {
                horizontalLayout(in: geometry)
            } else {
                verticalLayout(in: geometry)
            }
        }
    }
    
    private func verticalLayout(in geometry: GeometryProxy) -> some View {
        VStack(spacing: 30) {
            Spacer()
            
            // Замена chck.png — красивый пульсирующий логотип
            ZStack {
                Circle()
                    .fill(Color(hex: "6A0DAD")) // Фиолетовый (Deep Purple)
                    .frame(width: 100, height: 100)
                    .shadow(radius: 10)
                
                Circle()
                    .stroke(Color.white.opacity(0.4), lineWidth: 3)
                    .frame(width: 110, height: 110)
                    .blur(radius: 4)
            }
            .scaleEffect(0.95)
            
            progressSection(width: geometry.size.width * 0.7)
            
            // Замена title.png — текст с эффектом
            Text("OJIBWA")
                .font(.system(size: 38, weight: .bold))
                .foregroundColor(.white)
                .kerning(2)
                .shadow(color: Color(hex: "6A0DAD").opacity(0.6), radius: 8)
                .padding(.top, 20)
            
            Spacer()
        }
        .padding()
    }
    
    private func horizontalLayout(in geometry: GeometryProxy) -> some View {
        HStack(spacing: 40) {
            Spacer()
            
            VStack(spacing: 20) {
                ZStack {
                    Circle()
                        .fill(Color(hex: "6A0DAD"))
                        .frame(width: 70, height: 70)
                    
                    Circle()
                        .stroke(Color.white.opacity(0.4), lineWidth: 2)
                        .frame(width: 80, height: 80)
                        .blur(radius: 3)
                }
                
                progressSection(width: geometry.size.width * 0.3)
            }
            
            VStack(spacing: 16) {
                Text("OJIBWA")
                    .font(.system(size: 30, weight: .bold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .frame(width: geometry.size.width * 0.35)
                    .shadow(color: Color(hex: "6A0DAD").opacity(0.5), radius: 6)
            }
            
            Spacer()
        }
        .padding()
    }
    
    private func progressSection(width: CGFloat) -> some View {
        VStack(spacing: 12) {
            Text("Loading \(progressPercentage)%")
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(.white)
                .shadow(radius: 1)
            
            OjibwaProgressBar(value: progress)
                .frame(width: width, height: 12)
        }
        .padding(16)
        .background(Color.black.opacity(0.25))
        .cornerRadius(16)
        .padding(.bottom, 20)
    }
}

// MARK: - Фон (теперь это стильный градиент, без изображений)
extension OjibwaLoadingOverlay where Background == OjibwaBackground {
    init(progress: Double) {
        self.init(progress: progress) { OjibwaBackground() }
    }
}

struct OjibwaBackground: View, BackgroundProviding {
    func makeBackground() -> some View {
        LinearGradient(
            gradient: Gradient(colors: [
                Color(hex: "120A2A"), // Тёмно-фиолетовый
                Color(hex: "2C1A5D"), // Средний фиолетовый
                Color(hex: "6A0DAD")  // Яркий фиолетовый
            ]),
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }
    
    var body: some View {
        makeBackground()
    }
}

// MARK: - Прогресс-бар (с фиолетовым стилем)
struct OjibwaProgressBar: View {
    let value: Double
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                // Фон
                Capsule()
                    .fill(Color.white.opacity(0.2))
                    .frame(height: 12)
                
                // Прогресс — фиолетовый с градиентом
                Capsule()
                    .fill(
                        AngularGradient(
                            gradient: Gradient(colors: [
                                Color(hex: "6A0DAD"),
                                Color(hex: "9B30FF"),
                                Color(hex: "6A0DAD")
                            ]),
                            center: .center
                        )
                    )
                    .frame(width: CGFloat(value) * geometry.size.width, height: 12)
                    .animation(.easeInOut(duration: 0.3), value: value)
            }
        }
        .cornerRadius(6)
    }
}

// MARK: - Превью
#Preview("Vertical") {
    OjibwaLoadingOverlay(progress: 0.4)
}

#Preview("Horizontal") {
    OjibwaLoadingOverlay(progress: 0.4)
        .previewInterfaceOrientation(.landscapeRight)
}
