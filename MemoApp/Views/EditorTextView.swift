import SwiftUI
import UIKit

/// 两端对齐的正文输入框（基于 UITextView，NSTextAlignment.justified）
struct EditorTextView: UIViewRepresentable {
    @Binding var text: String
    var font: UIFont
    var onEditingChanged: () -> Void

    func makeUIView(context: Context) -> UITextView {
        let tv = UITextView()
        tv.delegate = context.coordinator
        tv.font = font
        tv.textAlignment = .justified
        tv.backgroundColor = .clear
        tv.textContainerInset = UIEdgeInsets(top: 8, left: 4, bottom: 16, right: 4)
        tv.textContainer.lineFragmentPadding = 0
        tv.autocapitalizationType = .sentences
        tv.typingAttributes = Self.attributes(font: font)
        return tv
    }

    func updateUIView(_ uiView: UITextView, context: Context) {
        if uiView.attributedText?.string != text {
            uiView.attributedText = NSAttributedString(string: text, attributes: Self.attributes(font: font))
        }
        if uiView.font != font {
            uiView.font = font
            uiView.typingAttributes = Self.attributes(font: font)
        }
    }

    private static func attributes(font: UIFont) -> [NSAttributedString.Key: Any] {
        let paragraph = NSMutableParagraphStyle()
        paragraph.firstLineHeadIndent = font.pointSize * 2
        paragraph.lineSpacing = 10
        paragraph.paragraphSpacing = 14
        return [.font: font, .paragraphStyle: paragraph]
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
