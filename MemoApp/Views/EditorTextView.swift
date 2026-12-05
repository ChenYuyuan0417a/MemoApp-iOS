import SwiftUI
import UIKit

/// 两端对齐的正文输入框（基于 UITextView，NSTextAlignment.justified）
struct EditorTextView: UIViewRepresentable {
    @Binding var text: String
    var font: UIFont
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
        tv.typingAttributes = Self.attributes(font: font)
        return tv
    }

    func updateUIView(_ uiView: UITextView, context: Context) {
        let selected = uiView.selectedRange
        let attrs = Self.attributes(font: font)

        if uiView.attributedText?.string != text {
            uiView.attributedText = NSAttributedString(string: text, attributes: attrs)
        } else {
            let updated = NSMutableAttributedString(attributedString: uiView.attributedText ?? NSAttributedString())
            if updated.length > 0 {
                updated.addAttributes(attrs, range: NSRange(location: 0, length: updated.length))
            }
            uiView.attributedText = updated
        }

        uiView.textColor = Self.bodyColor
        uiView.typingAttributes = attrs
        uiView.selectedRange = selected
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: UITextView, context: Context) -> CGSize? {
        let width = proposal.width ?? UIScreen.main.bounds.width
        let fit = uiView.sizeThatFits(CGSize(width: width, height: .greatestFiniteMagnitude))
        return CGSize(width: width, height: max(fit.height, 44))
    }

    private static func attributes(font: UIFont) -> [NSAttributedString.Key: Any] {
        let paragraph = NSMutableParagraphStyle()
        paragraph.firstLineHeadIndent = font.pointSize * 2
        paragraph.lineHeightMultiple = 1.75
        paragraph.lineSpacing = 0
        paragraph.paragraphSpacing = 18
        paragraph.alignment = .justified
        return [
            .font: font,
            .paragraphStyle: paragraph,
            .foregroundColor: bodyColor
        ]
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
