import SwiftUI
import AppKit

// Modern Alert View for Quick Tunnel
struct QuickTunnelAlertView: View {
    let title: String
    let message: String
    let type: AlertType
    let action: () -> Void
    
    @State private var isAnimating = false
    
    enum AlertType {
        case success, error, info
        
        var icon: String {
            switch self {
            case .success: return "checkmark.circle.fill"
            case .error: return "exclamationmark.triangle.fill"
            case .info: return "info.circle.fill"
            }
        }
        
        var color: Color {
            switch self {
            case .success: return .green
            case .error: return .red
            case .info: return .purple
            }
        }
    }
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: type.icon)
                .font(.system(size: 40))
                .foregroundColor(type.color)
                .symbolEffect(.bounce, options: .repeating, value: isAnimating)
            
            VStack(spacing: 8) {
                Text(title)
                    .font(.headline)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
                
                Text(message)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            
            Button(action: action) {
                Text("Tamam")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(width: 120, height: 36)
                    .background(type.color)
                    .cornerRadius(8)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(24)
        .frame(width: 320)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.windowBackgroundColor))
                .shadow(color: .black.opacity(0.2), radius: 20, x: 0, y: 10)
        )
        .onAppear {
            withAnimation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true)) {
                isAnimating = true
            }
        }
    }
}

struct QuickTunnelView: View {
    @EnvironmentObject var tunnelManager: TunnelManager
    @Environment(\.dismiss) var dismiss

    // Form State
    @State private var localURL: String = "http://localhost:3000"
    @State private var selectedPreset: String = "custom"
    
    // UI State
    @State private var isStarting: Bool = false
    @State private var startingStatus: String = ""
    
    // Modern alert state
    @State private var showCustomAlert: Bool = false
    @State private var customAlertTitle: String = ""
    @State private var customAlertMessage: String = ""
    @State private var customAlertType: QuickTunnelAlertView.AlertType = .info
    @State private var customAlertAction: (() -> Void)?
    
    // Animation states
    @State private var headerOffset: CGFloat = -50
    @State private var contentOpacity: Double = 0
    @State private var buttonScale: CGFloat = 0.8

    // Common presets for quick access
    private let urlPresets: [(name: String, url: String, description: String)] = [
        ("custom", "", "Özel URL girin"),
        ("react", "http://localhost:3000", "React Development Server"),
        ("vue", "http://localhost:8080", "Vue.js Development Server"),
        ("angular", "http://localhost:4200", "Angular Development Server"),
        ("nextjs", "http://localhost:3000", "Next.js Development Server"),
        ("vite", "http://localhost:5173", "Vite Development Server"),
        ("express", "http://localhost:8000", "Express.js Server"),
        ("django", "http://localhost:8000", "Django Development Server"),
        ("flask", "http://localhost:5000", "Flask Development Server"),
        ("mamp", "http://localhost:8888", "MAMP Apache Server"),
        ("xampp", "http://localhost:80", "XAMPP Apache Server"),
        ("local", "http://localhost:8080", "Generic Local Server")
    ]
    
    // Computed Properties
    var selectedPresetData: (name: String, url: String, description: String)? {
        urlPresets.first { $0.name == selectedPreset }
    }
    
