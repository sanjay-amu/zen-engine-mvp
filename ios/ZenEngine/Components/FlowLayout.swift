import SwiftUI

struct FlowLayout<Data: RandomAccessCollection, Content: View>: View where Data.Element: Hashable {
    private let items: [Data.Element]
    private let content: (Data.Element) -> Content

    init(items: Data, @ViewBuilder content: @escaping (Data.Element) -> Content) {
        self.items = Array(items)
        self.content = content
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(rows, id: \.self) { row in
                HStack(spacing: 10) {
                    ForEach(row, id: \.self, content: content)
                }
            }
        }
    }

    private var rows: [[Data.Element]] {
        var rows: [[Data.Element]] = [[]]
        var currentWidth = 0
        let maxWidth = 32

        for item in items {
            let itemWidth = String(describing: item).count + 6
            if currentWidth + itemWidth > maxWidth {
                rows.append([item])
                currentWidth = itemWidth
            } else {
                rows[rows.count - 1].append(item)
                currentWidth += itemWidth
            }
        }

        return rows
    }
}
