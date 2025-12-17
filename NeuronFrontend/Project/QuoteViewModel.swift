import SwiftUI
import Combine

class QuoteViewModel: ObservableObject {
    @Published var currentQuote: InspirationItem
    
    private let allQuotes = [
        InspirationItem(content: "Єдиний спосіб зробити велику роботу — це любити те, що ти робиш.", author: nil),
        InspirationItem(content: "Успіх приходить до тих, хто діє.", author: nil),
        InspirationItem(content: "Ти сильніший, ніж думаєш.", author: nil),
        InspirationItem(content: "Майбутнє створюється сьогодні.", author: nil),
        InspirationItem(content: "Не зупиняйся, коли важко. Зупиняйся, коли зроблено.", author: nil),
        InspirationItem(content: "Найкращий час посадити дерево був 20 років тому. Наступний найкращий час — сьогодні.", author: nil),
        InspirationItem(content: "Ми стаємо тим, про що думаємо.", author: nil),
        InspirationItem(content: "Знання — це сила.", author: nil),
        InspirationItem(content: "Не бійся повільного руху вперед, бійся стояння на місці.", author: nil),
        InspirationItem(content: "Що не робиться — веде до досвіду.", author: nil),
        InspirationItem(content: "Помилки — це доказ того, що ти намагаєшся.", author: nil),
        InspirationItem(content: "Ніколи не пізно стати тим, ким ти можеш бути.", author: nil),
        InspirationItem(content: "Усе велике починається з малого.", author: nil),
        InspirationItem(content: "Дорога виникає під кроками того, хто йде.", author: nil),
        InspirationItem(content: "Сумнів губить більше мрій, ніж поразка.", author: nil),
        InspirationItem(content: "Дій зараз. Ідеального моменту не існує.", author: nil),
        InspirationItem(content: "Не рахуйте дні, зробіть так, щоб дні рахували вас.", author: nil),
        InspirationItem(content: "Мрія працює, тільки якщо працюєш ти.", author: nil),
    ]
    
    private var currentQuoteIndex = 0
    
    init() {
            if let randomQuote = allQuotes.randomElement() {
                self.currentQuote = randomQuote
            } else {
                self.currentQuote = InspirationItem(content: "Завантаження натхнення...", author: nil)
            }
        }
    
    func fetchNextQuote() {
        currentQuoteIndex = (currentQuoteIndex + 1) % allQuotes.count
        currentQuote = allQuotes[currentQuoteIndex]
    }
}
