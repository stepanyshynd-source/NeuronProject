import SwiftUI

struct WelcomePlaceholderView: View {
    
    @State private var offset: CGFloat = 10
    
    var body: some View {
        ZStack {
            LinearGradient(gradient: Gradient(colors: [
                Color.white.opacity(0.8),
                Color.teal.opacity(0.1)
            ]), startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
            
            VStack(spacing: 25) {
                Image(systemName: "hand.wave.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.teal)
                    .offset(y: offset)
                    .onAppear {
                        withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) {
                            offset = -10
                        }
                    }
                
                Text("Оберіть джерело натхнення")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(Color(UIColor.label))
                
                Text("Оберіть одну з опцій нижче, щоб розпочати пошук ідей та мотивації.")
                    .font(.callout)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 50)
            }
        }
    }
}
