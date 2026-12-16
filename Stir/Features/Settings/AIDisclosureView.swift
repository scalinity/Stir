// AIDisclosureView
//
// Food-safety and AI-disclosure copy required by release gate §8
// (docs/launch/release-gate.md) and docs/legal/food-safety-disclaimer.md.
//
// This file holds:
//   - `FoodSafetyCopy`: the three short disclaimer strings, keyed as the
//     legal doc specifies (`food_safety.*`) so a String Catalog can pick
//     them up later without touching call sites.
//   - `FoodSafetyFootnote`: the small footer used in Cook Mode, the
//     substitution result and the paywall.
//   - `AIDisclosureView`: the full "About Stir's AI" screen reached from
//     Settings > About.
//
// Wording is copied from docs/legal/food-safety-disclaimer.md. One line
// differs: the source text tells users to tap a "flag" button on AI
// results, which Stir doesn't have yet, so this screen points to the
// support address instead. Change both places together.

import SwiftUI

enum FoodSafetyCopy {
    static let cookModeFooter = String(
        localized: "food_safety.cook_mode.footer",
        defaultValue: "Stir's guidance is AI-generated. Verify doneness, food safety, and allergen compatibility yourself.",
        comment: "Footer shown during an active Cook Mode session.",
    )

    static let substitutionFooter = String(
        localized: "food_safety.substitution.footer",
        defaultValue: "AI-suggested swap. Verify allergen and dietary compatibility before cooking.",
        comment: "Footer shown under every substitution result.",
    )

    static let paywallFinePrint = String(
        localized: "food_safety.paywall.fine_print",
        defaultValue: "Stir provides cooking suggestions, not medical, dietary, or food-safety advice. Always verify independently.",
        comment: "Fine print at the bottom of every paywall surface.",
    )
}

/// Small, always-legible disclaimer line. Wraps at every Dynamic Type
/// size rather than truncating; the legal doc requires the full text.
struct FoodSafetyFootnote: View {
    let text: String
    var alignment: TextAlignment = .center

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: CGFloat.Stir.space1) {
            Image(systemName: "info.circle")
                .font(.system(size: 11, weight: .medium))
                .accessibilityHidden(true)
            Text(text)
                .stirFont(.bodySm)
                .multilineTextAlignment(alignment)
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(Color.Stir.textTertiary)
        .accessibilityElement(children: .combine)
    }
}

@MainActor
struct AIDisclosureView: View {
    private struct DisclosureSection: Identifiable {
        let id: String
        let title: String
        let body: [String]
        var bullets: [String] = []
    }

    private let intro = String(
        localized: "food_safety.disclosure.intro",
        defaultValue: "Stir uses Anthropic's Claude API for text and images and OpenAI's Realtime API for Premium voice. An operator-selected Google Gemini route can also serve text and image requests. These AI features:",
    )

    private let features: [String] = [
        String(localized: "food_safety.disclosure.feature.scan", defaultValue: "Identify ingredients from photos of your kitchen"),
        String(localized: "food_safety.disclosure.feature.ideas", defaultValue: "Suggest dinner ideas based on what you have"),
        String(localized: "food_safety.disclosure.feature.guidance", defaultValue: "Provide step-by-step cooking guidance"),
        String(localized: "food_safety.disclosure.feature.substitutions", defaultValue: "Suggest ingredient substitutions"),
        String(localized: "food_safety.disclosure.feature.voice", defaultValue: "Power hands-free voice cooking (Premium)"),
    ]

    private let posture = String(
        localized: "food_safety.disclosure.posture",
        defaultValue: "The AI generates suggestions, not authoritative advice. Output is probabilistic and may contain errors.",
    )

