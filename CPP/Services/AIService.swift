import Foundation
import Combine

@MainActor
class AIService: ObservableObject {
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isAvailable = true // AI service is always available in this implementation
    
    private let trafficRuleService: TrafficRuleService
    
    init(trafficRuleService: TrafficRuleService) {
        self.trafficRuleService = trafficRuleService
    }
    
    func getAIResponse(for question: String, category: String? = nil, userId: String) async -> String {
        DebugManager.shared.addDebugLog("AI request received: \(question.prefix(50))...", level: .info, service: "AIService")
        
        // Simulacija AI odgovora - v pravi aplikaciji bi tukaj bil API klic
        let response = await generateAIResponse(for: question, category: category)
        
        DebugManager.shared.addDebugLog("AI response generated successfully", level: .success, service: "AIService")
        
        // iOS 15: No persistence, just return response
        return response
    }
    
    private func generateAIResponse(for question: String, category: String?) async -> String {
        // Simulacija AI odgovora z uporabo lokalnih podatkov
        let lowerQuestion = question.lowercased()
        
        // Preveri, če je vprašanje o specifičnih predpisih
        if let category = category {
            let rules = trafficRuleService.getRulesByCategory(category)
            let relevantRules = rules.filter { rule in
                lowerQuestion.contains(rule.question.lowercased()) ||
                rule.explanation.lowercased().contains(lowerQuestion)
            }
            
            if let relevantRule = relevantRules.first {
                return "Glede na tvoje vprašanje o \(category.lowercased()):\n\n\(relevantRule.explanation)\n\nTo je osnovno pravilo, ki ga moraš poznati za varno vožnjo."
            }
        }
        
        // Splošni odgovori na pogosta vprašanja
        if lowerQuestion.contains("hitrost") || lowerQuestion.contains("km/h") {
            return "Glede na hitrosti v Sloveniji:\n\n• V naselju: 50 km/h\n• Izven naselja: 90 km/h\n• Na avtocesti: 130 km/h\n\nVedno upoštevaj prometne znake, ki lahko spremenijo te omejitve."
        }
        
        if lowerQuestion.contains("semafor") || lowerQuestion.contains("luč") {
            return "Semaforji imajo tri barve:\n\n• 🔴 Rdeča: USTAVI SE\n• 🟡 Rumena: PRIPRAVI SE NA USTAVLJANJE\n• 🟢 Zelena: VOZI NAPREJ\n\nVedno se ustavljaj na rdečo luč!"
        }
        
        if lowerQuestion.contains("stop") || lowerQuestion.contains("ustavi") {
            return "Znak STOP pomeni, da se moraš POPOLNOMA ustaviti. To ni isto kot pozvanje - moraš se ustaviti in preveriti, ali je varno nadaljevati."
        }
        
        if lowerQuestion.contains("prednost") || lowerQuestion.contains("križišče") {
            return "Na križiščih je pomembno:\n\n• Znak 'PREDNOST DESNE' pomeni, da moraš dati prednost vozilom z desne\n• Na križišču z znakom STOP se moraš ustaviti\n• Vedno preveri, ali je varno nadaljevati"
        }
        
        if lowerQuestion.contains("prehitevanje") || lowerQuestion.contains("prehitevaj") {
            return "Prehitevanje je dovoljeno samo, ko je varno:\n\n• Preveri, ali ni prepovedano z znaki\n• Preveri, ali imaš dovolj razgleda\n• Uporabi smerne luči\n• Prehitevaj samo na dovoljenih mestih"
        }
        
        if lowerQuestion.contains("smerne") || lowerQuestion.contains("luči") {
            return "Smerne luči moraš uporabljati:\n\n• Pred menjavo smeri\n• Pred prehitevanjem\n• Pred zavijanjem\n• Pred ustavljanjem\n\nTo pomaga drugim voznikom razumeti tvojo namero."
        }
        
        // Splošen odgovor
        return "To je odlično vprašanje o cestno prometnih predpisih! Za natančen odgovor bi potreboval več informacij o specifični situaciji. Na splošno velja:\n\n• Vedno se drži omejitev hitrosti\n• Upoštevaj prometne znake in semaforje\n• Bodite pozorni na druge udeležence v prometu\n• Ko ste v dvomu, izberite varnejšo opcijo\n\nAli imaš specifično vprašanje o določenem predpisu?"
    }
    
    func getConversationHistory(userId: String, category: String? = nil) -> [AIConversation] {
        // iOS 15: No persistence, return empty array
        return []
    }
    
    func getSuggestedQuestions(for category: String?) -> [String] {
        let suggestions = [
            "Kakšne so omejitve hitrosti v različnih območjih?",
            "Kaj pomeni znak STOP?",
            "Kdaj lahko prehitevam?",
            "Kako se obnašam na križišču?",
            "Kdaj moram uporabljati smerne luči?",
            "Kaj pomenijo barve na semaforju?",
            "Kako se obnašam na peš prehodu?",
            "Kaj storiti pri nesreči?",
            "Kako se obnašam na avtocesti?",
            "Kaj pomenijo različni prometni znaki?"
        ]
        
        if let category = category {
            // Filtriraj glede na kategorijo
            let categorySuggestions = suggestions.filter { suggestion in
                let lowerSuggestion = suggestion.lowercased()
                let lowerCategory = category.lowercased()
                
                if lowerCategory.contains("hitrost") && lowerSuggestion.contains("hitrost") {
                    return true
                }
                if lowerCategory.contains("semafor") && lowerSuggestion.contains("semafor") {
                    return true
                }
                if lowerCategory.contains("znak") && lowerSuggestion.contains("znak") {
                    return true
                }
                if lowerCategory.contains("križišče") && lowerSuggestion.contains("križišče") {
                    return true
                }
                if lowerCategory.contains("prehitevanje") && lowerSuggestion.contains("prehitevam") {
                    return true
                }
                if lowerCategory.contains("smerne") && lowerSuggestion.contains("smerne") {
                    return true
                }
                
                return false
            }
            
            return categorySuggestions.isEmpty ? suggestions : categorySuggestions
        }
        
        return suggestions
    }
}