    var isFormValid: Bool {
        guard !localURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return false }
        guard let url = URL(string: localURL.trimmingCharacters(in: .whitespacesAndNewlines)) else { return false }
        return url.scheme != nil && url.host != nil
    }

    var body: some View {
        ZStack {
            // Background with subtle gradient
            LinearGradient(
                colors: [
                    Color(.windowBackgroundColor),
                    Color(.windowBackgroundColor).opacity(0.95)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                // Modern Header
                modernHeader
                    .offset(y: headerOffset)
                    .opacity(contentOpacity)

                // Main Content
                ScrollView {
                    VStack(spacing: 24) {
                        // Preset Selection Card
                        modernPresetSelectionCard
                        
                        // URL Input Card
                        modernURLInputCard
                        
                        // Info Card
                        modernInfoCard
                        
                        // Status Card (when starting)
                        if isStarting {
                            modernStatusCard
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 16)
                }
                .opacity(contentOpacity)

                // Modern Action Bar
                modernActionBar
                    .scaleEffect(buttonScale)
                    .opacity(contentOpacity)
            }
        }
        .frame(width: 520, height: 460)
        .onAppear {
            setupInitialValues()
            animateEntry()
        }
        .overlay {
            if showCustomAlert {
                modernAlertOverlay
            }
        }
    }

    // MARK: - Modern UI Components
    
    private var modernHeader: some View {
        VStack(spacing: 12) {
            HStack {
                // Icon with gradient background
                ZStack {
                    Circle()
                        .fill(LinearGradient(
                            colors: [.purple, .pink],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: "bolt.circle.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.white)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Hızlı Tünel Başlat")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                    
                    Text("Yerel sunucunuzu hızlıca internete açın")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
            
            // Progress indicator
            if isStarting {
                ProgressView(value: 0.5)
                    .progressViewStyle(LinearProgressViewStyle(tint: .purple))
                    .scaleEffect(y: 0.5)
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.controlBackgroundColor))
                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
        )
        .padding(.horizontal, 24)
        .padding(.top, 16)
    }
    
    private var modernPresetSelectionCard: some View {
        QuickTunnelCard(title: "Hızlı Seçim", icon: "list.bullet") {
            VStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Yaygın Sunucu Türleri")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    Picker("", selection: $selectedPreset) {
                        ForEach(urlPresets, id: \.name) { preset in
                            Text(preset.name == "custom" ? preset.description : "\(preset.description) (\(preset.url))")
                                .tag(preset.name)
                        }
                    }
                    .pickerStyle(.menu)
                    .onChange(of: selectedPreset) { _, newPreset in
                        if let presetData = urlPresets.first(where: { $0.name == newPreset }),
                           !presetData.url.isEmpty {
                            localURL = presetData.url
                        }
                    }
                }
                
                if let preset = selectedPresetData, preset.name != "custom" {
                    HStack {
                        Image(systemName: "info.circle.fill")
                            .foregroundColor(.purple)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(preset.description)
                                .font(.subheadline)
                                .fontWeight(.medium)
                            
                            Text("Port: \(extractPort(from: preset.url))")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                    }
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.purple.opacity(0.1))
                            .stroke(Color.purple.opacity(0.3), lineWidth: 1)
                    )
                }
            }
        }
    }
    
    private var modernURLInputCard: some View {
        QuickTunnelCard(title: "URL Yapılandırması", icon: "network") {
            VStack(spacing: 16) {
                QuickTunnelTextField(
                    title: "Yerel URL",
                    text: $localURL,
                    placeholder: "http://localhost:3000",
                    icon: "globe"
                )
                
                // URL validation indicator
                HStack {
                    Image(systemName: isFormValid ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                        .foregroundColor(isFormValid ? .green : .red)
                    
                    Text(isFormValid ? "Geçerli URL formatı" : "Geçersiz URL formatı")
                        .font(.caption)
                        .foregroundColor(isFormValid ? .green : .red)
                    
                    Spacer()
                }
                .padding(.top, 4)
            }
        }
    }
    
    private var modernInfoCard: some View {
        HStack(spacing: 12) {
            Image(systemName: "lightbulb.fill")
                .foregroundColor(.yellow)
                .font(.title3)
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Nasıl Çalışır?")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                Text("Hızlı tüneller geçici URL'ler oluşturur ve sunucunuz kapandığında otomatik olarak sona erer. Kalıcı tüneller için 'Yönetilen Tünel' oluşturun.")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            
            Spacer()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.yellow.opacity(0.1))
                .stroke(Color.yellow.opacity(0.3), lineWidth: 1)
        )
    }
    
    private var modernStatusCard: some View {
        QuickTunnelCard(title: "Başlatma Durumu", icon: "gearshape.fill") {
            HStack(spacing: 12) {
                ProgressView()
                    .scaleEffect(0.8)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(startingStatus)
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    Text("URL hazır olduğunda bildirilecek...")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
        }
    }
    
    private var modernActionBar: some View {
        HStack(spacing: 16) {
            Button("İptal") {
                if !isStarting {
                    withAnimation(.easeOut(duration: 0.3)) {
                        dismiss()
                    }
                }
            }
            .buttonStyle(QuickTunnelSecondaryButtonStyle())
            .keyboardShortcut(.cancelAction)
            
            Spacer()
            
            Button(action: startQuickTunnelProcess) {
                HStack(spacing: 8) {
                    if isStarting {
                        ProgressView()
                            .scaleEffect(0.8)
                    } else {
                        Image(systemName: "bolt.circle.fill")
                    }
                    Text("Tüneli Başlat")
                }
            }
            .buttonStyle(QuickTunnelPrimaryButtonStyle())
            .disabled(isStarting || !isFormValid)
            .keyboardShortcut(.defaultAction)
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 20)
        .background(
            Rectangle()
                .fill(Color(.controlBackgroundColor))
                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: -2)
        )
    }
    
    private var modernAlertOverlay: some View {
        ZStack {
            Color.black.opacity(0.3)
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation(.easeOut(duration: 0.2)) {
                        showCustomAlert = false
                    }
                }
            
            QuickTunnelAlertView(
                title: customAlertTitle,
                message: customAlertMessage,
                type: customAlertType
            ) {
                withAnimation(.easeOut(duration: 0.2)) {
                    showCustomAlert = false
                }
                customAlertAction?()
            }
        }
        .transition(.opacity.combined(with: .scale))
    }

    // MARK: - Helper Functions
    
    private func setupInitialValues() {
        // Set default based on most common development server
        if localURL.isEmpty {
            localURL = "http://localhost:3000"
        }
    }
    
    private func animateEntry() {
        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
            headerOffset = 0
            contentOpacity = 1
            buttonScale = 1
        }
    }
    
    private func extractPort(from urlString: String) -> String {
        guard let url = URL(string: urlString) else { return "N/A" }
        return url.port?.description ?? (url.scheme == "https" ? "443" : "80")
    }
    
    private func startQuickTunnelProcess() {
        guard isFormValid else {
            customAlertTitle = "Hata"
            customAlertMessage = "Lütfen geçerli bir yerel URL girin.\n\nÖrnek: http://localhost:3000"
            customAlertType = .error
            showCustomAlert = true
            return
        }
        
        let cleanURL = localURL.trimmingCharacters(in: .whitespacesAndNewlines)
        
        isStarting = true
        startingStatus = "Hızlı tünel başlatılıyor..."
        
        tunnelManager.startQuickTunnel(localURL: cleanURL) { result in
            DispatchQueue.main.async {
                self.isStarting = false
                
                switch result {
                case .success(let tunnelID):
                    self.customAlertTitle = "Başarılı!"
                    self.customAlertMessage = "Hızlı tünel başlatıldı.\n\nURL hazır olduğunda menü çubuğundan erişebilirsiniz."
                    self.customAlertType = .success
                    self.customAlertAction = { self.dismiss() }
                    self.showCustomAlert = true
                    
                case .failure(let error):
                    self.customAlertTitle = "Hata"
                    self.customAlertMessage = "Hızlı tünel başlatılamadı:\n\n\(error.localizedDescription)"
                    self.customAlertType = .error
                    self.showCustomAlert = true
                    self.startingStatus = "Hata oluştu."
                }
            }
        }
    }
}

