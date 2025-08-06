import SwiftUI
import Foundation

struct OjibwaEntryScreen: View {
    @StateObject private var loader: OjibwaWebLoader

    init(loader: OjibwaWebLoader) {
        _loader = StateObject(wrappedValue: loader)
    }

    var body: some View {
        ZStack {
            OjibwaWebViewBox(loader: loader)
                .opacity(loader.state == .finished ? 1 : 0.5)
            switch loader.state {
            case .progressing(let percent):
                OjibwaProgressIndicator(value: percent)
            case .failure(let err):
                OjibwaErrorIndicator(err: err) // err теперь String
            case .noConnection:
                OjibwaOfflineIndicator()
            default:
                EmptyView()
            }
        }
    }
}

private struct OjibwaProgressIndicator: View {
    let value: Double
    var body: some View {
        GeometryReader { geo in
            OjibwaLoadingOverlay(progress: value)
                .frame(width: geo.size.width, height: geo.size.height)
                .background(Color.black)
        }
    }
}

private struct OjibwaErrorIndicator: View {
    let err: String // было Error, стало String
    var body: some View {
        Text("Ошибка: \(err)").foregroundColor(.red)
    }
}

private struct OjibwaOfflineIndicator: View {
    var body: some View {
        Text("Нет соединения").foregroundColor(.gray)
    }
}
