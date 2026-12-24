//
//  PlannerView.swift
//  WeatherWiseAI
//
//  Created by Rodrigo Cerqueira Reis on 18/12/26.
//

import Foundation
import SwiftUI

struct PlannerView: View {
    private struct Suggestion: Identifiable {
        let title: String
        let symbol: String
        let example: String

        var id: String {
            title
        }
    }

    let city: String
    let onSelectCity: () -> Void
    let onAnalyzePlan: (String) -> Void

    @State private var question: String
    @FocusState private var isQuestionFocused: Bool

    private let suggestions: [Suggestion] = [
        .init(
            title: "Atividades",
            symbol: "figure.run",
            example: "Quero correr amanhã de manhã. Como estará o tempo?"
        ),
        .init(
            title: "Eventos",
            symbol: "ticket",
            example: "Vou a um show no sábado à noite. Devo levar um casaco?"
        ),
        .init(
            title: "Viagens",
            symbol: "airplane",
            example: "Vou viajar para Recife no próximo fim de semana. Devo levar guarda-chuva?"
        ),
        .init(
            title: "Passeios",
            symbol: "figure.walk",
            example: "Quero passear ao ar livre neste domingo. Qual seria o melhor horário?"
        ),
    ]

    init(
        city: String,
        initialQuestion: String = "",
        onSelectCity: @escaping () -> Void,
        onAnalyzePlan: @escaping (String) -> Void
    ) {
        self.city = city
        self.onSelectCity = onSelectCity
        self.onAnalyzePlan = onAnalyzePlan
        _question = State(initialValue: initialQuestion)
    }

    private var trimmedQuestion: String {
        question.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        ScrollView {
            VStack(
                alignment: .leading,
                spacing: AppSpacing.large
            ) {
                headerSection
                suggestionsSection
                questionSection
                locationSection
            }
            .padding(AppSpacing.large)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(AppColors.screenBackground)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            analyzeButton
        }
    }

    private var headerSection: some View {
        VStack(
            alignment: .leading,
            spacing: AppSpacing.small
        ) {
            Text("Planejar com IA")
                .font(AppTypography.screenTitle)
                .foregroundStyle(AppColors.textPrimary)

            Text(
                "Conte seus planos e descubra como o clima pode influenciar sua experiência."
            )
            .font(AppTypography.body)
            .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var suggestionsSection: some View {
        VStack(
            alignment: .leading,
            spacing: AppSpacing.small
        ) {
            Text("Inspire-se")
                .font(AppTypography.cardTitle)
                .foregroundStyle(AppColors.textPrimary)

            Text("Escolha uma sugestão ou escreva livremente.")
                .font(AppTypography.supporting)
                .foregroundStyle(.secondary)

            ScrollView(.horizontal) {
                HStack(spacing: AppSpacing.xSmall) {
                    ForEach(suggestions) { suggestion in
                        suggestionChip(suggestion)
                    }
                }
                .padding(.vertical, AppSpacing.xxSmall)
            }
            .scrollIndicators(.hidden)
        }
    }

    private func suggestionChip(
        _ suggestion: Suggestion
    ) -> some View {
        Button {
            question = suggestion.example
            isQuestionFocused = true
        } label: {
            Label(
                suggestion.title,
                systemImage: suggestion.symbol
            )
            .font(AppTypography.supporting)
            .foregroundStyle(AppColors.textPrimary)
            .padding(.horizontal, AppSpacing.medium)
            .frame(minHeight: 48)
            .background(.background, in: Capsule())
            .overlay {
                Capsule()
                    .strokeBorder(
                        AppColors.brandSecondary.opacity(0.25),
                        lineWidth: 1
                    )
            }
        }
        .buttonStyle(.plain)
        .accessibilityHint(
            "Preenche uma pergunta de exemplo que você pode editar."
        )
    }

    private var questionSection: some View {
        VStack(
            alignment: .leading,
            spacing: AppSpacing.small
        ) {
            Text("Como posso ajudar com seus planos?")
                .font(AppTypography.sectionTitle)
                .foregroundStyle(AppColors.textPrimary)

            ZStack(alignment: .topLeading) {
                if question.isEmpty {
                    Text(
                        "Ex.: Vou ao jogo do Bahia amanhã. Vai fazer muito calor?"
                    )
                    .font(AppTypography.body)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, AppSpacing.medium)
                    .padding(.top, AppSpacing.medium)
                    .accessibilityHidden(true)
                }

                TextEditor(text: $question)
                    .font(AppTypography.body)
                    .foregroundStyle(AppColors.textPrimary)
                    .scrollContentBackground(.hidden)
                    .frame(minHeight: 160)
                    .padding(AppSpacing.xSmall)
                    .focused($isQuestionFocused)
                    .accessibilityLabel("Descreva seus planos")
                    .accessibilityHint(
                        "Você pode incluir atividade, cidade, data e horário."
                    )
            }
            .background(.background, in: AppShapes.card)
            .overlay {
                AppShapes.card
                    .strokeBorder(
                        AppColors.brandSecondary.opacity(0.25),
                        lineWidth: 1
                    )
            }

            Text(
                "Inclua o local, a data e o horário, se souber. Você não precisa escolher uma categoria."
            )
            .font(AppTypography.caption)
            .foregroundStyle(.secondary)
        }
    }

    private var locationSection: some View {
        AppCard {
            VStack(
                alignment: .leading,
                spacing: AppSpacing.small
            ) {
                Text("Cidade de referência")
                    .font(AppTypography.cardTitle)
                    .foregroundStyle(AppColors.textPrimary)

                ViewThatFits(in: .horizontal) {
                    HStack(spacing: AppSpacing.medium) {
                        selectedCityLabel

                        Spacer(minLength: AppSpacing.small)

                        changeCityButton
                    }

                    VStack(
                        alignment: .leading,
                        spacing: AppSpacing.small
                    ) {
                        selectedCityLabel
                        changeCityButton
                    }
                }

                Text(
                    "Se você mencionar outra cidade na pergunta, ela terá prioridade na análise."
                )
                .font(AppTypography.caption)
                .foregroundStyle(.secondary)
            }
        }
    }

    private var selectedCityLabel: some View {
        Label(city, systemImage: "mappin.and.ellipse")
            .font(AppTypography.body)
            .foregroundStyle(AppColors.textPrimary)
    }

    private var changeCityButton: some View {
        Button("Alterar", action: onSelectCity)
            .font(AppTypography.supporting)
            .foregroundStyle(AppColors.brandSecondary)
            .frame(minHeight: 48)
            .accessibilityLabel("Alterar cidade de referência")
    }

    private var analyzeButton: some View {
        Button {
            isQuestionFocused = false
            onAnalyzePlan(trimmedQuestion)
        } label: {
            Label(
                "Analisar meus planos",
                systemImage: "sparkles"
            )
        }
        .buttonStyle(AppPrimaryButtonStyle())
        .disabled(trimmedQuestion.isEmpty)
        .padding(.horizontal, AppSpacing.large)
        .padding(.vertical, AppSpacing.small)
        .background(AppColors.screenBackground)
    }
}

#Preview("Planner - Empty / Light") {
    PlannerView(
        city: "Salvador, BA",
        onSelectCity: {},
        onAnalyzePlan: { _ in }
    )
    .preferredColorScheme(.light)
}

#Preview("Planner - Draft / Dark") {
    PlannerView(
        city: "Salvador, BA",
        initialQuestion: "Quero correr amanhã de manhã. Como estará o tempo?",
        onSelectCity: {},
        onAnalyzePlan: { _ in }
    )
    .preferredColorScheme(.dark)
}
