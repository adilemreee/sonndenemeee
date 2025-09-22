import SwiftUI

struct ContentView: View {
    @State private var isAnimating = false
    @State private var rotationAngle: Double = 0
    
    var body: some View {
        ZStack {
            // Enhanced background with animated gradient
            Color(.windowBackgroundColor)
                .ignoresSafeArea()
                .animatedGradient(colors: [
                    Color.blue.opacity(0.05),
                    Color.purple.opacity(0.05),
                    Color.orange.opacity(0.05),
                    Color.pink.opacity(0.05)
                ])
            
            VStack(spacing: 32) {
                // Modern Logo Section with enhanced animations
                VStack(spacing: 16) {
                    ZStack {
                        // Background circle with enhanced gradient and glassmorphism
                        Circle()
                            .fill(LinearGradient(
                                colors: [.blue, .purple, .pink],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ))
                            .frame(width: 120, height: 120)
                            .overlay {
                                Circle()
                                    .stroke(
                                        LinearGradient(
                                            colors: [Color.white.opacity(0.4), Color.clear],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        ),
                                        lineWidth: 2
                                    )
                            }
                            .shadow(color: .blue.opacity(0.4), radius: 25, x: 0, y: 12)
                            .scaleEffect(isAnimating ? 1.1 : 1.0)
                            .pulsing(minScale: 1.0, maxScale: 1.05, duration: 2)
                        
                        // Icon with enhanced effects
                        Image(systemName: "cloud.fill")
                            .font(.system(size: 50, weight: .medium))
                            .foregroundColor(.white)
                            .rotationEffect(.degrees(rotationAngle))
                            .shadow(color: .black.opacity(0.3), radius: 4, x: 0, y: 2)
                    }
                    .scaleIn(delay: 0.2, duration: 0.8)
                    
                    VStack(spacing: 8) {
                        Text("Cloudflared Manager")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.blue, .purple, .pink],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .fadeIn(delay: 0.6, duration: 0.8)
                        
                        Text("Modern Tünel Yönetim Aracı")
                            .font(.title3)
                            .foregroundColor(.secondary)
                            .fadeIn(delay: 0.8, duration: 0.8)
                    }
                }
                
                // Feature Cards with staggered animations
                VStack(spacing: 16) {
                    FeatureCard(
                        icon: "network",
                        title: "Tünel Yönetimi",
                        description: "Cloudflare tünellerinizi kolayca oluşturun ve yönetin",
                        color: .blue
                    ) {
                        // Tünel yönetimi action - menü barından erişilebilir
                        print("Tunnel management tapped")
                    }
                    .slideIn(from: .left, delay: 1.0, duration: 0.6)
                    
                    FeatureCard(
                        icon: "server.rack",
                        title: "MAMP Entegrasyonu",
                        description: "MAMP projelerinizi anında internete açın",
                        color: .orange
                    ) {
                        // MAMP dizinini aç
                        if let url = URL(string: "file:///Applications/MAMP") {
                            NSWorkspace.shared.open(url)
                        }
                    }
                    .slideIn(from: .right, delay: 1.1, duration: 0.6)
                    
                    FeatureCard(
                        icon: "gearshape.fill",
                        title: "Otomatik Yapılandırma",
                        description: "Karmaşık ayarları otomatik olarak yapılandırır",
                        color: .green
                    ) {
                        // Ayarlar sayfasını aç (gelecekte implementasyonu)
                        print("Settings tapped")
                    }
                    .slideIn(from: .left, delay: 1.2, duration: 0.6)
                }
                
                // Modern Status Indicator
                ModernStatusIndicator(
                    status: .online,
                    title: "Uygulama Çalışıyor",
                    subtitle: "Menü barından tüm özelliklere erişebilirsiniz"
                )
                .slideIn(from: .bottom, delay: 1.2, duration: 0.6)
            }
            .padding(32)
        }
        .frame(maxWidth: 600, maxHeight: 500)
        .onAppear {
            startAnimations()
        }
    }
    
    private func startAnimations() {
        // Pulsing animation
        withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
            isAnimating = true
        }
        
        // Rotation animation
        withAnimation(.linear(duration: 10).repeatForever(autoreverses: false)) {
            rotationAngle = 360
        }
    }
}

struct FeatureCard: View {
    let icon: String
    let title: String
    let description: String
    let color: Color
    let action: (() -> Void)?
    
    @State private var isHovered = false
    @State private var isPressed = false
    
    init(icon: String, title: String, description: String, color: Color, action: (() -> Void)? = nil) {
        self.icon = icon
        self.title = title
        self.description = description
        self.color = color
        self.action = action
    }
    
    var body: some View {
        Button(action: {
            action?()
        }) {
            HStack(spacing: 16) {
                // Icon with enhanced glassmorphism
                ZStack {
                    // Background with gradient
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [color.opacity(0.3), color.opacity(0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 50, height: 50)
                        .overlay {
                            Circle()
                                .stroke(
                                    LinearGradient(
                                        colors: [Color.white.opacity(0.3), Color.clear],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 1
                                )
                        }
                        .shadow(color: color.opacity(0.3), radius: isHovered ? 8 : 4, x: 0, y: isHovered ? 4 : 2)
                    
                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(color)
                        .scaleEffect(isPressed ? 0.9 : 1.0)
                }
                
                // Content
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                    
                    Text(description)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                
                Spacer()
                
                // Enhanced Arrow with animation
                ZStack {
                    Circle()
                        .fill(color.opacity(isHovered ? 0.2 : 0.1))
                        .frame(width: 32, height: 32)
                        .scaleEffect(isHovered ? 1.1 : 1.0)
                    
                    Image(systemName: "arrow.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(color)
                        .offset(x: isHovered ? 2 : 0)
                }
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(.ultraThinMaterial)
                    .overlay {
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(isHovered ? 0.4 : 0.2),
                                        Color.clear
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    }
                    .shadow(
                        color: .black.opacity(isHovered ? 0.15 : 0.08), 
                        radius: isHovered ? 12 : 6, 
                        x: 0, 
                        y: isHovered ? 6 : 3
                    )
            )
            .scaleEffect(isPressed ? 0.98 : (isHovered ? 1.02 : 1))
            .rotation3DEffect(
                .degrees(isHovered ? 2 : 0),
                axis: (x: 0, y: 1, z: 0)
            )
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                isHovered = hovering
            }
        }
        .scaleEffect(isPressed ? 0.95 : 1)
        .onLongPressGesture(minimumDuration: 0, maximumDistance: .infinity, pressing: { pressing in
            withAnimation(.easeInOut(duration: 0.1)) {
                isPressed = pressing
            }
        }, perform: {})
    }
}

#Preview {
    ContentView()
}