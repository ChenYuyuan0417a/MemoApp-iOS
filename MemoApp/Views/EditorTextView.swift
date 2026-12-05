import SwiftUI
import UIKit

/// 两端对齐的正文输入框；第一段作为标题样式，其余段落正文样式。
struct EditorTextView: UIViewRepresentable {
    @Binding var text: String
    var bodyFont: UIFont
    var titleFont: UIFont
    var fontSize: CGFloat
    var lineHeight: Double
    var paragraphSpacingEm: Double
    var indentEm: Double
    var onEditingChanged: () -> Void

    private static let bodyColor = UIColor(red: 0.18, green: 0.18, blue: 0.18, alpha: 1)

    func makeUIView(context: Context) -> UITextView {
        let tv = UITextView()
        tv.delegate = context.coordinator
        tv.backgroundColor = .clear
        tv.isScrollEnabled = false
        tv.textContainerInset = UIEdgeInsets(top: 4, left: 0, bottom: 16, right: 0)
        tv.textContainer.lineFragmentPadding = 0
        tv.autocapitalizationType = .sentences
        tv.textColor = Self.bodyColor
        tv.typingAttributes = Self.typingAttributes(bodyFont: bodyFont, fontSize: fontSize, spacingEm: paragraphSpacingEm, indentEm: indentEm)
        return tv
    }

    func updateUIView(_ uiView: UITextView, context: Context) {
        let selected = uiView.selectedRange
        uiView.attributedText = Self.makeAttributed(
            text: text,
            bodyFont: bodyFont,
            titleFont: titleFont,
            fontSize: fontSize,
            lineHeight: lineHeight,
            spacingEm: paragraphSpacingEm,
            indentEm: indentEm
        )
        uiView.textColor = Self.bodyColor
        uiView.typingAttributes = Self.typingAttributes(bodyFont: bodyFont, fontSize: fontSize, spacingEm: paragraphSpacingEm, indentEm: indentEm)
        uiView.selectedRange = selected
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: UITextView, context: Context) -> CGSize? {
        let width = proposal.width ?? UIScreen.main.bounds.width
        let fit = uiView.sizeThatFits(CGSize(width: width, height: .greatestFiniteMagnitude))
        return CGSize(width: width, height: max(fit.height, 44))
    }

    private static func split(_ text: String) -> [String] {
        var paras = text.components(separatedBy: "\n\n")
        if paras.count == 1 { paras = text.components(separatedBy: "\n") }
        return paras
    }

    private static func makeAttributed(text: String, bodyFont: UIFont, titleFont: UIFont, fontSize: CGFloat, lineHeight: Double, spacingEm: Double, indentEm: Double) -> NSAttributedString {
        let paras = split(text)
        let result = NSMutableAttributedString()

        for (i, raw) in paras.enumerated() {
            let font = i == 0 ? titleFont : bodyFont
            let paragraph = NSMutableParagraphStyle()
            paragraph.lineHeightMultiple = lineHeight
            paragraph.paragraphSpacing = fontSize * spacingEm
            paragraph.alignment = i == 0 ? .left : .justified
            paragraph.firstLineHeadIndent = i == 0 ? 0 : fontSize * indentEm
            paragraph.lineSpacing = 0

            let attrs: [NSAttributedString.Key: Any] = [
                .font: font,
                .paragraphStyle: paragraph,
                .foregroundColor: bodyColor
            ]
            let paraAttr = NSAttributedString(string: raw, attributes: attrs)
            result.append(paraAttr)
            if i < paras.count - 1 {
                result.append(NSAttributedString(string: "\n", attributes: attrs))
            }
        }
        return result
    }

    private static func typingAttributes(bodyFont: UIFont, fontSize: CGFloat, spacingEm: Double, indentEm: Double) -> [NSAttributedString.Key: Any] {
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineHeightMultiple = 1.5
        paragraph.paragraphSpacing = fontSize * spacingEm
        paragraph.alignment = .justified
        paragraph.firstLineHeadIndent = fontSize * indentEm
        return [.font: bodyFont, .paragraphStyle: paragraph, .foregroundColor: bodyColor]
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(text: $text, onEditingChanged: onEditingChanged)
    }

    final class Coordinator: NSObject, UITextViewDelegate {
        @Binding var text: String
        var onEditingChanged: () -> Void

        init(text: Binding<String>, onEditingChanged: @escaping () -> Void) {
            _text = text
            self.onEditingChanged = onEditingChanged
        }

        func textViewDidChange(_ textView: UITextView) {
            text = textView.text
            onEditingChanged()
        }
    }
}
