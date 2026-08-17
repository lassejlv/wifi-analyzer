import SwiftUI

extension SignalQuality {
    var color: Color {
        switch self {
        case .excellent: .green
        case .good: .mint
        case .fair: .orange
        case .weak: .red
        }
    }
}

extension WiFiBand {
    var color: Color {
        switch self {
        case .twoPointFour: .blue
        case .five: .purple
        case .six: .indigo
        case .unknown: .gray
        }
    }
}
