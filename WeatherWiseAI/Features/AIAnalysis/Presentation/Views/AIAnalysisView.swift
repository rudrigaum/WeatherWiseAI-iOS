//
//  AIAnalysisView.swift
//  WeatherWiseAI
//
//  Created by Rodrigo Cerqueira Reis on 29/12/26.
//

import Foundation
import SwiftUI

struct AIAnalysisView: View {
    struct Result: Sendable {
        let question: String
        let headline: String
        let recommendation: String
        let considerations: [String]
        let evidence: Evidence
        let isIllustrative: Bool
    }

    enum Evidence: Sendable {
        case forecast(source: String, period: String)
        case historical(source: String, period: String)
        case general
    }

    enum Phase: Sendable {
        case loading(question: String)
        case loaded(Result)
        case empty
        case failure(question: String, message: String)
    }

    let phase: Phase
    let onRetry: () -> Void

    var body: some View {
        ScrollView {
            VStack(
                alignment: .leading,
                spacing: AppSpacing.large
            ) {
                headerSection
                phaseContent
            }
            .padding(AppSpacing.large)
        }
        .background(AppColors.screenBackground)
    }

    private var headerSection: some View {
        VStack(
            alignment: .leading,
            spacing: AppSpacing.small
        ) {
            Label(
                "Análise do planejamento",
                systemImage: "sparkles"
            )
            .font(AppTypography.screenTitle)
            .foregroundStyle(AppColors.textPrimary)
            .accessibilityAddTraits(.isHeader)

            Text(
                "Entenda como as condições meteorológicas podem influenciar seus planos."
            )
            .font(AppTypography.body)
            .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private var phaseContent: some View {
        switch phase {
        case let .loading(question):
            VStack(spacing: AppSpacing.large) {
                questionCard(question)

                AppCard {
                    VStack(spacing: AppSpacing.medium) {
                        ProgressView()
                            .tint(AppColors.brandPrimary)
                            .accessibilityLabel(
                                "Análise em andamento"
                            )

                        Text("Preparando sua análise...")
                            .font(AppTypography.cardTitle)
                            .foregroundStyle(AppColors.textPrimary)

                        Text(
                            "Estamos organizando as informações necessárias para avaliar seu plano."
                        )
                        .font(AppTypography.supporting)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, AppSpacing.large)
                }
            }

        case let .loaded(result):
            resultContent(result)

        case .empty:
            ContentUnavailableView(
                "Nenhuma análise disponível",
                systemImage: "text.magnifyingglass",
                description: Text(
                    "Descreva uma atividade no Planejador para iniciar uma análise."
                )
            )

        case let .failure(question, message):
            VStack(spacing: AppSpacing.large) {
                questionCard(question)

                ContentUnavailableView(
                    "Não foi possível analisar",
                    systemImage: "exclamationmark.triangle",
                    description: Text(message)
                )

                Button(
                    "Tentar novamente",
                    action: onRetry
                )
                .buttonStyle(AppPrimaryButtonStyle())
            }
        }
    }

    private func questionCard(_ question: String) -> some View {
        AppCard {
            VStack(
                alignment: .leading,
                spacing: AppSpacing.xSmall
            ) {
                Text("Seu planejamento")
                    .font(AppTypography.cardTitle)
                    .foregroundStyle(AppColors.textPrimary)
                    .accessibilityAddTraits(.isHeader)

                Text(question)
                    .font(AppTypography.body)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func resultContent(_ result: Result) -> some View {
        VStack(
            alignment: .leading,
            spacing: AppSpacing.large
        ) {
            questionCard(result.question)

            if result.isIllustrative {
                Label(
                    "Exemplo visual: nenhuma análise real foi executada.",
                    systemImage: "info.circle"
                )
                .font(AppTypography.caption)
                .foregroundStyle(AppColors.textPrimary)
                .frame(
                    maxWidth: .infinity,
                    alignment: .leading
                )
                .padding(AppSpacing.medium)
                .background(
                    .background,
                    in: AppShapes.control
                )
            }

            AppCard {
                VStack(
                    alignment: .leading,
                    spacing: AppSpacing.medium
                ) {
                    Label(
                        "Recomendação",
                        systemImage: "sparkles"
                    )
                    .font(AppTypography.cardTitle)
                    .foregroundStyle(AppColors.brandPrimary)

                    Text(result.headline)
                        .font(AppTypography.sectionTitle)
                        .foregroundStyle(AppColors.textPrimary)
                        .accessibilityAddTraits(.isHeader)

                    Text(result.recommendation)
                        .font(AppTypography.body)
                        .foregroundStyle(AppColors.textPrimary)
                }
            }

            if !result.considerations.isEmpty {
                considerationsCard(result.considerations)
            }

            evidenceCard(result.evidence)
        }
    }

    private func considerationsCard(_ considerations: [String]) -> some View {
        AppCard {
            VStack(
                alignment: .leading,
                spacing: AppSpacing.medium
            ) {
                Text("O que considerar")
                    .font(AppTypography.cardTitle)
                    .foregroundStyle(AppColors.textPrimary)
                    .accessibilityAddTraits(.isHeader)

                ForEach(considerations.indices, id: \.self) { index in
                    HStack(
                        alignment: .top,
                        spacing: AppSpacing.small
                    ) {
                        Image(systemName: "circle.fill")
                            .font(.system(size: 7))
                            .foregroundStyle(AppColors.brandPrimary)
                            .padding(.top, AppSpacing.xSmall)
                            .accessibilityHidden(true)

                        Text(considerations[index])
                            .font(AppTypography.body)
                            .foregroundStyle(AppColors.textPrimary)
                    }
                }
            }
        }
    }

    private func evidenceCard(_ evidence: Evidence) -> some View {
        AppCard {
            VStack(
                alignment: .leading,
                spacing: AppSpacing.small
            ) {
                Text("Informações de suporte")
                    .font(AppTypography.cardTitle)
                    .foregroundStyle(AppColors.textPrimary)
                    .accessibilityAddTraits(.isHeader)

                evidenceDetails(evidence)
            }
        }
    }

    @ViewBuilder
    private func evidenceDetails(_ evidence: Evidence) -> some View {
        switch evidence {
        case let .forecast(source, period):
            Label(
                "Previsão meteorológica",
                systemImage: "cloud.sun"
            )
            .font(AppTypography.body)
            .foregroundStyle(AppColors.textPrimary)

            Text("Período: \(period)")
                .font(AppTypography.supporting)
                .foregroundStyle(.secondary)

            Text("Fonte: \(source)")
                .font(AppTypography.supporting)
                .foregroundStyle(.secondary)

        case let .historical(source, period):
            Label(
                "Referência histórica",
                systemImage: "clock.arrow.circlepath"
            )
            .font(AppTypography.body)
            .foregroundStyle(AppColors.textPrimary)

            Text("Período: \(period)")
                .font(AppTypography.supporting)
                .foregroundStyle(.secondary)

            Text("Fonte: \(source)")
                .font(AppTypography.supporting)
                .foregroundStyle(.secondary)

            Text(
                "Dados históricos não são uma previsão específica para a data do evento."
            )
            .font(AppTypography.supporting)
            .foregroundStyle(AppColors.textPrimary)

        case .general:
            Label(
                "Orientação geral",
                systemImage: "info.circle"
            )
            .font(AppTypography.body)
            .foregroundStyle(AppColors.textPrimary)

            Text(
                "Nenhuma previsão foi utilizada. Esta orientação não representa previsão para o evento."
            )
            .font(AppTypography.supporting)
            .foregroundStyle(.secondary)
        }
    }
}

#Preview("Analysis - Illustrative / Light") {
    AIAnalysisView(
        phase: .loaded(
            .init(
                question: "Quero correr amanhã de manhã. Como estará o tempo?",
                headline: "Confira as condições antes de sair",
                recommendation: "Exemplo visual: uma recomendação real dependerá de dados meteorológicos verificados.",
                considerations: ["Verificar chuva no horário.", "Conferir sensação térmica.", "Ter uma alternativa."],
                evidence: .general,
                isIllustrative: true
            )
        ),
        onRetry: {}
    )
    .preferredColorScheme(.light)
}

#Preview("Analysis - Historical / Dark") {
    AIAnalysisView(
        phase: .loaded(
            .init(
                question: "Quero visitar a praia daqui a dois meses.",
                headline: "Uma referência histórica não é uma previsão",
                recommendation: "Exemplo de referência histórica, sem prever as condições da data do passeio.",
                considerations: ["Usar histórico como referência sazonal.", "Consultar previsão perto da data."],
                evidence: .historical(
                    source: "Fonte ilustrativa, não consultada",
                    period: "Período de exemplo"
                ),
                isIllustrative: true
            )
        ),
        onRetry: {}
    )
    .preferredColorScheme(.dark)
}

#Preview("Analysis - Loading") {
    AIAnalysisView(
        phase: .loading(
            question: "Como estará o tempo para um jogo amanhã?"
        ),
        onRetry: {}
    )
}

#Preview("Analysis - Empty") {
    AIAnalysisView(
        phase: .empty,
        onRetry: {}
    )
}

#Preview("Analysis - Failure") {
    AIAnalysisView(
        phase: .failure(
            question: "Posso fazer uma trilha no sábado?",
            message: "A análise não está disponível no momento. Tente novamente mais tarde."
        ),
        onRetry: {}
    )
}
