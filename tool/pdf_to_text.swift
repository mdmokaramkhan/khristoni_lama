// Dumps each PDF page's text with a "--- page N" marker. macOS only (PDFKit).
// Usage: swift tool/pdf_to_text.swift "Uchoi Rchahmung Final Copy.pdf" > songs.txt
import PDFKit
guard CommandLine.arguments.count > 1, let doc = PDFDocument(url: URL(fileURLWithPath: CommandLine.arguments[1])) else {
  FileHandle.standardError.write("Cannot open PDF\n".data(using: .utf8)!); exit(1)
}
for i in 0..<doc.pageCount { print("--- page \(i + 1)"); print(doc.page(at: i)?.string ?? "") }
