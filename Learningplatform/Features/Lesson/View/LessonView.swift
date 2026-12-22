import SwiftUI

struct LessonView: View {
    let modelView: LessonModelView
    var onChoose: (Int, Int) -> Void = { _, _ in }
    var onPlace: (Int, String) -> Void = { _, _ in }
    var onClear: (Int, Int) -> Void = { _, _ in }
    var onTake: (Int, Int) -> Void = { _, _ in }
    var onReturn: (Int, Int) -> Void = { _, _ in }
    var onSelectTerm: (Int, Int) -> Void = { _, _ in }
    var onPairMeaning: (Int, Int) -> Void = { _, _ in }
    var onCheck: (Int) -> Void = { _ in }
    var onAdvance: () -> Void = {}
    var onRetreat: () -> Void = {}
    var skipsChallenges = false
    @Environment(\.appPalette) private var palette
    @Environment(\.colorScheme) private var colorScheme

    private var accent: Color { Color(hex: modelView.accentHex) }
    private var canAdvance: Bool { modelView.canLeaveStep || skipsChallenges }
    private var barColor: Color { colorScheme == .dark ? AppTheme.canvas : AppTheme.paper }

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 0) {
                Text(modelView.title)
                    .font(AppTheme.headlineFont)
                    .foregroundStyle(.primary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, AppTheme.pagePadding)
                    .padding(.top, 8)
                    .padding(.bottom, 4)
                StepMeter(
                    count: modelView.stepCount,
                    cleared: modelView.stepsCleared,
                    current: modelView.stepIndex,
                    accent: accent
                )
            }
            .background(barColor)

            ScrollView {
                VStack(alignment: .leading, spacing: AppTheme.blockSpacing) {
            let pieces = modelView.currentBlocks
            if !pieces.isEmpty {
                VStack(alignment: .leading, spacing: AppTheme.cardSpacing) {
                    Text(modelView.stepCaption)
                        .font(AppTheme.captionBoldFont)
                        .foregroundStyle(accent)
                    VStack(alignment: .leading, spacing: AppTheme.blockSpacing) {
                        ForEach(pieces) { block in
                            blockView(block, limitCode: modelView.scrollsReferenceCode)
                        }
                    }
                }
                .padding(AppTheme.pagePadding)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(accent.opacity(0.10), in: RoundedRectangle(cornerRadius: AppTheme.cardRadius, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: AppTheme.cardRadius, style: .continuous)
                        .strokeBorder(accent.opacity(0.4), lineWidth: 1)
                }
            }
            if let levelUp = modelView.levelUpLabel {
                SuccessText(text: levelUp)
            }
            if modelView.isLastStep && canAdvance && (modelView.isReady || skipsChallenges) {
                SuccessText(text: "Lección lista")
                if let reward = modelView.readyRewardLabel {
                    RewardText(text: reward, prominent: true)
                }
            }
                }
                .padding(AppTheme.pagePadding)
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            if showsPresenter {
                Image(modelView.presenterAsset)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 250, height: 250)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.leading, 4)
                    .padding(.bottom, -6)
            }

            HStack(spacing: 12) {
                if modelView.showsStepBack {
                    Button(action: onRetreat) {
                        Text(modelView.backButtonTitle)
                            .font(AppTheme.headlineFont)
                            .foregroundStyle(palette.challenge)
                            .padding(.horizontal, 24)
                            .padding(.vertical, 16)
                            .frame(maxWidth: .infinity)
                            .background(
                                palette.challenge.opacity(0.16),
                                in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                            )
                            .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
                Button(action: onAdvance) {
                    Text(modelView.stepButtonTitle)
                        .font(AppTheme.headlineFont)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 16)
                        .frame(maxWidth: modelView.showsStepBack ? .infinity : nil)
                        .frame(minWidth: modelView.showsStepBack ? 0 : 300)
                        .background(
                            palette.challenge.opacity(canAdvance ? 1 : 0.35),
                        in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                    )
                    .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .buttonStyle(.plain)
            .disabled(!canAdvance)
            }
            .padding(.horizontal, 20)
            .padding(.top, showsPresenter ? 0 : 12)
            .padding(.bottom, 12)
            .frame(maxWidth: .infinity)
            .background {
                barColor
                    .ignoresSafeArea(edges: .bottom)
            }
            .overlay(alignment: .top) {
                Rectangle()
                    .fill(Color.primary.opacity(0.14))
                    .frame(height: 1)
            }
        }
        .background {
            AppBackdrop()
                .ignoresSafeArea()
        }
    }

    @ViewBuilder
    private func blockView(_ block: LessonBlockItem, limitCode: Bool) -> some View {
        switch block.kind {
        case .text(let body):
            BodyText(text: body)
        case .code(let source, let title):
            codePanel(source: source, title: title, limit: limitCode)
        case .tip(let body):
            TextCallout(title: "Consejo", message: body, role: .tip)
        case .warning(let body):
            TextCallout(title: "Aviso", message: body, role: .warning)
        case .challenge(let prompt):
            TextCallout(title: "Reto", message: prompt, role: .challenge)
        case .quiz(let question, let options, let verdict, let explanation, let earned):
            quizBlock(
                id: block.id,
                question: question,
                options: options,
                verdict: verdict,
                explanation: explanation,
                earned: earned
            )
        case .fill(let prompt, let lines, let chips, let verdict, let earned):
            fillBlock(
                id: block.id,
                prompt: prompt,
                lines: lines,
                chips: chips,
                verdict: verdict,
                earned: earned
            )
        case .order(let prompt, let pool, let answer, let verdict, let earned):
            orderBlock(
                id: block.id,
                prompt: prompt,
                pool: pool,
                answer: answer,
                verdict: verdict,
                earned: earned
            )
        case .match(let prompt, let terms, let meanings, let verdict, let earned):
            matchBlock(
                id: block.id,
                prompt: prompt,
                terms: terms,
                meanings: meanings,
                verdict: verdict,
                earned: earned
            )
        case .reference(let body):
            HStack(spacing: 10) {
                Image(systemName: "sparkles")
                    .foregroundStyle(.secondary)
                SupportingText(text: body)
            }
        }
    }

    private func quizBlock(
        id: Int,
        question: String,
        options: [QuizOption],
        verdict: QuizVerdict?,
        explanation: String?,
        earned: String?
    ) -> some View {
        TintedPanel(role: .challenge, spacing: AppTheme.quizSpacing) {
            CaptionLabel(text: "Quiz", role: .challenge, bold: true)
            QuestionText(text: question)
            ForEach(options) { option in
                Button {
                    onChoose(id, option.id)
                } label: {
                    ChoiceLabel(text: option.text, tone: tone(for: option.mark))
                }
                .buttonStyle(.plain)
                .disabled(option.mark != nil || verdict == .correct)
            }
            if verdict == .correct {
                CaptionLabel(text: verdictText(.correct), role: .correct, bold: true)
            }
            if let earned {
                RewardText(text: earned)
            }
            if let explanation {
                SupportingText(text: explanation)
            }
        }
    }

    private func fillBlock(
        id: Int,
        prompt: String,
        lines: [FillLine],
        chips: [FillChip],
        verdict: QuizVerdict?,
        earned: String?
    ) -> some View {
        TintedPanel(role: .challenge, spacing: AppTheme.fillSpacing) {
            CaptionLabel(text: "Rellenar", role: .challenge, bold: true)
            QuestionText(text: prompt)
            CodePanel {
                VStack(alignment: .leading, spacing: AppTheme.lineSpacing) {
                    ForEach(lines) { line in
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 0) {
                                ForEach(Array(line.pieces.enumerated()), id: \.offset) { _, piece in
                                    fillPiece(blockID: id, piece: piece, verdict: verdict)
                                }
                            }
                        }
                    }
                }
                .font(AppTheme.codeFont)
            }

            LazyVGrid(
                columns: [GridItem(.adaptive(minimum: AppTheme.chipMinWidth), spacing: AppTheme.chipGridSpacing)],
                alignment: .leading,
                spacing: AppTheme.chipGridSpacing
            ) {
                ForEach(chips) { chip in
                    Button {
                        onPlace(id, chip.id)
                    } label: {
                        WordChipLabel(text: chip.id, isUsed: chip.isUsed)
                    }
                    .buttonStyle(.plain)
                    .disabled(chip.isUsed || verdict == .correct)
                }
            }

            if verdict != .correct {
                Button("Comprobar") {
                    onCheck(id)
                }
                .disabled(!fillIsReady(lines) || verdict == .incorrect)
            }
            if let verdict {
                CaptionLabel(text: verdictText(verdict), role: role(for: tone(for: verdict)), bold: true)
            }
            if let earned {
                RewardText(text: earned)
            }
        }
    }

    private func orderBlock(
        id: Int,
        prompt: String,
        pool: [OrderLine],
        answer: [OrderLine],
        verdict: QuizVerdict?,
        earned: String?
    ) -> some View {
        let answerTone = verdict.map(tone(for:)) ?? .neutral
        return TintedPanel(role: .challenge, spacing: AppTheme.fillSpacing) {
            CaptionLabel(text: "Ordenar", role: .challenge, bold: true)
            QuestionText(text: prompt)
            VStack(alignment: .leading, spacing: AppTheme.cardSpacing) {
                ForEach(pool) { line in
                    Button {
                        onTake(id, line.id)
                    } label: {
                        ChoiceLabel(text: line.text, tone: .neutral, isCode: line.isCode)
                    }
                    .buttonStyle(.plain)
                    .disabled(verdict == .correct)
                }
            }
            CaptionLabel(text: "Tu respuesta")
            if answer.isEmpty {
                SupportingText(text: "Todavía no hay líneas.")
            } else {
                VStack(alignment: .leading, spacing: AppTheme.cardSpacing) {
                    ForEach(answer) { line in
                        Button {
                            onReturn(id, line.id)
                        } label: {
                            ChoiceLabel(text: line.text, tone: answerTone, isCode: line.isCode)
                        }
                        .buttonStyle(.plain)
                        .disabled(verdict == .correct)
                    }
                }
            }
            if verdict != .correct {
                Button("Comprobar") {
                    onCheck(id)
                }
                .disabled(!pool.isEmpty || verdict == .incorrect)
            }
            if let verdict {
                CaptionLabel(text: verdictText(verdict), role: role(for: tone(for: verdict)), bold: true)
            }
            if let earned {
                RewardText(text: earned)
            }
        }
    }

    private func matchBlock(
        id: Int,
        prompt: String,
        terms: [MatchChoice],
        meanings: [MatchChoice],
        verdict: QuizVerdict?,
        earned: String?
    ) -> some View {
        let hasSelection = terms.contains { $0.isSelected }
        return TintedPanel(role: .challenge, spacing: AppTheme.fillSpacing) {
            CaptionLabel(text: "Relacionar", role: .challenge, bold: true)
            QuestionText(text: prompt)
            HStack(alignment: .top, spacing: AppTheme.cardSpacing) {
                VStack(alignment: .leading, spacing: AppTheme.cardSpacing) {
                    CaptionLabel(text: "Término")
                    ForEach(terms) { term in
                        Button {
                            onSelectTerm(id, term.id)
                        } label: {
                            ChoiceLabel(
                                text: term.text,
                                tone: tone(for: term.mark),
                                isSelected: term.isSelected
                            )
                        }
                        .font(AppTheme.codeFont)
                        .buttonStyle(.plain)
                        .disabled(term.mark == .correct || verdict == .correct)
                    }
                }
                VStack(alignment: .leading, spacing: AppTheme.cardSpacing) {
                    CaptionLabel(text: "Qué hace")
                    ForEach(meanings) { meaning in
                        Button {
                            onPairMeaning(id, meaning.id)
                        } label: {
                            ChoiceLabel(text: meaning.text, tone: tone(for: meaning.mark))
                        }
                        .buttonStyle(.plain)
                        .disabled(meaning.mark == .correct || verdict == .correct || !hasSelection)
                    }
                }
            }
            if verdict == .correct {
                CaptionLabel(text: verdictText(.correct), role: .correct, bold: true)
            }
            if let earned {
                RewardText(text: earned)
            }
        }
    }

    @ViewBuilder
    private func fillPiece(blockID: Int, piece: FillPiece, verdict: QuizVerdict?) -> some View {
        switch piece {
        case .text(let value):
            Text(value)
        case .blank(let index, let word):
            Button {
                onClear(blockID, index)
            } label: {
                BlankLabel(text: word ?? "___", tone: blankTone(word: word, verdict: verdict))
            }
            .buttonStyle(.plain)
            .disabled(word == nil || verdict == .correct)
        }
    }

    private func fillIsReady(_ lines: [FillLine]) -> Bool {
        lines.allSatisfy { line in
            line.pieces.allSatisfy { piece in
                guard case .blank(_, let word) = piece else { return true }
                return word != nil
            }
        }
    }

    private var showsPresenter: Bool {
        guard modelView.currentBlocks.count == 1 else { return false }
        switch modelView.currentBlocks[0].kind {
        case .text, .tip:
            return true
        default:
            return false
        }
    }

    private static func lineCount(_ source: String) -> Int {
        source.split(separator: "\n", omittingEmptySubsequences: false).count
    }

    @ViewBuilder
    private func codePanel(source: String, title: String?, limit: Bool) -> some View {
        let panel = CodePanel(title: title) {
            SwiftCodeText(source: source)
        }
        if limit && Self.lineCount(source) > 8 {
            ScrollView {
                panel
            }
            .frame(height: 220)
        } else {
            panel
        }
    }

    private func tone(for mark: QuizMark?) -> AnswerTone {
        switch mark {
        case .correct:
            .correct
        case .wrong:
            .incorrect
        case nil:
            .neutral
        }
    }

    private func tone(for verdict: QuizVerdict) -> AnswerTone {
        verdict == .correct ? .correct : .incorrect
    }

    private func blankTone(word: String?, verdict: QuizVerdict?) -> AnswerTone {
        guard word != nil, let verdict else { return .neutral }
        return tone(for: verdict)
    }

    private func role(for tone: AnswerTone) -> ColorRole {
        switch tone {
        case .neutral:
            .secondary
        case .correct:
            .correct
        case .incorrect:
            .incorrect
        }
    }

    private func verdictText(_ verdict: QuizVerdict) -> String {
        verdict == .correct ? "Correcto" : "Incorrecto"
    }
}

#Preview {
    LessonView(modelView: LessonModelView(lesson: Catalog.letVersusVar, progress: LearningProgress()))
}