    private var sections: [DisclosureSection] {
        [
            DisclosureSection(
                id: "food_safety",
                title: String(localized: "food_safety.disclosure.food_safety.title", defaultValue: "Food safety"),
                body: [String(
                    localized: "food_safety.disclosure.food_safety.body",
                    defaultValue: "Stir's cooking guidance, including suggested cook times and temperatures, is based on AI inference. You are solely responsible for verifying that food is properly cooked, stored, and handled. When in doubt, consult an authoritative food-safety resource (e.g., the USDA Food Safety and Inspection Service at fsis.usda.gov).",
                )],
            ),
            DisclosureSection(
                id: "allergens",
                title: String(localized: "food_safety.disclosure.allergens.title", defaultValue: "Allergens"),
                body: [String(
                    localized: "food_safety.disclosure.allergens.body",
                    defaultValue: "Stir's substitution suggestions and ingredient identifications may not catch every potential allergen. If you or anyone in your household has a food allergy, verify every ingredient and substitution against your allergen list independently. Stir is not a substitute for an allergen specialist.",
                )],
            ),
            DisclosureSection(
                id: "diet",
                title: String(localized: "food_safety.disclosure.diet.title", defaultValue: "Diet & medical"),
                body: [String(
                    localized: "food_safety.disclosure.diet.body",
                    defaultValue: "Stir provides general dinner suggestions, not personalized dietary advice. If you have a medical condition (diabetes, kidney disease, heart disease, etc.) or specific dietary requirements, consult a registered dietitian or your physician.",
                )],
            ),
            DisclosureSection(
                id: "errors",
                title: String(localized: "food_safety.disclosure.errors.title", defaultValue: "AI errors"),
                body: [
                    String(localized: "food_safety.disclosure.errors.lead", defaultValue: "Stir's AI may occasionally:"),
                ],
                bullets: [
                    String(localized: "food_safety.disclosure.errors.scan", defaultValue: "Misidentify ingredients in scan photos"),
                    String(localized: "food_safety.disclosure.errors.prefs", defaultValue: "Suggest recipes incompatible with your dietary preferences"),
                    String(localized: "food_safety.disclosure.errors.allergen", defaultValue: "Recommend substitutions that don't account for an allergen"),
                    String(localized: "food_safety.disclosure.errors.equipment", defaultValue: "Provide cook times or instructions that aren't right for your specific equipment"),
                ],
            ),
            DisclosureSection(
                id: "report",
                title: String(localized: "food_safety.disclosure.report.title", defaultValue: "Reporting errors"),
                body: [String(
                    localized: "food_safety.disclosure.report.body",
                    defaultValue: "When you spot an error, please tell us at support@getstir.app. Your feedback helps us improve.",
                )],
            ),
            DisclosureSection(
                id: "liability",
                title: String(localized: "food_safety.disclosure.liability.title", defaultValue: "Liability"),
                body: [String(
                    localized: "food_safety.disclosure.liability.body",
                    defaultValue: "Per our Terms of Service, Stir is provided \"as is\" without warranty. You assume responsibility for verifying any AI-generated content before relying on it.",
                )],
            ),
        ]
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: CGFloat.Stir.space5) {
                VStack(alignment: .leading, spacing: CGFloat.Stir.space3) {
                    Text(intro)
                        .stirFont(.bodyLg)
                        .foregroundStyle(Color.Stir.textPrimary)
                    bulletList(features)
                    Text(posture)
                        .stirFont(.bodyMd)
                        .foregroundStyle(Color.Stir.textSecondary)
                }
                .padding(CGFloat.Stir.space4)
                .stirCard()

                ForEach(sections) { section in
                    VStack(alignment: .leading, spacing: CGFloat.Stir.space2) {
                        SectionEyebrow(section.title)
                        VStack(alignment: .leading, spacing: CGFloat.Stir.space2) {
                            ForEach(section.body, id: \.self) { paragraph in
                                Text(paragraph)
                                    .stirFont(.bodyMd)
                                    .foregroundStyle(Color.Stir.textPrimary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            if !section.bullets.isEmpty {
                                bulletList(section.bullets)
                            }
                        }
                        .padding(CGFloat.Stir.space4)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .stirCard()
                    }
                    .accessibilityElement(children: .contain)
                }

                Text(String(
                    localized: "food_safety.disclosure.footer",
                    defaultValue: "For more, see our Terms of Service and Privacy Policy in Settings.",
                ))
                .stirFont(.bodySm)
                .foregroundStyle(Color.Stir.textTertiary)
            }
            .padding(.horizontal, CGFloat.Stir.screenMargin)
            .padding(.top, CGFloat.Stir.space3)
            .padding(.bottom, CGFloat.Stir.space5)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.Stir.paper50)
        .navigationTitle(String(localized: "food_safety.disclosure.title", defaultValue: "About Stir's AI"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func bulletList(_ items: [String]) -> some View {
        VStack(alignment: .leading, spacing: CGFloat.Stir.space1) {
            ForEach(items, id: \.self) { item in
                HStack(alignment: .firstTextBaseline, spacing: CGFloat.Stir.space2) {
                    Text(verbatim: "•")
                        .accessibilityHidden(true)
                    Text(item)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .stirFont(.bodyMd)
                .foregroundStyle(Color.Stir.textPrimary)
            }
        }
    }
}

#Preview {
    NavigationStack {
        AIDisclosureView()
    }
}
