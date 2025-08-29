import Foundation
import Combine

@MainActor
class TrafficRuleService: ObservableObject {
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    // iOS 15 compatible in-memory storage
    private var trafficRules: [TrafficRule] = []
    private var userProgress: [UserProgress] = []
    
    // Public getter for debug purposes
    var trafficRulesCount: Int {
        return trafficRules.count
    }
    
    init() {
        loadInitialData()
    }
    
    func loadInitialData() {
        // iOS 15: always create initial data
        createInitialTrafficRules()
    }
    
    func getAllCategories() -> [String] {
        return Array(Set(trafficRules.map { $0.category })).sorted()
    }
    
    func getRulesByCategory(_ category: String) -> [TrafficRule] {
        return trafficRules.filter { $0.category == category }
    }
    
    func getRandomQuestions(count: Int) -> [TrafficRule] {
        return Array(trafficRules.filter { $0.isActive }.shuffled().prefix(count))
    }
    
    func saveUserProgress(userId: String, ruleId: String, isCorrect: Bool, category: String, timeSpent: TimeInterval) {
        let progress = UserProgress(userId: userId, ruleId: ruleId, isCorrect: isCorrect, category: category, timeSpent: timeSpent)
        userProgress.append(progress)
    }
    
    func getProgressStats(userId: String, category: String?) -> (total: Int, correct: Int, percentage: Double) {
        let progress = userProgress.filter { $0.userId == userId && (category == nil || $0.category == category) }
        
        let total = progress.count
        let correct = progress.filter { $0.isCorrect }.count
        let percentage = total > 0 ? Double(correct) / Double(total) * 100 : 0
        
        return (total: total, correct: correct, percentage: percentage)
    }
    
    func getUserProgress(userId: String, category: String?) -> [UserProgress] {
        return userProgress.filter { $0.userId == userId && (category == nil || $0.category == category) }
            .sorted { $0.timestamp > $1.timestamp }
    }
    
    private func createInitialTrafficRules() {
        let rules = [
            // Osnovna pravila
            TrafficRule(
                question: "Kaj pomeni rdeča luč na semaforju?",
                options: ["Ustavi se", "Pripravi se na vožnjo", "Vozi naprej", "Zavij desno"],
                correctAnswer: 0,
                explanation: "Rdeča luč pomeni, da se moraš ustaviti in počakati na zeleno luč. To je osnovno pravilo za varno vožnjo.",
                category: "Semaforji in prometne luči",
                difficulty: 1
            ),
            
            TrafficRule(
                question: "Kakšna je največja dovoljena hitrost v naselju?",
                options: ["30 km/h", "50 km/h", "70 km/h", "90 km/h"],
                correctAnswer: 1,
                explanation: "V naselju je največja dovoljena hitrost 50 km/h, razen kjer je drugače določeno z prometnimi znaki.",
                category: "Hitrosti",
                difficulty: 1
            ),
            
            TrafficRule(
                question: "Kaj moraš narediti, ko vidiš znak 'STOP'?",
                options: ["Zmanjšati hitrost", "Ustaviti se popolnoma", "Pozvati", "Nadaljevati vožnjo"],
                correctAnswer: 1,
                explanation: "Znak STOP pomeni, da se moraš popolnoma ustaviti in preveriti, ali je varno nadaljevati.",
                category: "Prometni znaki",
                difficulty: 2
            ),
            
            TrafficRule(
                question: "Kdaj lahko prehitevaš vozilo?",
                options: ["Vedno", "Nikoli", "Samo na avtocesti", "Ko je varno in dovoljeno"],
                correctAnswer: 3,
                explanation: "Prehitevanje je dovoljeno samo, ko je varno in ni prepovedano z znaki ali predpisi.",
                category: "Prehitevanje",
                difficulty: 2
            ),
            
            TrafficRule(
                question: "Kaj pomeni rumena luč na semaforju?",
                options: ["Vozi naprej", "Ustavi se", "Pripravi se na ustavljanje", "Zavij levo"],
                correctAnswer: 2,
                explanation: "Rumena luč pomeni, da se moraš pripraviti na ustavljanje, razen če si že tako blizu, da se ne moreš varno ustaviti.",
                category: "Semaforji in prometne luči",
                difficulty: 1
            ),
            
            TrafficRule(
                question: "Kakšna je največja dovoljena hitrost na avtocesti?",
                options: ["100 km/h", "110 km/h", "130 km/h", "150 km/h"],
                correctAnswer: 2,
                explanation: "Na avtocesti je največja dovoljena hitrost 130 km/h, razen kjer je drugače določeno.",
                category: "Hitrosti",
                difficulty: 1
            ),
            
            TrafficRule(
                question: "Kaj moraš narediti na križišču z znakom 'PREDNOST DESNE'?",
                options: ["Imam prednost", "Dati prednost desni", "Pozvati", "Hitro preiti"],
                correctAnswer: 1,
                explanation: "Znak 'PREDNOST DESNE' pomeni, da moraš dati prednost vozilom, ki prihajajo z desne strani.",
                category: "Križišča",
                difficulty: 2
            ),
            
            TrafficRule(
                question: "Kdaj moraš uporabljati smerne luči?",
                options: ["Vedno med vožnjo", "Samo ponoči", "Pred menjavo smeri", "Nikoli"],
                correctAnswer: 2,
                explanation: "Smerne luči moraš uporabljati pred menjavo smeri, prehitevanjem ali zavijanjem.",
                category: "Svetlobe in signalizacija",
                difficulty: 2
            ),
            
            TrafficRule(
                question: "Kaj pomeni modra luč na semaforju?",
                options: ["Ustavi se", "Vozi naprej", "Zavij desno", "Zavij levo"],
                correctAnswer: 1,
                explanation: "Modra luč pomeni, da lahko voziš naprej, vendar moraš biti pozoren na pešce.",
                category: "Semaforji in prometne luči",
                difficulty: 2
            ),
            
            TrafficRule(
                question: "Kakšna je največja dovoljena hitrost izven naselja?",
                options: ["70 km/h", "80 km/h", "90 km/h", "100 km/h"],
                correctAnswer: 2,
                explanation: "Izven naselja je največja dovoljena hitrost 90 km/h, razen kjer je drugače določeno.",
                category: "Hitrosti",
                difficulty: 1
            )
        ]
        
        // iOS 15: Store in memory
        trafficRules = rules
    }
}