// MARK: - Modern UI Components for Quick Tunnel

struct QuickTunnelCard<Content: View>: View {
    let title: String
    let icon: String
    let content: Content
    
    init(title: String, icon: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.icon = icon
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .foregroundColor(.purple)
                    .font(.system(size: 16, weight: .medium))
                
                Text(title)
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
            }
            
            content
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.controlBackgroundColor))
                .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 2)
        )
    }
}

struct QuickTunnelTextField: View {
    let title: String
    @Binding var text: String
    let placeholder: String
    let icon: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.purple)
                .frame(width: 20)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                TextField(placeholder, text: $text)
                    .textFieldStyle(QuickTunnelTextFieldStyle())
            }
        }
    }
}

// MARK: - Quick Tunnel Specific Styles

struct QuickTunnelTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color(.textBackgroundColor))
                    .stroke(Color(.separatorColor), lineWidth: 1)
            )
    }
}

struct QuickTunnelPrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(LinearGradient(
                        colors: [.purple, .purple.opacity(0.8)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .shadow(color: .purple.opacity(0.3), radius: 4, x: 0, y: 2)
            )
            .foregroundColor(.white)
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

struct QuickTunnelSecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(.controlBackgroundColor))
                    .stroke(Color(.separatorColor), lineWidth: 1)
            )
            .foregroundColor(.primary)
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

#Preview {
    QuickTunnelView()
        .environmentObject(TunnelManager())
}
