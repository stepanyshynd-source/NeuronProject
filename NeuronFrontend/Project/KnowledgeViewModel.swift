import SwiftUI
import Combine

struct KnowledgeNode: Identifiable {
    let id = UUID()
    let text: String
    let nextChainId: String?
}

class KnowledgeViewModel: ObservableObject {
    @Published var currentChain: [KnowledgeNode] = []
    @Published var currentIndex: Int = 0
    
    private let allKnowledgeChains: [String: [KnowledgeNode]] = [
        "chain_001_sun": [
            KnowledgeNode(text: "Наше Сонце є 'жовтим карликом', але насправді його піковий колір випромінювання – зелений.", nextChainId: "chain_002_light"),
            KnowledgeNode(text: "Через розсіювання світла в атмосфері, Сонце виглядає для нас жовтим/білим.", nextChainId: "chain_003_distance"),
            KnowledgeNode(text: "Сонце виробляє більше енергії за одну секунду, ніж людство спожило за всю свою історію.", nextChainId: "chain_005_helium")
        ],
        
        "chain_002_light": [
            KnowledgeNode(text: "Світло від Сонця до Землі доходить приблизно за 8 хвилин і 20 секунд.", nextChainId: "chain_003_distance")
        ],
        
        "chain_003_distance": [
            KnowledgeNode(text: "Якби Сонце раптово зникло, ми б дізналися про це лише через 8 хвилин.", nextChainId: "chain_004_memory")
        ],
        
        "chain_004_memory": [
            KnowledgeNode(text: "Атом водню, з якого складається вода, був створений задовго до нашого Сонця – 13.8 мільярда років тому.", nextChainId: "chain_006_water")
        ],
        
        "chain_005_helium": [
            KnowledgeNode(text: "Гелій був відкритий на Сонці (через спектроскоп), перш ніж його знайшли на Землі. Це єдиний елемент, названий на честь небесного тіла (Геліос – Сонце).", nextChainId: "chain_004_memory")
        ],
        
        "chain_006_water": [
            KnowledgeNode(text: "Вода може закипіти і замерзнути одночасно, якщо знаходиться в потрійній точці (Triple Point) — рідкісному стані температури і тиску.", nextChainId: "chain_007_ocean")
        ],
        
        "chain_007_ocean": [
            KnowledgeNode(text: "Понад 80% світового океану досі залишається недослідженим людством.", nextChainId: "chain_008_squid"),
            KnowledgeNode(text: "Найбільша гірська система на Землі — це Серединно-океанічний хребет, що тягнеться на 65 000 км.", nextChainId: nil)
        ],
        
        "chain_008_squid": [
            KnowledgeNode(text: "У гігантського кальмара найбільші очі серед усіх живих істот на планеті – розміром з тарілку.", nextChainId: "chain_009_eyes"),
        ],
        
        "chain_009_eyes": [
            KnowledgeNode(text: "Бджоли бачать ультрафіолетове світло, яке невидиме для людського ока, що допомагає їм знаходити пилок.", nextChainId: "chain_010_insects"),
            KnowledgeNode(text: "Людське око може розрізняти до 10 мільйонів кольорів.", nextChainId: nil)
        ],
        
        "chain_010_insects": [
            KnowledgeNode(text: "Мураха може підняти вагу, що перевищує її власну в 50 разів.", nextChainId: "chain_011_human_body"),
            KnowledgeNode(text: "У світі більше різновидів комах, ніж усіх інших видів тварин разом узятих.", nextChainId: nil)
        ],
        
        "chain_011_human_body": [
            KnowledgeNode(text: "М'язи, які керують рухом ока, є найактивнішими м'язами в людському тілі.", nextChainId: "chain_012_bones"),
            KnowledgeNode(text: "Нервові імпульси у мозку рухаються зі швидкістю понад 400 км/год.", nextChainId: nil)
        ],
        
        "chain_012_bones": [
            KnowledgeNode(text: "Немовлята народжуються приблизно з 300 кістками, але дорослі мають лише 206, тому що деякі кістки зростаються.", nextChainId: "chain_013_brain")
        ],
        
        "chain_013_brain": [
            KnowledgeNode(text: "Людський мозок генерує стільки енергії, скільки потрібно для живлення невеликої лампочки (близько 10-25 Вт).", nextChainId: "chain_014_dreams"),
            KnowledgeNode(text: "Мозок використовує 20% кисню, який споживає організм.", nextChainId: nil)
        ],
        
        "chain_014_dreams": [
            KnowledgeNode(text: "Забування снів — це захисний механізм мозку; якщо б ми пам'ятали всі сновидіння, ми б не могли відрізнити їх від реальності.", nextChainId: "chain_015_history"),
        ],
        
        "chain_015_history": [
            KnowledgeNode(text: "Клеопатра жила ближче до часу винайдення iPhone, ніж до будівництва пірамід Гізи.", nextChainId: "chain_016_roman"),
            KnowledgeNode(text: "Мамонти вимерли лише близько 4000 років тому, коли піраміди Гізи вже стояли.", nextChainId: nil)
        ],
        
        "chain_016_roman": [
            KnowledgeNode(text: "Римляни використовували попіл вулканічних порід для створення цементу, який був набагато міцнішим за сучасний, і міг тверднути навіть під водою.", nextChainId: "chain_017_language"),
        ],
        
        "chain_017_language": [
            KnowledgeNode(text: "У світі існує понад 6500 розмовних мов, але близько 2000 з них мають менше 1000 носіїв.", nextChainId: "chain_018_mars"),
            KnowledgeNode(text: "Мова басків, якою розмовляють у частинах Іспанії та Франції, не пов'язана з жодною іншою мовою на Землі.", nextChainId: nil)
        ],
        
        "chain_018_mars": [
            KnowledgeNode(text: "День на Марсі лише трохи довший за земний: він триває 24 години 37 хвилин.", nextChainId: "chain_019_space_suit"),
            KnowledgeNode(text: "Марс має найвищу гору в Сонячній системі — вулкан Олімп, який у три рази вищий за Еверест.", nextChainId: nil)
        ],
        
        "chain_019_space_suit": [
            KnowledgeNode(text: "Виготовлення одного сучасного скафандра NASA коштує близько 12 мільйонів доларів.", nextChainId: "chain_020_internet"),
        ],
        
        "chain_020_internet": [
            KnowledgeNode(text: "Більшість даних в Інтернеті передається не через супутники, а через підводні кабелі, що прокладені дном океанів.", nextChainId: "chain_021_random"),
            KnowledgeNode(text: "Перший вебсайт був запущений у 1991 році і досі працює.", nextChainId: nil)
        ],
        
        "chain_021_random": [
            KnowledgeNode(text: "Хмари не можуть падати, тому що вони не такі важкі. Одна типова купова хмара може важити понад 500 тонн.", nextChainId: "chain_022_penguin"),
            KnowledgeNode(text: "До 2030 року людство, ймовірно, створить ліки, які здатні зупинити процес старіння.", nextChainId: nil)
        ],
        
        "chain_022_penguin": [
            KnowledgeNode(text: "Пінгвіни — єдині птахи, які не можуть літати, але вони є неймовірними плавцями та можуть пірнати глибше за будь-якого іншого птаха.", nextChainId: "chain_023_colour"),
            KnowledgeNode(text: "Сови можуть повертати голову на 270 градусів, але не можуть рухати очима.", nextChainId: nil)
        ],
        
        "chain_023_colour": [
            KnowledgeNode(text: "Колір, який привертає найбільшу увагу, — жовтий, і його використовують для знаків обережності та таксі у багатьох країнах.", nextChainId: "chain_024_cities"),
        ],
        
        "chain_024_cities": [
            KnowledgeNode(text: "Понад половина населення світу проживає менше ніж за 200 кілометрів від узбережжя.", nextChainId: "chain_025_rain"),
        ],
        
        "chain_025_rain": [
            KnowledgeNode(text: "Немає двох абсолютно однакових сніжинок. Це математично доведено.", nextChainId: nil),
            KnowledgeNode(text: "Дощ ніколи не пахне 'дощем'. Запах, який ми відчуваємо, викликаний бактеріями, що виділяють хімічну речовину під назвою петрихор, коли сухий ґрунт намокає.", nextChainId: nil)
        ],
    ]
    
    init() {
        loadRandomChain()
    }
    
    private func loadChain(withId id: String) {
        if let chain = allKnowledgeChains[id] {
            self.currentChain = chain
            self.currentIndex = 0
        }
    }
    
    private func loadRandomChain() {
        if let randomKey = allKnowledgeChains.keys.randomElement(),
           let chain = allKnowledgeChains[randomKey] {
            self.currentChain = chain
            self.currentIndex = 0
        }
    }
    
    func showNextFact() {
        if currentIndex < currentChain.count - 1 {
            currentIndex += 1
        } else {
            if let nextId = currentChain.last?.nextChainId {
                loadChain(withId: nextId)
            } else {
                loadRandomChain()
            }
        }
    }
    
    var currentFact: KnowledgeNode? {
        guard currentIndex < currentChain.count else { return nil }
        return currentChain[currentIndex]
    }
}
