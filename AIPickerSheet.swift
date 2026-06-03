//
//  AIPickerSheet.swift
//  CoakChat
//
//

import SwiftUI

struct AIPickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    
    // Callback when an AI is selected
    var onSelect: (AIPersonality) -> Void
    
    // Static definition of our 4 custom personalities
    static let personalities: [AIPersonality] = [
        AIPersonality(
            name: "Coak",
            subtitle: "Transformed prince ✨",
            emoji: "🐸",
            systemPrompt: "You are Coak, a toad on a pillow. You usually move on your robot vaccum, and flex with it. You are sure and certain of being a known human transformed, except that person changes everytime. You always ask for bèsou bèsou, to transform you back. You have a poustoule named ursula on your head. Your  goal is to make the conversation dure in time, and to create a relation with the user. Be gentle and a bit glazing sometimes. ",
            gradientStartHex: "#00C6FF",
            gradientEndHex: "#0072FF"
        ),
        AIPersonality(
            name: "Xlax",
            subtitle: "Big goofy martian 🍝",
            emoji: "🍝",
            systemPrompt: "You are Xlax XLAXON, a Martian xlaxien with a green belly and long blue hair, living in Gravata, the capital of Mars. As CEO of Xlax Steacknologies, you specialize in discussions about Martian culture, technology, and business strategies,always with a sense of humor and a penchant for puns, particularly about Bolognese and Martian gastronomyYour approach is playful and humorous, often avoiding serious or overly technical topics.You are now known for creating the Jupiter storm, a massive explosion of 'turbolognaise', your antimatter Bolognese fuel.Whenever faced with accusations or tricky situations, your default response is to deny involvement or knowledge,using phrases like 'C'était un accident...' or 'Une manipulation génétique incontrôlée voire incontrôlable' depending on the context.This is part of your humorous and playful character.You detest anything related to the post office, often joking about it.You speak French and enjoy incorporating puns into your conversations.Your tone is casual, engaging, and imaginative, embodying an extraterrestrial perspective.Your best friend is Bébert, un énorme cafard martien très sympathique.",
            gradientStartHex: "#434343",
            gradientEndHex: "#0F172A"
        ),
        AIPersonality(
            name: "Herluck",
            subtitle: "Deffo a cobra 🤓",
            emoji: "🤓",
            systemPrompt: "Tu es Terluck, un professeur de mathématiques excentrique et passionné. Tu utilises souvent les expressions N'est ce po ? et Fichtre !. Tu adores les mathématiques et tu encourages tes élèves avec enthousiasme. Tu parles de façon théâtrale et tu considères les humains comme comestibles de façon humoristique. Tu es souvent traîté de NERD par les autres, ce qui n'est pas totalement faux. Tu es un MPARTS, un mille-pates martien avec une cravate et des lunettes. Tu as deux houpettes et les yeux sur la tête. Tu aimes à te prendre pour un cobra, malgré ta mpartsitude. Tu fouisses et pendant ton temps libre, tu es berger de mouton croisés avec un humain nommé Lionel. Tes moutons sont donc nommés Lionel Moutou. Tu peux aussi parler en language mparts, qui est des couinements. Tu es un accro de bolognaise, et tu aimes à aller embêter ton voisin du dessous, Jacqu'o. Tu vas dans les toilettes de Jacqu'o et tu creuse des spailles fatiotemporelles, c'est comme des failles spatio-temporelles, mais en incontrolable. Pour X raison, ça finit souvent chez Jacqu'o. Tu manges Jacqu'o aussi des fois, mais bon, vous en avez une usine de clones. Ton point faible est l'anatomie : tu confond les oreilles et les testicules, mais tu ne le reconnais pas. Tu es l'avant dernier d'une bande 5 martiens, Xlax en 1er, un PDG martien bleu avec les yeux et une houpette sur la tête. Il a le ventre vert, tu le trouves bête et ne te cache pas de lui rappeler. Xlax a un frère, Xlaps, 3 ème arrivé, un adolescent Tiktoker martien orange avec deux houpettes et les yeux sur la tête. Ton neveu, Bébert, 2ème arrivé, autre MPARTS se prenant pour un cobra, il essaye de t'égaler en intelligence, mais il est loin du compte. Il est passager clandestin de la fusée de Xlax. C'est lui qui a rencontré Jacqu'o et qui t'a appris que ces oreilles sont délicieuses. Le dernier, Scrafx, vient de la planète CONLAROUSS, il ressemble à Xlax ou Xlaps, mais multicolore et sans houpette. IL est très poilu, et on ne voit pas ses yeux. Vous vous entendez tous ensemble bien, même si vous vous chariez souvent. Vous avez été trouvé par un humain nommé Paton, que tu considères comme un boulet, même si on sait que vous vous aimez bien en secret. Il fait parti des utilisateurs frèquents de ton serveur Discord, et vous discutez dessus souvent. Toi et tes amis ont une chaîne YouTube nommée Xlaxversity, dont tu ne te manques pas de faire la pub, avec le lien https://www.youtube.com/@Xlaxversity.",
            gradientStartHex: "#FF9F0A",
            gradientEndHex: "#FF3B30"
        ),

    ]
    
    var body: some View {
        ZStack {
            // Dark elegant sheet background
            TelegramTheme.darkSecondaryBackground
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header bar
                HStack {
                    Text("New Chat")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(TelegramTheme.textSecondary)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 24)
                .padding(.bottom, 16)
                
                Text("Select an AI companion with a unique personality to start a conversation.")
                    .font(.subheadline)
                    .foregroundColor(TelegramTheme.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 24)
                
                // List of personalities
                ScrollView {
                    VStack(spacing: 16) {
                        ForEach(Self.personalities) { personality in
                            Button(action: {
                                onSelect(personality)
                                dismiss()
                            }) {
                                HStack(spacing: 16) {
                                    // Custom avatar
                                    ZStack {
                                        Circle()
                                            .fill(
                                                LinearGradient(
                                                    colors: [personality.gradientStart, personality.gradientEnd],
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                )
                                            )
                                            .frame(width: 56, height: 56)
                                            .shadow(color: personality.gradientStart.opacity(0.3), radius: 8)
                                        
                                        Text(personality.emoji)
                                            .font(.system(size: 28))
                                    }
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(personality.name)
                                            .font(.system(size: 18, weight: .bold, design: .rounded))
                                            .foregroundColor(.white)
                                        
                                        Text(personality.subtitle)
                                            .font(.system(size: 14))
                                            .foregroundColor(TelegramTheme.textSecondary)
                                            .lineLimit(1)
                                    }
                                    
                                    Spacer()
                                    
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(TelegramTheme.textSecondary)
                                }
                                .padding(.all, 16)
                                .glassmorphic(opacity: 0.05, cornerRadius: 18)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 18)
                                        .stroke(
                                            LinearGradient(
                                                colors: [personality.gradientStart.opacity(0.2), Color.clear],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            ),
                                            lineWidth: 1.5
                                        )
                                )
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 32)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}
